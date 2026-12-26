// Revogação do Sign in with Apple na exclusão de conta (BL-19).
//
// Estratégia sem guardar tokens da Apple: a exclusão já exige reautenticar
// com a Apple; esse login devolve um authorization_code novo (uso único,
// 5 min). O servidor troca o código por tokens em /auth/token e revoga o
// refresh_token em /auth/revoke. Funciona também para contas antigas, que
// nunca tiveram refresh token guardado pelo BLDR.
//
// Doc: developer.apple.com — "Generate and validate tokens" e "Revoke
// tokens". client_secret = JWT ES256 (iss=Team ID, sub=Client ID,
// aud=https://appleid.apple.com, kid=Key ID), assinado com a chave .p8 que
// fica SÓ no secret APPLE_SIWA_PRIVATE_KEY. Nada de token ou código em log.

export const APPLE_AUDIENCE = 'https://appleid.apple.com'
export const APPLE_TOKEN_URL = 'https://appleid.apple.com/auth/token'
export const APPLE_REVOKE_URL = 'https://appleid.apple.com/auth/revoke'

export interface AppleSiwaConfig {
  teamId: string
  keyId: string
  clientId: string
  privateKeyPem: string
}

type Env = { get(key: string): string | undefined }

/** Lê os secrets; qualquer um ausente → null (endpoint responde 503). */
export function readAppleConfig(env: Env): AppleSiwaConfig | null {
  const teamId = env.get('APPLE_SIWA_TEAM_ID')?.trim()
  const keyId = env.get('APPLE_SIWA_KEY_ID')?.trim()
  const clientId = env.get('APPLE_SIWA_CLIENT_ID')?.trim()
  const privateKeyPem = env.get('APPLE_SIWA_PRIVATE_KEY')?.trim()
  if (!teamId || !keyId || !clientId || !privateKeyPem) return null
  return { teamId, keyId, clientId, privateKeyPem: privateKeyPem.replace(/\\n/g, '\n') }
}

const b64url = (bytes: Uint8Array) =>
  btoa(String.fromCharCode(...bytes)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
const b64urlJson = (v: unknown) => b64url(new TextEncoder().encode(JSON.stringify(v)))

function pemToPkcs8(pem: string): Uint8Array<ArrayBuffer> {
  const body = pem.replace(/-----BEGIN [^-]+-----/, '').replace(/-----END [^-]+-----/, '').replace(/\s+/g, '')
  return Uint8Array.from(atob(body), (c) => c.charCodeAt(0))
}

/** client_secret ES256 (assinatura IEEE P1363 r||s, como o JWS exige). */
export async function buildClientSecret(cfg: AppleSiwaConfig, nowSeconds: number): Promise<string> {
  const header = { alg: 'ES256', kid: cfg.keyId, typ: 'JWT' }
  const payload = { iss: cfg.teamId, iat: nowSeconds, exp: nowSeconds + 300, aud: APPLE_AUDIENCE, sub: cfg.clientId }
  const input = `${b64urlJson(header)}.${b64urlJson(payload)}`
  const key = await crypto.subtle.importKey(
    'pkcs8', pemToPkcs8(cfg.privateKeyPem), { name: 'ECDSA', namedCurve: 'P-256' }, false, ['sign'],
  )
  const sig = await crypto.subtle.sign({ name: 'ECDSA', hash: 'SHA-256' }, key, new TextEncoder().encode(input))
  return `${input}.${b64url(new Uint8Array(sig))}`
}

export type RevokeOutcome = 'revoked' | 'invalid_code' | 'apple_error'

/** Código da Apple: string não vazia, sem espaços, tamanho razoável. */
export function isPlausibleCode(code: unknown): code is string {
  return typeof code === 'string' && /^[A-Za-z0-9._-]{10,512}$/.test(code)
}

/**
 * Troca o authorization_code e revoga o refresh_token (ou o access_token,
 * se a Apple não devolver refresh). Nunca lança: devolve o resultado.
 */
export async function revokeWithAuthorizationCode(
  cfg: AppleSiwaConfig,
  code: string,
  fetchFn: typeof fetch = fetch,
  nowSeconds = Math.floor(Date.now() / 1000),
): Promise<RevokeOutcome> {
  try {
    const clientSecret = await buildClientSecret(cfg, nowSeconds)
    const tokenRes = await fetchFn(APPLE_TOKEN_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        client_id: cfg.clientId, client_secret: clientSecret, code, grant_type: 'authorization_code',
      }),
    })
    if (!tokenRes.ok) return tokenRes.status === 400 ? 'invalid_code' : 'apple_error'
    const tokens = await tokenRes.json() as { refresh_token?: string; access_token?: string }
    const token = tokens.refresh_token ?? tokens.access_token
    if (!token) return 'apple_error'
    const revokeRes = await fetchFn(APPLE_REVOKE_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        client_id: cfg.clientId, client_secret: clientSecret, token,
        token_type_hint: tokens.refresh_token ? 'refresh_token' : 'access_token',
      }),
    })
    return revokeRes.ok ? 'revoked' : 'apple_error'
  } catch (_) {
    return 'apple_error'
  }
}

/** O usuário tem identidade Apple vinculada (não confia no cliente). */
export function hasAppleIdentity(user: {
  app_metadata?: { provider?: string; providers?: string[] }
  identities?: { provider?: string }[] | null
}): boolean {
  if (user.identities?.some((i) => i.provider === 'apple')) return true
  const m = user.app_metadata ?? {}
  return m.provider === 'apple' || (m.providers ?? []).includes('apple')
}
