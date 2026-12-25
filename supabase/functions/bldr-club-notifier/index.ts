// supabase/functions/bldr-club-notifier/index.ts
// Database Webhook (AFTER INSERT em bldr_club.notifications) → push FCM.
//
// Contrato preservado:
//   * Header Authorization: Bearer <BLDR_CLUB_WEBHOOK_SECRET>.
//   * Corpo do webhook do Supabase: { type: 'INSERT', table, schema, record }.
//   * data do FCM: type (= action_type ?? type ?? 'bldr_club_event'),
//     notification_type (= type ?? 'info'), action_data (JSON string) — usados
//     pelo NotificationRouter do app.
//   * Canal Android bldr_club_channel.
// O registro em bldr_club.notifications (central do app) nunca é alterado
// aqui: só o push é suprimido quando o usuário desligou.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { timingSafeEqual } from '../_shared/cron_auth.ts'
import {
  FcmAuthError, FcmConfigError, getFcmAccessToken, readFcmCredentials, sendFcm,
} from '../_shared/fcm.ts'
import {
  classifyClubEvent, clearInvalidTokens, filterByCategory,
} from '../_shared/notification_preferences.ts'

const JSON_HEADERS = { 'Content-Type': 'application/json' }
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { headers: JSON_HEADERS, status })

serve(async (req) => {
  const webhookSecret = Deno.env.get('BLDR_CLUB_WEBHOOK_SECRET') ?? ''
  const authorization = req.headers.get('Authorization') ?? ''
  if (!webhookSecret || !timingSafeEqual(authorization, `Bearer ${webhookSecret}`)) {
    return new Response('Não autorizado', { status: 401 })
  }

  // deno-lint-ignore no-explicit-any
  let payload: any
  try {
    payload = await req.json()
  } catch (_) {
    return json({ error: 'JSON inválido' }, 400)
  }
  const record = payload?.record
  if (!record || typeof record.user_id !== 'string') {
    return new Response('Payload inválido ou sem user_id', { status: 400 })
  }

  try {
    const creds = readFcmCredentials({
      projectId: 'FCM_PROJECT_ID', clientEmail: 'FCM_CLIENT_EMAIL', privateKey: 'FCM_PRIVATE_KEY',
    })
    const admin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
    )

    const { data: profile, error } = await admin
      .from('user_profiles')
      .select('id, fcm_token, notifications_enabled')
      .eq('id', record.user_id)
      .maybeSingle()
    if (error) {
      console.error('bldr-club-notifier: falha ao ler perfil', error.code ?? '')
      return json({ error: 'Falha ao ler perfil' }, 500)
    }
    if (!profile?.fcm_token) {
      return json({ skipped: 'sem_token' })
    }

    const { category } = classifyClubEvent(record.action_type, record.type)
    const outcome = await filterByCategory(admin, [profile], category)
    if (outcome.allowed.length === 0) {
      return json({
        skipped: outcome.suspended > 0 ? 'preferencias_indisponiveis' : 'desligado_pelo_usuario',
        category,
      })
    }

    const accessToken = await getFcmAccessToken(creds)
    const result = await sendFcm(creds.projectId, accessToken, {
      token: profile.fcm_token,
      notification: { title: record.title, body: record.message },
      android: {
        priority: 'high',
        notification: { sound: 'default', channel_id: 'bldr_club_channel' },
      },
      apns: {
        headers: { 'apns-priority': '10' },
        payload: {
          aps: { alert: { title: record.title, body: record.message }, sound: 'default', badge: 1 },
        },
      },
      data: {
        type: String(record.action_type ?? record.type ?? 'bldr_club_event'),
        notification_type: String(record.type ?? 'info'),
        action_data: JSON.stringify(record.action_data ?? {}),
      },
    })

    if (!result.ok) {
      if (result.invalidToken) await clearInvalidTokens(admin, [profile.fcm_token])
      console.warn(`bldr-club-notifier: FCM falhou (${result.status} ${result.errorCode ?? ''})`)
      return json({
        success: false,
        error_code: result.errorCode ?? null,
        invalid_token_removed: result.invalidToken,
      }, result.invalidToken ? 200 : 502)
    }
    return json({ success: true, category })
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Erro inesperado.'
    console.error('bldr-club-notifier:', message)
    const status = err instanceof FcmAuthError ? 502 : err instanceof FcmConfigError ? 500 : 500
    return json({ error: message }, status)
  }
})
