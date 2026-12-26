// Conclusão da conexão Garmin (OAuth2 PKCE), única para os dois caminhos:
//   * garmin-oauth-callback — a Garmin redireciona o navegador para o
//     callback HTTPS (o portal recusa scheme próprio: "The OAuth redirect URL
//     must start with http:// or https://", 25/12/2026);
//   * garmin-auth action "exchange" — mantida por compatibilidade.
// Dependências injetadas para testes sem rede/banco.
import {
  exchangeCode, GarminAuthError, type GarminConfig, garminGet, type GarminTokenSet,
  GARMIN_USER_ID_URL, GARMIN_USER_PERMISSIONS_URL, parsePermissions,
} from './garmin.ts'

/// Retorno fixo ao app. Nunca vem da requisição (sem open redirect).
export const GARMIN_APP_RETURN = 'bldr://garmin/callback'

export type ConnectOutcome =
  | 'connected' // tokens salvos
  | 'denied' // usuário recusou ou Garmin devolveu erro
  | 'expired' // state inexistente, já usado (replay) ou vencido
  | 'conflict' // conta Garmin ligada a outro usuário BLDR
  | 'failed' // troca/salvamento falhou

export interface PendingState { user_id: string; code_verifier: string; expires_at: string }

export interface ConnectDeps {
  /// Apaga e devolve o state numa só operação: só uma chamada o obtém.
  consumeState(state: string): Promise<PendingState | null>
  exchange(code: string, verifier: string): Promise<GarminTokenSet>
  garminUserId(accessToken: string): Promise<string | null>
  permissions(accessToken: string): Promise<string[]>
  linkedToOther(garminUserId: string, userId: string): Promise<boolean>
  saveTokens(userId: string, set: GarminTokenSet, garminUserId: string | null,
    permissions: string[]): Promise<boolean>
}

/// state gerado por newState(): 32 bytes base64url = 43 chars.
export function isWellFormedState(s: unknown): s is string {
  return typeof s === 'string' && /^[A-Za-z0-9_-]{43}$/.test(s)
}

export async function completeConnection(deps: ConnectDeps, input: {
  state: string
  code?: string | null
  oauthError?: string | null
  /// Só no caminho com JWT (garmin-auth): o state precisa ser deste usuário.
  expectedUserId?: string
  now?: number
}): Promise<{ outcome: ConnectOutcome; userId?: string; permissions?: string[] }> {
  const pending = await deps.consumeState(input.state) // uso único, antes de tudo
  const now = input.now ?? Date.now()
  if (!pending || new Date(pending.expires_at).getTime() < now) return { outcome: 'expired' }
  if (input.expectedUserId && pending.user_id !== input.expectedUserId) return { outcome: 'expired' }
  if (input.oauthError || !input.code) return { outcome: 'denied' }

  try {
    const set = await deps.exchange(input.code, pending.code_verifier)
    const garminUserId = await deps.garminUserId(set.accessToken)
    let permissions: string[] = []
    try { permissions = await deps.permissions(set.accessToken) } catch (_) { /* opcional */ }
    if (garminUserId && await deps.linkedToOther(garminUserId, pending.user_id)) {
      return { outcome: 'conflict' }
    }
    const saved = await deps.saveTokens(pending.user_id, set, garminUserId, permissions)
    return saved
      ? { outcome: 'connected', userId: pending.user_id, permissions }
      : { outcome: 'failed' }
  } catch (e) {
    return { outcome: e instanceof GarminAuthError ? 'denied' : 'failed' }
  }
}

/// URL de retorno ao app: só o resultado e o state (já consumido, sem valor
/// de reuso). Nunca code, tokens ou mensagens da Garmin.
export function appReturnUrl(outcome: ConnectOutcome | 'invalid', state?: string): string {
  const url = new URL(GARMIN_APP_RETURN)
  url.searchParams.set('result', outcome)
  if (state && isWellFormedState(state)) url.searchParams.set('state', state)
  return url.toString()
}

// deno-lint-ignore no-explicit-any
export function supabaseConnectDeps(admin: any, cfg: GarminConfig): ConnectDeps {
  const tokens = () => admin.schema('bldr_club').from('garmin_tokens')
  return {
    async consumeState(state) {
      const { data } = await admin.schema('bldr_club').from('garmin_oauth_states')
        .delete().eq('state', state).select('user_id, code_verifier, expires_at')
      return Array.isArray(data) && data.length === 1 ? data[0] : null
    },
    exchange: (code, verifier) => exchangeCode(cfg, code, verifier),
    async garminUserId(at) {
      const body = await garminGet(GARMIN_USER_ID_URL, at)
      return typeof body?.userId === 'string' ? body.userId : null
    },
    permissions: async (at) => parsePermissions(await garminGet(GARMIN_USER_PERMISSIONS_URL, at)),
    async linkedToOther(garminUserId, userId) {
      const { data } = await tokens().select('user_id')
        .eq('garmin_user_id', garminUserId).neq('user_id', userId).maybeSingle()
      return data != null
    },
    async saveTokens(userId, set, garminUserId, permissions) {
      const { error } = await tokens().upsert({
        user_id: userId,
        access_token: set.accessToken,
        refresh_token: set.refreshToken,
        expires_at: set.expiresAt,
        refresh_expires_at: set.refreshExpiresAt,
        garmin_user_id: garminUserId,
        scopes: set.scopes,
        permissions,
        status: 'connected',
        updated_at: new Date().toISOString(),
      }, { onConflict: 'user_id' })
      return !error
    },
  }
}
