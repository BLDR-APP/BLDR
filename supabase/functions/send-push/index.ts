import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { timingSafeEqual } from '../_shared/cron_auth.ts'
import {
  FcmAuthError, FcmConfigError, getFcmAccessToken, mapPool, readFcmCredentials, sendFcm,
} from '../_shared/fcm.ts'
import {
  clearInvalidTokens, fetchAllPages, filterByCategory, isCategory, type NotificationCategory,
  PREFS_BATCH,
} from '../_shared/notification_preferences.ts'
import { currentStreak, dayKey } from '../_shared/streak.ts'

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, content-type',
}

// ─── Types ────────────────────────────────────────────────────────────────────

interface Segment {
  is_club_member?: boolean
  min_streak?: number
  platform?: 'ios' | 'android' | 'all'
}

interface Target {
  mode: 'all' | 'segment' | 'user'
  user_id?: string
  segment?: Segment
}

interface PushPayload {
  title: string
  body: string
  type?: string
  /** Categoria opcional (workout|rest|progress|community|hydration|havok).
   *  Sem categoria = comunicado geral: respeita só o controle geral.
   *  Valor fora da lista = 400. */
  category?: string
  action_data?: Record<string, unknown>
  target: Target
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

const JSON_HEADERS = { ...CORS, 'Content-Type': 'application/json' }
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: JSON_HEADERS })

const CONCURRENCY = 50

interface ProfileRow {
  id: string
  fcm_token: string
  notifications_enabled: boolean | null
  timezone?: string | null
}

// deno-lint-ignore no-explicit-any
type Admin = any

/** Usuários com streak atual ≥ [min] pelas regras oficiais (ver _shared/streak.ts). */
async function filterByStreak(admin: Admin, rows: ProfileRow[], min: number): Promise<ProfileRow[]> {
  const windowDays = Math.max(60, min + 2)
  const since = new Date(Date.now() - windowDays * 86400000).toISOString()
  const out: ProfileRow[] = []
  for (let i = 0; i < rows.length; i += PREFS_BATCH) {
    const batch = rows.slice(i, i + PREFS_BATCH)
    const ids = batch.map((r) => r.id)
    const [personal, club] = await Promise.all([
      fetchAllPages<{ user_id: string; completed_at: string }>((from, to) =>
        admin.from('user_workouts').select('user_id, completed_at')
          .in('user_id', ids).not('completed_at', 'is', null).gte('completed_at', since)
          .order('user_id').order('completed_at').range(from, to)),
      fetchAllPages<{ user_id: string; completed_at: string }>((from, to) =>
        admin.from('club_user_workouts').select('user_id, completed_at')
          .in('user_id', ids).not('completed_at', 'is', null).gte('completed_at', since)
          .order('user_id').order('completed_at').range(from, to)),
    ])
    const tzOf = new Map(batch.map((r) => [r.id, r.timezone ?? null]))
    const days = new Map<string, Set<string>>()
    for (const w of [...personal, ...club]) {
      const set = days.get(w.user_id) ?? new Set<string>()
      set.add(dayKey(w.completed_at, tzOf.get(w.user_id)))
      days.set(w.user_id, set)
    }
    const now = new Date()
    for (const r of batch) {
      const set = days.get(r.id)
      if (set && currentStreak(set, dayKey(now, r.timezone)) >= min) out.push(r)
    }
  }
  return out
}

async function logPush(admin: Admin, p: PushPayload, sent: number, failed: number, notes: string | null) {
  const { error } = await admin.from('push_notifications_log').insert({
    title: p.title,
    body: p.body,
    type: p.type ?? null,
    target_mode: p.target.mode,
    target_segment: p.target.segment ?? null,
    sent_count: sent,
    failed_count: failed,
    notes,
    created_at: new Date().toISOString(),
  })
  if (error) console.warn(`send-push: log falhou (${error.code ?? 'erro'})`)
}

// ─── Main handler ─────────────────────────────────────────────────────────────

serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS })

  // Auth: segredo compartilhado com o BLDR Admin (Gerenciador de Notificações).
  const webhookSecret = Deno.env.get('GESTAO_WEBHOOK_SECRET') ?? ''
  const authHeader = req.headers.get('Authorization') ?? ''
  if (!webhookSecret || !timingSafeEqual(authHeader, `Bearer ${webhookSecret}`)) {
    return json({ error: 'Unauthorized' }, 401)
  }

  let payload: PushPayload
  try {
    payload = (await req.json()) as PushPayload
  } catch (_) {
    return json({ error: 'JSON inválido' }, 400)
  }
  const { title, body, type, action_data, target, category } = payload ?? ({} as PushPayload)
  if (typeof title !== 'string' || !title.trim() || typeof body !== 'string' || !body.trim()) {
    return json({ error: 'title e body são obrigatórios' }, 400)
  }
  if (!target || !['all', 'segment', 'user'].includes(target.mode)) {
    return json({ error: 'target.mode inválido' }, 400)
  }
  if (target.mode === 'user' && typeof target.user_id !== 'string') {
    return json({ error: 'target.user_id obrigatório no modo user' }, 400)
  }
  if (category != null && !isCategory(category)) {
    return json({ error: `category inválida: ${category}` }, 400)
  }
  const minStreak = Number(target.segment?.min_streak ?? 0)
  if (target.mode === 'segment' && (!Number.isFinite(minStreak) || minStreak < 0)) {
    return json({ error: 'segment.min_streak inválido' }, 400)
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL')
  const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
  if (!supabaseUrl || !supabaseKey) return json({ error: 'Configuração do Supabase ausente.' }, 500)
  const supabase = createClient(supabaseUrl, supabaseKey)

  try {
    const creds = readFcmCredentials({
      projectId: 'FIREBASE_PROJECT_ID',
      clientEmail: 'FIREBASE_CLIENT_EMAIL',
      privateKey: 'FIREBASE_PRIVATE_KEY',
    })

    // ── Destinatários (paginado, controle geral sempre aplicado) ───────────
    const select = 'id, fcm_token, notifications_enabled, timezone'
    let rows: ProfileRow[]
    if (target.mode === 'user') {
      const { data, error } = await supabase.from('user_profiles').select(select)
        .eq('id', target.user_id).not('fcm_token', 'is', null).maybeSingle()
      if (error) throw error
      rows = data ? [data as ProfileRow] : []
    } else {
      const seg = target.mode === 'segment' ? target.segment ?? {} : {}
      rows = await fetchAllPages<ProfileRow>((from, to) => {
        let q = supabase.from('user_profiles').select(select)
          .not('fcm_token', 'is', null).eq('notifications_enabled', true)
        if (seg.is_club_member !== undefined) q = q.eq('is_club_member', seg.is_club_member)
        if (seg.platform && seg.platform !== 'all') q = q.eq('platform_type', seg.platform)
        return q.order('id').range(from, to)
      })
      if (target.mode === 'segment' && minStreak > 0) {
        rows = await filterByStreak(supabase, rows, minStreak)
      }
    }

    let muted = 0
    let suspended = 0
    if (category) {
      const outcome = await filterByCategory(supabase, rows, category as NotificationCategory)
      rows = outcome.allowed
      muted = outcome.muted
      suspended = outcome.suspended
    } else {
      const before = rows.length
      rows = rows.filter((r) => r.notifications_enabled !== false)
      muted = before - rows.length
    }

    // Deduplicação: um envio por token.
    const tokens = [...new Set(rows.map((r) => r.fcm_token).filter(Boolean))]

    if (tokens.length === 0) {
      await logPush(supabase, payload, 0, 0, 'Nenhum token FCM encontrado para o alvo')
      return json({
        sent: 0,
        failed: 0,
        invalid_tokens_removed: 0,
        muted,
        suspended,
        warning: suspended > 0
          ? 'Preferências de notificação indisponíveis; envio opcional suspenso.'
          : 'Nenhum dispositivo com token FCM encontrado para este alvo.',
      })
    }

    const accessToken = await getFcmAccessToken(creds)
    const data: Record<string, string> = {
      type: type ?? 'info',
      action_data: action_data ? JSON.stringify(action_data) : '{}',
    }
    const results = await mapPool(tokens, CONCURRENCY, (token) =>
      sendFcm(creds.projectId, accessToken, {
        token,
        notification: { title, body },
        data,
        apns: { payload: { aps: { sound: 'default', badge: 1 } } },
        android: { notification: { sound: 'default', channel_id: 'bldr_push_channel' } },
      }))

    const sent = results.filter((r) => r.ok).length
    const failed = results.length - sent
    const invalid = tokens.filter((_, i) => results[i].invalidToken)
    const removed = invalid.length > 0 ? await clearInvalidTokens(supabase, invalid) : 0

    await logPush(supabase, payload, sent, failed, null)
    return json({
      sent,
      failed,
      invalid_tokens_removed: removed,
      muted,
      suspended,
      warning: failed > 0 ? `${failed} envio(s) falharam.` : null,
    }, sent === 0 && failed > 0 ? 502 : 200)
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Erro inesperado.'
    console.error('send-push:', message)
    const status = err instanceof FcmAuthError ? 502 : 500
    return json({ error: err instanceof FcmConfigError ? message : 'Falha ao enviar push.' }, status)
  }
})
