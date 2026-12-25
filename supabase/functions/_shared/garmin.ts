// Garmin Connect Developer Program — OAuth2 PKCE e chamadas da Wellness API.
// Fonte: "OAuth2.0 PKCE Specification" (developerportal.garmin.com,
// OAuth2PKCE_1.pdf), consultada em 25/12/2026. Nada além do que o documento
// confirma é presumido aqui; formatos de PUSH ficam em garmin-activities.

export const GARMIN_AUTHORIZE_URL = 'https://connect.garmin.com/oauth2Confirm'
export const GARMIN_TOKEN_URL = 'https://diauth.garmin.com/di-oauth2-service/oauth/token'
export const GARMIN_API = 'https://apis.garmin.com/wellness-api/rest'
/// O documento recomenda renovar 600 s antes do vencimento.
export const REFRESH_MARGIN_SECONDS = 600

export class GarminConfigError extends Error {}
export class GarminAuthError extends Error {}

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

async function tokenRequest(params: Record<string, string>, fetchFn = fetch) {
  const res = await fetchFn(GARMIN_TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams(params),
  })
  if (!res.ok) {
    // Nunca registrar o corpo (pode ecoar parâmetros).
    throw new GarminAuthError(`Garmin token HTTP ${res.status}`)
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

export async function garminGet(path: string, accessToken: string, fetchFn = fetch) {
  const res = await fetchFn(`${GARMIN_API}${path}`, {
    headers: { Authorization: `Bearer ${accessToken}` },
  })
  if (res.status === 401) throw new GarminAuthError('Garmin 401')
  if (!res.ok) throw new Error(`Garmin GET ${path} HTTP ${res.status}`)
  return await res.json()
}

/// Exigido pela Garmin quando o app oferece "Desconectar" / "Excluir conta".
export async function deleteRegistration(accessToken: string, fetchFn = fetch) {
  const res = await fetchFn(`${GARMIN_API}/user/registration`, {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${accessToken}` },
  })
  // 401/404: registro já removido do lado Garmin — seguir com a limpeza local.
  return res.ok || res.status === 401 || res.status === 404
}

// deno-lint-ignore no-explicit-any
export function parsePermissions(body: any): string[] {
  const list = Array.isArray(body) ? body : Array.isArray(body?.permissions) ? body.permissions : []
  return list.filter((p: unknown): p is string => typeof p === 'string')
}
