// Ciclo de vida dos tokens Garmin (D01 §2–§3, §6) — Garmin Rev 2.1, R1.
//
// * Access token: 24 h (`expires_in`). Renovar com margem ≥ 600 s.
// * Refresh token: 3 meses; CADA renovação devolve um refresh token novo,
//   que precisa ser guardado junto com o access token novo.
// * Renovação só no backend (client_secret), nunca no app.
//
// Sem refresh a cada tela: `ensureFreshToken` só é chamado quando o BLDR vai
// falar com a Garmin (desconexão, renovação oportunista no PUSH).
//
// Concorrência: a gravação é condicionada ao `updated_at` lido (otimista).
// Quem perde a corrida relê e usa os tokens do vencedor — sem loops (no
// máximo 1 nova tentativa em falha transitória).
import {
  type DeregistrationResult, GarminAuthError, type GarminTokenSet, isTransientStatus, needsRefresh,
} from './garmin.ts'

export interface StoredTokens {
  accessToken: string
  refreshToken: string | null
  expiresAt: string | null
  refreshExpiresAt: string | null
  updatedAt: string
  status: 'connected' | 'reauth_required'
}

export interface TokenDeps {
  read(userId: string): Promise<StoredTokens | null>
  /// UPDATE … WHERE user_id = ? AND updated_at = prevUpdatedAt. true se gravou.
  writeRefreshed(userId: string, prevUpdatedAt: string, set: GarminTokenSet): Promise<boolean>
  /// Marca `reauth_required` (condicionado ao mesmo `updated_at`).
  markReauth(userId: string, prevUpdatedAt: string): Promise<void>
  refresh(refreshToken: string): Promise<GarminTokenSet>
  now?(): number
}

export type FreshToken =
  | { kind: 'ok'; accessToken: string; refreshed: boolean }
  | { kind: 'missing' } // sem conexão
  | { kind: 'reauth' } // refresh recusado de forma definitiva → reconectar
  | { kind: 'transient' } // Garmin indisponível agora

const MAX_ATTEMPTS = 2

export async function ensureFreshToken(
  deps: TokenDeps, userId: string, opts: { force?: boolean } = {},
): Promise<FreshToken> {
  const row = await deps.read(userId)
  if (!row) return { kind: 'missing' }
  if (row.status === 'reauth_required') return { kind: 'reauth' }
  const now = deps.now?.() ?? Date.now()
  if (!opts.force && !needsRefresh(row.expiresAt, now)) {
    return { kind: 'ok', accessToken: row.accessToken, refreshed: false }
  }
  if (!row.refreshToken) {
    await deps.markReauth(userId, row.updatedAt)
    return { kind: 'reauth' }
  }

  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    let set: GarminTokenSet
    try {
      set = await deps.refresh(row.refreshToken)
    } catch (e) {
      const status = e instanceof GarminAuthError ? e.status : 0
      if (isTransientStatus(status)) {
        if (attempt < MAX_ATTEMPTS) continue
        return { kind: 'transient' }
      }
      // Recusa definitiva. Antes de pedir reconexão, ver se outra execução
      // já renovou (o refresh token que usamos pode ter sido trocado).
      const winner = await adoptConcurrent(deps, userId, row, now)
      if (winner) return winner
      await deps.markReauth(userId, row.updatedAt)
      return { kind: 'reauth' }
    }
    if (await deps.writeRefreshed(userId, row.updatedAt, set)) {
      return { kind: 'ok', accessToken: set.accessToken, refreshed: true }
    }
    // Perdemos a corrida: vale o que está gravado (resposta fora de ordem
    // nunca sobrescreve uma gravação mais nova).
    const winner = await adoptConcurrent(deps, userId, row, now)
    return winner ?? { kind: 'transient' }
  }
  return { kind: 'transient' }
}

async function adoptConcurrent(
  deps: TokenDeps, userId: string, before: StoredTokens, now: number,
): Promise<FreshToken | null> {
  const after = await deps.read(userId)
  if (!after || after.updatedAt === before.updatedAt) return null
  if (after.status === 'reauth_required') return { kind: 'reauth' }
  if (needsRefresh(after.expiresAt, now)) return null
  return { kind: 'ok', accessToken: after.accessToken, refreshed: true }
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
/// usuário após uma falha temporária) apaga os tokens mesmo sem confirmar a
/// revogação — o direito de desconectar não fica bloqueado indefinidamente.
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

// deno-lint-ignore no-explicit-any
export function supabaseTokenDeps(admin: any, refresh: TokenDeps['refresh']): TokenDeps {
  const tokens = () => admin.schema('bldr_club').from('garmin_tokens')
  return {
    async read(userId) {
      const { data, error } = await tokens()
        .select('access_token, refresh_token, expires_at, refresh_expires_at, updated_at, status')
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
      }
    },
    async writeRefreshed(userId, prev, set) {
      const { data, error } = await tokens().update({
        access_token: set.accessToken,
        // Garmin sempre devolve um refresh novo; se faltar, não perder o atual.
        ...(set.refreshToken ? { refresh_token: set.refreshToken } : {}),
        expires_at: set.expiresAt,
        ...(set.refreshExpiresAt ? { refresh_expires_at: set.refreshExpiresAt } : {}),
        status: 'connected',
        updated_at: new Date().toISOString(),
      }).eq('user_id', userId).eq('updated_at', prev).select('user_id')
      return !error && Array.isArray(data) && data.length === 1
    },
    async markReauth(userId, prev) {
      await tokens().update({ status: 'reauth_required', updated_at: new Date().toISOString() })
        .eq('user_id', userId).eq('updated_at', prev)
    },
    refresh,
  }
}
