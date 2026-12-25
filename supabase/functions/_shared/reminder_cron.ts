// Corpo comum dos Crons de lembrete (enviar-lembrete, enviar-hidratacao).
// Mantém o payload FCM e as respostas das versões anteriores, adicionando:
// autenticação do Cron, paginação, categoria, concorrência limitada,
// limpeza segura de tokens e status HTTP verdadeiro.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { authorizeCron } from './cron_auth.ts'
import {
  FcmAuthError, FcmConfigError, getFcmAccessToken, mapPool, readFcmCredentials, sendFcm,
} from './fcm.ts'
import {
  clearInvalidTokens, fetchAllPages, filterByCategory, type NotificationCategory,
} from './notification_preferences.ts'

export interface ReminderConfig {
  name: string
  category: NotificationCategory
  title: string
  body: string
  apnsBody: string
  successMessage: string
}

const JSON_HEADERS = { 'Content-Type': 'application/json' }
const CONCURRENCY = 25

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { headers: JSON_HEADERS, status })
}

export async function runReminderCron(req: Request, cfg: ReminderConfig): Promise<Response> {
  const auth = authorizeCron(req)
  if (!auth.ok) return json({ error: auth.error }, auth.status)

  try {
    const creds = readFcmCredentials({
      projectId: 'FCM_PROJECT_ID', clientEmail: 'FCM_CLIENT_EMAIL', privateKey: 'FCM_PRIVATE_KEY',
    })
    const url = Deno.env.get('SUPABASE_URL')
    const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
    if (!url || !key) return json({ error: 'Configuração do Supabase ausente.' }, 500)
    const admin = createClient(url, key)

    const rows = await fetchAllPages<{ id: string; fcm_token: string; notifications_enabled: boolean }>(
      (from, to) => admin.from('user_profiles')
        .select('id, fcm_token, notifications_enabled')
        .eq('notifications_enabled', true)
        .not('fcm_token', 'is', null)
        .order('id')
        .range(from, to),
    )

    const outcome = await filterByCategory(admin, rows, cfg.category)
    // Um token por usuário; tokens repetidos entre contas saem uma vez só.
    const seen = new Set<string>()
    const targets = outcome.allowed.filter((p) => p.fcm_token && !seen.has(p.fcm_token) && seen.add(p.fcm_token))

    if (targets.length === 0) {
      return json({
        message: 'Nenhum usuário com token FCM encontrado.',
        silenciados: outcome.muted,
        suspensos: outcome.suspended,
        modo_preferencias: outcome.mode,
      })
    }

    const accessToken = await getFcmAccessToken(creds)
    const results = await mapPool(targets, CONCURRENCY, (p) =>
      sendFcm(creds.projectId, accessToken, {
        token: p.fcm_token,
        notification: { title: cfg.title, body: cfg.body },
        android: { priority: 'high', notification: { sound: 'default' } },
        apns: {
          headers: { 'apns-priority': '10' },
          payload: {
            aps: { alert: { title: cfg.title, body: cfg.apnsBody }, sound: 'default', badge: 1 },
          },
        },
      }))

    const successes = results.filter((r) => r.ok).length
    const invalid = targets.filter((_, i) => results[i].invalidToken).map((p) => p.fcm_token)
    const removed = invalid.length > 0 ? await clearInvalidTokens(admin, invalid) : 0
    const failures = results.length - successes

    return json({
      message: cfg.successMessage,
      total: targets.length,
      sucessos: successes,
      falhas: failures,
      tokens_invalidos_removidos: removed,
      silenciados: outcome.muted,
      suspensos: outcome.suspended,
      modo_preferencias: outcome.mode,
    }, failures > 0 && successes === 0 ? 502 : 200)
  } catch (err) {
    const status = err instanceof FcmConfigError ? 500 : err instanceof FcmAuthError ? 502 : 500
    const message = err instanceof Error ? err.message : 'Erro inesperado.'
    console.error(`Erro na Edge Function (${cfg.name}):`, message)
    return json({ error: message }, status)
  }
}
