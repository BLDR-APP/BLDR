// Recepção durável e processamento do PUSH Garmin — Rev 2.1, R2.
//
// D02/D03 §4: timeout de 30 s; responder 200 ANTES de processar; sem 200 a
// Garmin reenvia 1×/h por 7 dias. Para cumprir isso SEM perder dados:
//   1. receivePush: valida, minimiza e GRAVA cada entrada em
//      bldr_club.garmin_push_events (um insert em lote). Só então 200.
//      Falha ao gravar → 500 → a Garmin reenvia (nada se perde).
//   2. processPending: roda depois da resposta (EdgeRuntime.waitUntil) e lê
//      do banco. Rev 2.2: claim ATÔMICO (RPC garmin_claim_push_events, FOR
//      UPDATE SKIP LOCKED) marca 'processing' com lease; dois processadores
//      nunca pegam a mesma linha. Se a instância morrer, o lease vence (5 min)
//      e a linha volta a ser elegível. Falha → 'error' com backoff
//      exponencial (next_attempt_at); após MAX_ATTEMPTS → 'dead' (mantida,
//      nunca purgada em silêncio). Inválido permanente → 'ignored'.
//   3. Recuperação SEM novo PUSH: modo dreno (`garmin-activities` com
//      x-cron-secret) — o agendamento (pg_cron) é proposta em HOLD.
import {
  activityEventIsNewer, activityExtras, findOverlap, healthReplaces, normalizeGarminActivity,
  normalizeHealthSummary, pushEntries, pushScope, type PushRow, toPushRow,
} from './garmin_push.ts'

// deno-lint-ignore no-explicit-any
type Json = Record<string, any>

export const MAX_ATTEMPTS = 5
export const BATCH = 50

export interface StoredRow extends PushRow {
  id: number
  user_id: string | null
  /// Já incrementado pelo claim (conta tentativas mesmo se a instância morrer).
  attempts: number
  received_at: string
  /// Rev 2.4: recebido com GARMIN_SIMULATION_MODE=true (Data Generator /
  /// verificação). Nunca normalizado nem aplicado (inclusive controle).
  simulated?: boolean
}

/// Backoff após a n-ésima tentativa falha: 2, 4, 8, 16 min… teto de 6 h.
export function backoffMs(attempts: number): number {
  return Math.min(2 ** Math.max(1, attempts) * 60_000, 6 * 3600_000)
}

export interface IngestDeps {
  /// garmin_user_id → user_id BLDR (só os ids pedidos).
  resolveUsers(garminUserIds: string[]): Promise<Map<string, string>>
  /// INSERT … ON CONFLICT (summary_type, logical_key, content_hash) DO NOTHING.
  /// Devolve quantas linhas foram realmente inseridas. Lança em falha.
  insertRows(rows: (PushRow & { user_id: string | null; status: string; outcome: string | null; simulated?: boolean })[]): Promise<number>
}

export interface ReceiveResult {
  ok: boolean // false → responder 500 (Garmin reenvia)
  received: number
  stored: number
  duplicates: number
  unknown_user: number
  out_of_scope: number
}

export async function receivePush(
  payload: unknown, deps: IngestDeps, opts: { simulated?: boolean } = {},
): Promise<ReceiveResult> {
  const entries = pushEntries(payload)
  const result: ReceiveResult = {
    ok: true, received: entries.length, stored: 0, duplicates: 0, unknown_user: 0, out_of_scope: 0,
  }
  if (entries.length === 0) return result
  const ids = [...new Set(entries.map((x) => x.entry.userId).filter((u): u is string => typeof u === 'string'))]
  let users: Map<string, string>
  try { users = await deps.resolveUsers(ids) } catch (_) { return { ...result, ok: false } }

  const rows = []
  for (const { type, entry } of entries) {
    const row = { ...(await toPushRow(type, entry)), simulated: opts.simulated === true }
    const userId = row.garmin_user_id ? users.get(row.garmin_user_id) ?? null : null
    const scope = pushScope(type)
    if (!userId) {
      // Usuário desconhecido (desconectado ou nunca ligado): nada de conteúdo.
      result.unknown_user++
      rows.push({ ...row, payload: null, user_id: null, status: 'ignored', outcome: 'unknown_user' })
    } else if (scope === 'out_of_scope') {
      result.out_of_scope++
      rows.push({ ...row, payload: null, user_id: userId, status: 'ignored', outcome: 'out_of_scope' })
    } else {
      rows.push({ ...row, user_id: userId, status: 'received', outcome: null })
    }
  }
  try {
    const inserted = await deps.insertRows(rows)
    result.stored = inserted
    result.duplicates = rows.length - inserted
  } catch (_) {
    return { ...result, ok: false }
  }
  return result
}

export type FinishStatus = 'processed' | 'ignored' | 'error' | 'dead'

export interface ProcessDeps {
  /// Claim atômico das linhas elegíveis (received/error vencidas ou
  /// processing com lease vencido), já em 'processing' e com attempts + 1.
  claim(limit: number): Promise<StoredRow[]>
  finish(id: number, status: FinishStatus, outcome: string, nextAttemptAt: string | null): Promise<void>
  /// A conexão ainda existe? Evita recriar dados após desconexão/exclusão.
  isConnected(userId: string): Promise<boolean>
  now?(): number
  deleteTokens(userId: string): Promise<void>
  updatePermissions(userId: string, permissions: string[]): Promise<void>
  /// Atividades de OUTROS provedores que se sobrepõem à janela.
  overlapping(userId: string, startedAt: string, endedAt: string):
    Promise<{ id: string; provider: string; started_at: string; ended_at: string }[]>
  /// Insere; se já existe (provider, external_activity_id), só atualiza
  /// enquanto 'pending' E se o evento for mais novo que o aplicado
  /// (`source_event_at`). Confirmada/descartada nunca muda → XP uma vez.
  upsertActivity(userId: string, activity: Json, eventAt: string): Promise<'inserted' | 'updated' | 'kept' | 'stale'>
  /// Insere ou substitui conforme healthReplaces (D02 §5.1). Devolve se gravou.
  upsertHealth(userId: string, h: Json, eventAt: string): Promise<boolean>
  /// Renovação oportunista do token (refresh token perto de vencer).
  maybeRefreshToken?(userId: string): Promise<void>
  normalizeActivities: boolean
  normalizeHealth: boolean
}

export interface ProcessResult { processed: number; errors: number; byOutcome: Record<string, number> }

export async function processPending(deps: ProcessDeps, limit = BATCH): Promise<ProcessResult> {
  const out: ProcessResult = { processed: 0, errors: 0, byOutcome: {} }
  const rows = await deps.claim(limit)
  const now = deps.now?.() ?? Date.now()
  const users = new Set<string>()
  for (const row of rows) {
    try {
      const outcome = await processRow(deps, row)
      await deps.finish(row.id, outcome.status, outcome.outcome, null)
      out.processed++
      out.byOutcome[outcome.outcome] = (out.byOutcome[outcome.outcome] ?? 0) + 1
      if (row.user_id && outcome.status === 'processed' && outcome.outcome !== 'deregistered') {
        users.add(row.user_id)
      }
    } catch (e) {
      out.errors++
      // Só o código do erro; nada do payload.
      const code = e instanceof Error ? e.message.slice(0, 60) : 'error'
      const dead = row.attempts >= MAX_ATTEMPTS
      const next = dead ? null : new Date(now + backoffMs(row.attempts)).toISOString()
      // Se até o finish falhar, o lease de 'processing' vence e a linha volta.
      await deps.finish(row.id, dead ? 'dead' : 'error', code, next).catch(() => {})
      if (dead) out.byOutcome.dead = (out.byOutcome.dead ?? 0) + 1
    }
  }
  if (deps.maybeRefreshToken) {
    for (const u of users) await deps.maybeRefreshToken(u).catch(() => {})
  }
  return out
}

async function processRow(
  deps: ProcessDeps, row: StoredRow,
): Promise<{ status: 'processed' | 'ignored'; outcome: string }> {
  if (!row.user_id) return { status: 'ignored', outcome: 'unknown_user' }
  const e = row.payload ?? {}
  // Desconectado/excluído depois da recepção: nada de recriar dados.
  // (deregistration/permissões também param: tokens já não existem.)
  if (!(await deps.isConnected(row.user_id))) return { status: 'ignored', outcome: 'disconnected' }
  // Simulado (Data Generator): guardado só para evidência; nunca vira
  // atividade/métrica e nunca altera conexão ou permissões reais.
  if (row.simulated) return { status: 'processed', outcome: 'simulated' }
  switch (pushScope(row.summary_type)) {
    case 'control':
      if (row.summary_type === 'deregistrations') {
        await deps.deleteTokens(row.user_id)
        return { status: 'processed', outcome: 'deregistered' }
      }
      if (Array.isArray(e.permissions)) {
        await deps.updatePermissions(row.user_id,
          e.permissions.filter((p: unknown): p is string => typeof p === 'string'))
        return { status: 'processed', outcome: 'permissions' }
      }
      return { status: 'ignored', outcome: 'invalid' }
    case 'activity': {
      if (!deps.normalizeActivities) return { status: 'processed', outcome: 'stored_raw' }
      const a = normalizeGarminActivity(e)
      if (!a) return { status: 'ignored', outcome: 'invalid' }
      const nearby = await deps.overlapping(row.user_id, a.started_at, a.ended_at)
      const dup = findOverlap(a, nearby)
      if (dup) return { status: 'processed', outcome: `duplicate_of:${dup.provider}` }
      const r = await deps.upsertActivity(row.user_id, { ...a, ...activityExtras(e) }, row.received_at)
      return { status: 'processed', outcome: `activity_${r}` }
    }
    case 'health': {
      if (!deps.normalizeHealth) return { status: 'processed', outcome: 'stored_raw' }
      const h = normalizeHealthSummary(row.summary_type, e)
      if (!h) return { status: 'ignored', outcome: 'invalid' }
      const wrote = await deps.upsertHealth(row.user_id, h, row.received_at)
      return { status: 'processed', outcome: wrote ? 'health_saved' : 'superseded' }
    }
    default:
      return { status: 'ignored', outcome: 'out_of_scope' }
  }
}

// deno-lint-ignore no-explicit-any
export function supabaseIngestDeps(admin: any): IngestDeps {
  return {
    async resolveUsers(ids) {
      const map = new Map<string, string>()
      if (ids.length === 0) return map
      const { data, error } = await admin.schema('bldr_club').from('garmin_tokens')
        .select('user_id, garmin_user_id').in('garmin_user_id', ids)
      if (error) throw new Error('resolve_users')
      for (const r of data ?? []) map.set(r.garmin_user_id, r.user_id)
      return map
    },
    async insertRows(rows) {
      const { data, error } = await admin.schema('bldr_club').from('garmin_push_events')
        .upsert(rows, { onConflict: 'summary_type,logical_key,content_hash', ignoreDuplicates: true })
        .select('id')
      if (error) throw new Error('insert_failed')
      return Array.isArray(data) ? data.length : 0
    },
  }
}

// deno-lint-ignore no-explicit-any
export function supabaseProcessDeps(admin: any, opts: {
  normalizeActivities: boolean
  normalizeHealth: boolean
  maybeRefreshToken?: (userId: string) => Promise<void>
}): ProcessDeps {
  const events = () => admin.schema('bldr_club').from('garmin_push_events')
  const tokens = () => admin.schema('bldr_club').from('garmin_tokens')
  return {
    ...opts,
    async claim(limit) {
      const { data, error } = await admin.schema('bldr_club')
        .rpc('garmin_claim_push_events', { p_limit: limit, p_max_attempts: MAX_ATTEMPTS })
      if (error) throw new Error('claim_failed')
      return data ?? []
    },
    async finish(id, status, outcome, nextAttemptAt) {
      const failed = status === 'error' || status === 'dead'
      const { error } = await events().update({
        status,
        outcome: failed ? null : outcome,
        last_error: failed ? outcome : null,
        next_attempt_at: nextAttemptAt ?? undefined,
        claimed_at: null,
        processed_at: new Date().toISOString(),
      }).eq('id', id).eq('status', 'processing')
      if (error) throw new Error('finish_failed')
    },
    async isConnected(userId) {
      const { data, error } = await tokens().select('user_id').eq('user_id', userId).maybeSingle()
      if (error) throw new Error('connected_read')
      return data != null
    },
    async deleteTokens(userId) {
      const { error } = await tokens().delete().eq('user_id', userId)
      if (error) throw new Error('tokens_delete')
    },
    async updatePermissions(userId, permissions) {
      const { error } = await tokens().update({ permissions, updated_at: new Date().toISOString() })
        .eq('user_id', userId)
      if (error) throw new Error('permissions_update')
    },
    async overlapping(userId, startedAt, endedAt) {
      const { data, error } = await admin.from('wearable_activities')
        .select('id, provider, started_at, ended_at')
        .eq('user_id', userId).neq('provider', 'garmin')
        .lt('started_at', endedAt).gt('ended_at', startedAt)
      if (error) throw new Error('overlap_read')
      return data ?? []
    },
    async upsertActivity(userId, a, eventAt) {
      const table = () => admin.from('wearable_activities')
      const { data: existing, error: readError } = await table().select('id, status, source_event_at')
        .eq('provider', 'garmin').eq('external_activity_id', a.external_activity_id).maybeSingle()
      if (readError) throw new Error('activity_read')
      if (!existing) {
        const { error } = await table().insert({
          ...a, user_id: userId, provider: 'garmin', status: 'pending', source_event_at: eventAt,
        })
        if (!error) return 'inserted'
        // Corrida com outra entrega da mesma atividade: tratar como update.
      }
      if (existing && existing.status !== 'pending') return 'kept'
      if (!activityEventIsNewer(existing?.source_event_at ?? null, eventAt)) return 'stale'
      const { data, error } = await table().update({
        ...a, source_event_at: eventAt, updated_at: new Date().toISOString(),
      }).eq('provider', 'garmin').eq('external_activity_id', a.external_activity_id)
        .eq('status', 'pending')
        .or(`source_event_at.is.null,source_event_at.lte.${eventAt}`)
        .select('id')
      if (error) throw new Error('activity_update')
      return Array.isArray(data) && data.length === 1 ? 'updated' : 'stale'
    },
    async upsertHealth(userId, h, eventAt) {
      const table = () => admin.from('garmin_health_summaries')
      const key = { user_id: userId, summary_type: h.summary_type, start_time_s: h.start_time_s }
      const { data: existing, error: readError } = await table().select('duration_s, received_at')
        .match(key).maybeSingle()
      if (readError) throw new Error('health_read')
      if (!healthReplaces(existing?.duration_s ?? null, h.duration_s, existing?.received_at ?? null, eventAt)) {
        return false
      }
      // received_at = momento em que a GARMIN entregou (ordem de precedência).
      const row = { ...key, ...h, received_at: eventAt }
      if (!existing) {
        const { error } = await table().insert(row)
        if (!error) return true
      }
      // Condicional: nunca troca por versão mais curta, nem por uma de mesma
      // duração entregue antes da gravada.
      const { data, error } = await table().update(row).match(key)
        .or(`duration_s.lt.${h.duration_s},and(duration_s.eq.${h.duration_s},received_at.lte.${eventAt})`)
        .select('user_id')
      if (error) throw new Error('health_update')
      return Array.isArray(data) && data.length === 1
    },
  }
}
