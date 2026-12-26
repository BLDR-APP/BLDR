// Garmin Connect Developer Program — OAuth2 PKCE e chamadas da Wellness API.
// Fonte: "OAuth2.0 PKCE Specification" (developerportal.garmin.com,
// OAuth2PKCE 2.0.pdf, D01), relida em 26/12/2026. Nada além do que o
// documento confirma é presumido aqui; formatos de PUSH ficam em
// garmin_push.ts.

export const GARMIN_AUTHORIZE_URL = 'https://connect.garmin.com/oauth2Confirm'
export const GARMIN_TOKEN_URL = 'https://diauth.garmin.com/di-oauth2-service/oauth/token'
/// Endpoints de usuário (id, permissões, registro): D01 §4–§8 documentam
/// `partner-gateway/rest/user/…`. O caminho `wellness-api/rest/user/…` usado
/// até a Rev 2.1 não aparece na documentação atual (D06 rev. 1.2.1, "User
/// endpoints updated").
export const GARMIN_PARTNER_API = 'https://apis.garmin.com/partner-gateway/rest'
export const GARMIN_USER_ID_URL = `${GARMIN_PARTNER_API}/user/id`
export const GARMIN_USER_PERMISSIONS_URL = `${GARMIN_PARTNER_API}/user/permissions`
export const GARMIN_USER_REGISTRATION_URL = `${GARMIN_PARTNER_API}/user/registration`
/// O documento recomenda renovar 600 s antes do vencimento.
export const REFRESH_MARGIN_SECONDS = 600

export class GarminConfigError extends Error {}
/// Erro de autorização da Garmin. `status` = HTTP do endpoint (0 = sem
/// resposta). Nunca carrega corpo de resposta (pode ecoar parâmetros).
export class GarminAuthError extends Error {
  constructor(message: string, readonly status = 0) { super(message) }
}

/// Falha que vale repetir: rede, 429 ou 5xx.
export function isTransientStatus(status: number): boolean {
  return status === 0 || status === 429 || status >= 500
}

/// Resposta em que a Garmin certamente NÃO processou o pedido (429/503):
/// só nesse caso é seguro repetir uma renovação com o mesmo refresh token.
/// Rede/timeout/500 são ambíguos — a rotação pode ter acontecido.
export function isSafeToRetryRefresh(status: number): boolean {
  return status === 429 || status === 503
}

export interface GarminConfig {
  clientId: string
  clientSecret: string
  redirectUri: string
}

export function readGarminConfig(
  env: { get(name: string): string | undefined } = Deno.env,
): GarminConfig | null {
  const clientId = env.get('GARMIN_CLIENT_ID') ?? ''
  const clientSecret = env.get('GARMIN_CLIENT_SECRET') ?? ''
  const redirectUri = env.get('GARMIN_REDIRECT_URI') ?? ''
  if (!clientId || !clientSecret || !redirectUri) return null
  return { clientId, clientSecret, redirectUri }
}

function base64url(bytes: Uint8Array): string {
  let s = ''
  for (const b of bytes) s += String.fromCharCode(b)
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
}

/// code_verifier: 43–128 chars [A-Za-z0-9-._~] (spec). 64 bytes → 86 chars.
export function newCodeVerifier(): string {
  return base64url(crypto.getRandomValues(new Uint8Array(64)))
}

export function newState(): string {
  return base64url(crypto.getRandomValues(new Uint8Array(32)))
}

/// code_challenge = base64url(sha256(code_verifier)), método S256.
export async function codeChallenge(verifier: string): Promise<string> {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(verifier))
  return base64url(new Uint8Array(digest))
}

export async function buildAuthorizeUrl(
  cfg: GarminConfig, state: string, verifier: string,
): Promise<string> {
  const url = new URL(GARMIN_AUTHORIZE_URL)
  url.searchParams.set('response_type', 'code')
  url.searchParams.set('client_id', cfg.clientId)
  url.searchParams.set('code_challenge', await codeChallenge(verifier))
  url.searchParams.set('code_challenge_method', 'S256')
  url.searchParams.set('redirect_uri', cfg.redirectUri)
  url.searchParams.set('state', state)
  return url.toString()
}

export interface GarminTokenSet {
  accessToken: string
  refreshToken: string | null
  expiresAt: string | null
  refreshExpiresAt: string | null
  scopes: string[]
}

// deno-lint-ignore no-explicit-any
export function parseTokenResponse(body: any, now = Date.now()): GarminTokenSet {
  if (!body || typeof body.access_token !== 'string' || !body.access_token) {
    throw new GarminAuthError('Resposta de token sem access_token')
  }
  const at = (secs: unknown) =>
    typeof secs === 'number' && secs > 0 ? new Date(now + secs * 1000).toISOString() : null
  return {
    accessToken: body.access_token,
    refreshToken: typeof body.refresh_token === 'string' ? body.refresh_token : null,
    expiresAt: at(body.expires_in),
    refreshExpiresAt: at(body.refresh_token_expires_in),
    scopes: String(body.scope ?? '').split(/\s+/).filter(Boolean),
  }
}

export function needsRefresh(expiresAt: string | null, now = Date.now()): boolean {
  if (!expiresAt) return false
  return new Date(expiresAt).getTime() - REFRESH_MARGIN_SECONDS * 1000 <= now
}

/// Timeout da chamada ao token endpoint (ms).
export const TOKEN_TIMEOUT_MS = 10_000

async function tokenRequest(params: Record<string, string>, fetchFn = fetch) {
  let res: Response
  try {
    res = await fetchFn(GARMIN_TOKEN_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams(params),
      // Abaixo do lease de renovação (garmin_tokens.ts): a resposta nunca
      // chega depois que outro processo pode assumir.
      signal: AbortSignal.timeout(TOKEN_TIMEOUT_MS),
    })
  } catch (_) {
    throw new GarminAuthError('Garmin token sem resposta', 0)
  }
  if (!res.ok) {
    // Nunca registrar o corpo (pode ecoar parâmetros).
    throw new GarminAuthError(`Garmin token HTTP ${res.status}`, res.status)
  }
  return parseTokenResponse(await res.json())
}

export function exchangeCode(
  cfg: GarminConfig, code: string, verifier: string, fetchFn = fetch,
) {
  return tokenRequest({
    grant_type: 'authorization_code',
    client_id: cfg.clientId,
    client_secret: cfg.clientSecret,
    code,
    code_verifier: verifier,
    redirect_uri: cfg.redirectUri,
  }, fetchFn)
}

export function refreshTokens(cfg: GarminConfig, refreshToken: string, fetchFn = fetch) {
  return tokenRequest({
    grant_type: 'refresh_token',
    client_id: cfg.clientId,
    client_secret: cfg.clientSecret,
    refresh_token: refreshToken,
  }, fetchFn)
}

/// GET autenticado numa URL absoluta da Garmin (constantes acima).
export async function garminGet(url: string, accessToken: string, fetchFn = fetch) {
  const res = await fetchFn(url, {
    headers: { Authorization: `Bearer ${accessToken}` },
  })
  if (res.status === 401) throw new GarminAuthError('Garmin 401', 401)
  if (!res.ok) throw new Error(`Garmin GET HTTP ${res.status}`)
  return await res.json()
}

/// Resultado do DELETE user/registration (D01 §6). Só `revoked` é
/// confirmação de revogação. 401 NÃO prova revogação: o token pode só ter
/// vencido.
export type DeregistrationResult =
  | 'revoked' // 2xx
  | 'not_found' // 404: não há registro para este token
  | 'unauthorized' // 401/403: token recusado
  | 'transient' // rede, 429, 5xx: repetir depois
  | 'failed' // outra resposta

/// Exigido pela Garmin quando o app oferece "Desconectar" / "Excluir conta".
export async function deregisterUser(
  accessToken: string, fetchFn = fetch,
): Promise<DeregistrationResult> {
  let res: Response
  try {
    res = await fetchFn(GARMIN_USER_REGISTRATION_URL, {
      method: 'DELETE',
      headers: { Authorization: `Bearer ${accessToken}` },
    })
  } catch (_) {
    return 'transient'
  }
  if (res.ok) return 'revoked'
  if (res.status === 404) return 'not_found'
  if (res.status === 401 || res.status === 403) return 'unauthorized'
  if (isTransientStatus(res.status)) return 'transient'
  return 'failed'
}

// deno-lint-ignore no-explicit-any
export function parsePermissions(body: any): string[] {
  const list = Array.isArray(body) ? body : Array.isArray(body?.permissions) ? body.permissions : []
  return list.filter((p: unknown): p is string => typeof p === 'string')
}

/// LEGADO — só para `delete-user-account`, que não pode ser alterado sem
/// autorização (Garmin Rev 2.1, R1.4). Mantém o contrato booleano anterior
/// (401/404 contados como já removido). Fluxos novos usam `deregisterUser` +
/// `disconnectGarmin` (garmin_tokens.ts). Proposta de troca em
/// docs/integrations/GARMIN_REMEDIATION_LOG.md §R1.4.
/// @deprecated
export async function deleteRegistration(accessToken: string, fetchFn = fetch) {
  const r = await deregisterUser(accessToken, fetchFn)
  return r === 'revoked' || r === 'not_found' || r === 'unauthorized'
}
