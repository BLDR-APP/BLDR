// Ciclo de vida dos tokens Garmin (D01 §2–§3, §6) — Garmin Rev 2.1/2.2.
//
// * Access token: 24 h (`expires_in`). Renovar com margem ≥ 600 s.
// * Refresh token: 3 meses; CADA renovação devolve um refresh token novo
//   ("request a new short-lived access token with the last refresh token
//   received", D01 §3). O antigo deve ser tratado como consumido.
// * Renovação só no backend (client_secret), nunca no app.
//
// Rev 2.2 — LEASE de renovação. A concorrência otimista da Rev 2.1 protegia
// só a GRAVAÇÃO: duas funções podiam enviar o MESMO refresh token à Garmin;
// a segunda recebia invalid_grant e podia marcar reauth_required antes da
// primeira gravar, descartando os tokens novos. Agora:
//   1. claimLease: UPDATE condicional (lease livre ou vencido) grava
//      refresh_lease_id/until. Só quem ganha chama a Garmin.
//   2. A gravação dos tokens novos e o reauth são condicionados ao lease_id
//      (não ao updated_at: atualizar permissões no meio não derruba a
//      renovação).
//   3. Quem não ganha o lease espera o vencedor (releituras curtas) e usa o
//      token dele; se não aparecer, devolve `transient` (nunca reauth).
//   4. Repetição só quando a Garmin certamente não processou (429/503). Em
//      rede/timeout/500 a rotação pode ter ocorrido: não repetir com o mesmo
//      refresh token (devolve transient; o lease vence sozinho).
//
// Sem refresh a cada tela; sem cron (renovação só quando o BLDR vai falar
// com a Garmin ou quando o refresh token está perto de vencer).
import {
  type DeregistrationResult, GarminAuthError, type GarminTokenSet, isSafeToRetryRefresh,
  isTransientStatus, needsRefresh,
} from './garmin.ts'

export interface StoredTokens {
  accessToken: string
  refreshToken: string | null
  expiresAt: string | null
  refreshExpiresAt: string | null
  updatedAt: string
  status: 'connected' | 'reauth_required'
  leaseUntil?: string | null
}

export interface TokenDeps {
  read(userId: string): Promise<StoredTokens | null>
  /// UPDATE … SET refresh_lease_id, refresh_lease_until WHERE user_id = ? AND
  /// (refresh_lease_until IS NULL OR refresh_lease_until < now). true se ganhou.
  claimLease(userId: string, leaseId: string, until: string): Promise<boolean>
  /// UPDATE tokens … WHERE refresh_lease_id = leaseId (limpa o lease). true se gravou.
  writeRefreshed(userId: string, leaseId: string, set: GarminTokenSet): Promise<boolean>
  /// status = reauth_required WHERE refresh_lease_id = leaseId (limpa o lease).
  markReauth(userId: string, leaseId: string): Promise<void>
  /// Sem refresh token guardado: reauth direto (não há o que disputar).
  markReauthNoRefresh(userId: string): Promise<void>
  refresh(refreshToken: string): Promise<GarminTokenSet>
  now?(): number
  sleep?(ms: number): Promise<void>
  newLeaseId?(): string
}

export type FreshToken =
  | { kind: 'ok'; accessToken: string; refreshed: boolean }
  | { kind: 'missing' } // sem conexão
  | { kind: 'reauth' } // refresh recusado de forma definitiva → reconectar
  | { kind: 'transient' } // Garmin indisponível ou renovação em andamento

export const LEASE_MS = 30_000
const WAIT_STEPS_MS = [500, 1000, 1500, 2000]

export async function ensureFreshToken(
  deps: TokenDeps, userId: string, opts: { force?: boolean } = {},
): Promise<FreshToken> {
  const now = () => deps.now?.() ?? Date.now()
  const row = await deps.read(userId)
  if (!row) return { kind: 'missing' }
  if (row.status === 'reauth_required') return { kind: 'reauth' }
  if (!opts.force && !needsRefresh(row.expiresAt, now())) {
    return { kind: 'ok', accessToken: row.accessToken, refreshed: false }
  }
  if (!row.refreshToken) {
    await deps.markReauthNoRefresh(userId)
    return { kind: 'reauth' }
  }

  const leaseId = deps.newLeaseId?.() ?? crypto.randomUUID()
  const until = new Date(now() + LEASE_MS).toISOString()
  if (!(await deps.claimLease(userId, leaseId, until))) {
    return await waitForWinner(deps, userId, row, now)
  }
  // Com o lease, relê: outro processo pode ter renovado entre a 1ª leitura
  // e o claim — nesse caso o refresh token guardado já é o novo.
  const current = await deps.read(userId)
  if (!current) return { kind: 'missing' }
  if (current.status === 'reauth_required') return { kind: 'reauth' }
  if (current.updatedAt !== row.updatedAt && !needsRefresh(current.expiresAt, now()) && !opts.force) {
    return { kind: 'ok', accessToken: current.accessToken, refreshed: true }
  }
  const refreshToken = current.refreshToken ?? row.refreshToken

  for (let attempt = 1; attempt <= 2; attempt++) {
    let set: GarminTokenSet
    try {
      set = await deps.refresh(refreshToken)
    } catch (e) {
      const status = e instanceof GarminAuthError ? e.status : 0
      if (isSafeToRetryRefresh(status) && attempt < 2) {
        await deps.sleep?.(1000)
        continue
      }
      if (isTransientStatus(status)) return { kind: 'transient' }
      // 400/401 (invalid_grant…) com o lease: ninguém mais usou este
      // refresh token — recusa genuína.
      await deps.markReauth(userId, leaseId)
      return { kind: 'reauth' }
    }
    if (await deps.writeRefreshed(userId, leaseId, set)) {
      return { kind: 'ok', accessToken: set.accessToken, refreshed: true }
    }
    // Lease perdido (venceu e outro assumiu): o token deste processo ainda é
    // válido para esta chamada, mas não é gravado por cima do vencedor.
    return { kind: 'ok', accessToken: set.accessToken, refreshed: true }
  }
  return { kind: 'transient' }
}

async function waitForWinner(
  deps: TokenDeps, userId: string, before: StoredTokens, now: () => number,
): Promise<FreshToken> {
  for (const ms of WAIT_STEPS_MS) {
    await (deps.sleep ?? ((t) => new Promise((r) => setTimeout(r, t))))(ms)
    const after = await deps.read(userId)
    if (!after) return { kind: 'missing' }
    if (after.status === 'reauth_required') return { kind: 'reauth' }
    if (after.updatedAt !== before.updatedAt && !needsRefresh(after.expiresAt, now())) {
      return { kind: 'ok', accessToken: after.accessToken, refreshed: true }
    }
  }
  return { kind: 'transient' }
}

/// Resultado da desconexão iniciada pelo BLDR. Só `revoked` e
/// `already_removed` confirmam que a Garmin não tem mais o registro.
export type DisconnectOutcome =
  | 'revoked' // DELETE 2xx
  | 'already_removed' // DELETE 404
  | 'local_only' // credenciais inválidas: tokens apagados no BLDR, revogação NÃO confirmada
  | 'retry' // falha temporária: nada apagado
  | 'not_connected'

export interface DisconnectDeps extends TokenDeps {
  deregister(accessToken: string): Promise<DeregistrationResult>
  deleteTokens(userId: string): Promise<void>
}

/// D01 §6. Nunca trata 401 como revogação. `forceLocal` (pedido explícito do
/// usuário após uma falha temporária, ou exclusão de conta) apaga os tokens
/// mesmo sem confirmar a revogação — o direito de desconectar não fica
/// bloqueado indefinidamente.
export async function disconnectGarmin(
  deps: DisconnectDeps, userId: string, opts: { forceLocal?: boolean } = {},
): Promise<DisconnectOutcome> {
  const fresh = await ensureFreshToken(deps, userId)
  if (fresh.kind === 'missing') return 'not_connected'
  if (fresh.kind === 'reauth') return localOnly(deps, userId)
  if (fresh.kind === 'transient') return opts.forceLocal ? localOnly(deps, userId) : 'retry'

  let result = await deps.deregister(fresh.accessToken)
  if (result === 'unauthorized' && !fresh.refreshed) {
    // Token recusado antes do vencimento calculado: renovar uma vez e repetir.
    const again = await ensureFreshToken(deps, userId, { force: true })
    if (again.kind === 'ok') result = await deps.deregister(again.accessToken)
    else if (again.kind === 'transient') return opts.forceLocal ? localOnly(deps, userId) : 'retry'
    else return localOnly(deps, userId)
  }
  switch (result) {
    case 'revoked':
      await deps.deleteTokens(userId)
      return 'revoked'
    case 'not_found':
      await deps.deleteTokens(userId)
      return 'already_removed'
    case 'unauthorized':
      // Token novo e ainda recusado: não há como agir na Garmin.
      return localOnly(deps, userId)
    default:
      return opts.forceLocal ? localOnly(deps, userId) : 'retry'
  }
}

async function localOnly(deps: DisconnectDeps, userId: string): Promise<DisconnectOutcome> {
  await deps.deleteTokens(userId)
  return 'local_only'
}

/// Refresh token perto de vencer (D01 §3: 3 meses) → renovação oportunista.
export const REFRESH_AGING_MS = 14 * 24 * 3600 * 1000
export function refreshTokenAging(row: StoredTokens | null, now = Date.now()): boolean {
  if (!row?.refreshExpiresAt || row.status !== 'connected') return false
  const t = new Date(row.refreshExpiresAt).getTime()
  return Number.isFinite(t) && t - now <= REFRESH_AGING_MS
}

// deno-lint-ignore no-explicit-any
export function supabaseTokenDeps(admin: any, refresh: TokenDeps['refresh']): TokenDeps {
  const tokens = () => admin.schema('bldr_club').from('garmin_tokens')
  const stamp = () => new Date().toISOString()
  return {
    async read(userId) {
      const { data, error } = await tokens()
        .select('access_token, refresh_token, expires_at, refresh_expires_at, updated_at, status, refresh_lease_until')
        .eq('user_id', userId).maybeSingle()
      if (error) throw new Error('garmin_tokens read')
      if (!data) return null
      return {
        accessToken: data.access_token,
        refreshToken: data.refresh_token,
        expiresAt: data.expires_at,
        refreshExpiresAt: data.refresh_expires_at,
        updatedAt: data.updated_at,
        status: data.status,
        leaseUntil: data.refresh_lease_until,
      }
    },
    async claimLease(userId, leaseId, until) {
      const { data, error } = await tokens()
        .update({ refresh_lease_id: leaseId, refresh_lease_until: until })
        .eq('user_id', userId).eq('status', 'connected')
        .or(`refresh_lease_until.is.null,refresh_lease_until.lt.${stamp()}`)
        .select('user_id')
      return !error && Array.isArray(data) && data.length === 1
    },
    async writeRefreshed(userId, leaseId, set) {
      const { data, error } = await tokens().update({
        access_token: set.accessToken,
        // Garmin sempre devolve um refresh novo; se faltar, não perder o atual.
        ...(set.refreshToken ? { refresh_token: set.refreshToken } : {}),
        expires_at: set.expiresAt,
        ...(set.refreshExpiresAt ? { refresh_expires_at: set.refreshExpiresAt } : {}),
        status: 'connected',
        refresh_lease_id: null,
        refresh_lease_until: null,
        updated_at: stamp(),
      }).eq('user_id', userId).eq('refresh_lease_id', leaseId).select('user_id')
      return !error && Array.isArray(data) && data.length === 1
    },
    async markReauth(userId, leaseId) {
      await tokens().update({
        status: 'reauth_required', refresh_lease_id: null, refresh_lease_until: null, updated_at: stamp(),
      }).eq('user_id', userId).eq('refresh_lease_id', leaseId)
    },
    async markReauthNoRefresh(userId) {
      await tokens().update({ status: 'reauth_required', updated_at: stamp() })
        .eq('user_id', userId).is('refresh_token', null)
    },
    refresh,
  }
}
