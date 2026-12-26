// Revogação do Sign in with Apple na exclusão de conta (BL-19).
//
// Estratégia sem guardar tokens da Apple: a exclusão já exige reautenticar
// com a Apple; esse login devolve um authorization_code novo (uso único,
// 5 min). O servidor troca o código por tokens em /auth/token e revoga o
// refresh_token em /auth/revoke. Funciona também para contas antigas, que
// nunca tiveram refresh token guardado pelo BLDR.
//
// Doc: developer.apple.com — "Generate and validate tokens" e "Revoke
// tokens". Antes de revogar, valida o id_token (JWKS da Apple, iss, aud,
// exp) e exige que o `sub` seja o Apple ID vinculado à conta. client_secret = JWT ES256 (iss=Team ID, sub=Client ID,
// aud=https://appleid.apple.com, kid=Key ID), assinado com a chave .p8 que
// fica SÓ no secret APPLE_SIWA_PRIVATE_KEY. Nada de token ou código em log.

export const APPLE_AUDIENCE = 'https://appleid.apple.com'
export const APPLE_TOKEN_URL = 'https://appleid.apple.com/auth/token'
export const APPLE_REVOKE_URL = 'https://appleid.apple.com/auth/revoke'
export const APPLE_KEYS_URL = 'https://appleid.apple.com/auth/keys'
export const APPLE_ISSUER = 'https://appleid.apple.com'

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

export type RevokeOutcome =
  | 'revoked'
  | 'invalid_code'
  | 'apple_error'
  // id_token ausente, assinatura/iss/aud/exp inválidos: não revoga.
  | 'identity_unverified'
  // Apple ID do código ≠ Apple ID vinculado à conta: não revoga (BL-35).
  | 'identity_mismatch'

/** Código da Apple: string não vazia, sem espaços, tamanho razoável. */
export function isPlausibleCode(code: unknown): code is string {
  return typeof code === 'string' && /^[A-Za-z0-9._-]{10,512}$/.test(code)
}

const b64urlDecode = (s: string): Uint8Array<ArrayBuffer> => {
  const norm = s.replace(/-/g, '+').replace(/_/g, '/')
  const pad = norm.length % 4 === 0 ? '' : '='.repeat(4 - (norm.length % 4))
  return Uint8Array.from(atob(norm + pad), (c) => c.charCodeAt(0))
}
const b64urlDecodeJson = (s: string) => JSON.parse(new TextDecoder().decode(b64urlDecode(s)))

/**
 * Valida o id_token devolvido por /auth/token ("Verifying a user" da Apple):
 * assinatura RS256 com a chave pública da Apple (JWKS por `kid`),
 * iss = https://appleid.apple.com, aud = Client ID, exp no futuro.
 * Devolve o `sub` (Apple user ID estável) ou null.
 */
export async function verifyAppleIdToken(
  idToken: unknown,
  clientId: string,
  fetchFn: typeof fetch,
  nowSeconds: number,
): Promise<string | null> {
  try {
    if (typeof idToken !== 'string') return null
    const parts = idToken.split('.')
    if (parts.length !== 3) return null
    const header = b64urlDecodeJson(parts[0]) as { alg?: string; kid?: string }
    const claims = b64urlDecodeJson(parts[1]) as {
      iss?: string; aud?: string | string[]; exp?: number; sub?: string
    }
    if (header.alg !== 'RS256' || !header.kid) return null
    const keysRes = await fetchFn(APPLE_KEYS_URL)
    if (!keysRes.ok) return null
    const { keys } = await keysRes.json() as { keys?: (JsonWebKey & { kid?: string })[] }
    const jwk = keys?.find((k) => k.kid === header.kid)
    if (!jwk) return null
    const key = await crypto.subtle.importKey(
      'jwk', { kty: jwk.kty, n: jwk.n, e: jwk.e, alg: 'RS256', ext: true },
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['verify'],
    )
    const ok = await crypto.subtle.verify(
      'RSASSA-PKCS1-v1_5', key, b64urlDecode(parts[2]),
      new TextEncoder().encode(`${parts[0]}.${parts[1]}`),
    )
    if (!ok) return null
    const audOk = Array.isArray(claims.aud) ? claims.aud.includes(clientId) : claims.aud === clientId
    if (claims.iss !== APPLE_ISSUER || !audOk) return null
    if (typeof claims.exp !== 'number' || claims.exp <= nowSeconds) return null
    return typeof claims.sub === 'string' && claims.sub.length > 0 ? claims.sub : null
  } catch (_) {
    return null
  }
}

/**
 * Troca o authorization_code, confirma que o Apple ID do código é o
 * vinculado à conta ([expectedSubjects], do servidor) e só então revoga o
 * refresh_token (ou o access_token). Nunca lança: devolve o resultado.
 * O código é de uso único na Apple (5 min) — replay devolve invalid_code.
 */
export async function revokeWithAuthorizationCode(
  cfg: AppleSiwaConfig,
  code: string,
  expectedSubjects: readonly string[],
  fetchFn: typeof fetch = fetch,
  nowSeconds = Math.floor(Date.now() / 1000),
): Promise<RevokeOutcome> {
  try {
    if (expectedSubjects.length === 0) return 'identity_mismatch'
    const clientSecret = await buildClientSecret(cfg, nowSeconds)
    const tokenRes = await fetchFn(APPLE_TOKEN_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        client_id: cfg.clientId, client_secret: clientSecret, code, grant_type: 'authorization_code',
      }),
    })
    if (!tokenRes.ok) return tokenRes.status === 400 ? 'invalid_code' : 'apple_error'
    const tokens = await tokenRes.json() as {
      refresh_token?: string; access_token?: string; id_token?: string
    }
    const sub = await verifyAppleIdToken(tokens.id_token, cfg.clientId, fetchFn, nowSeconds)
    if (!sub) return 'identity_unverified'
    if (!expectedSubjects.includes(sub)) return 'identity_mismatch'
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

type IdentityLike = {
  provider?: string
  id?: string
  provider_id?: string
  identity_data?: { sub?: string } | null
}

/**
 * Apple user IDs (`sub`) vinculados à conta, lidos SÓ das identidades do
 * Supabase (servidor). Vazio → a conta não tem Apple ID verificável.
 */
export function appleSubjects(user: { identities?: IdentityLike[] | null }): string[] {
  const subs = new Set<string>()
  for (const i of user.identities ?? []) {
    if (i.provider !== 'apple') continue
    for (const v of [i.identity_data?.sub, i.provider_id, i.id]) {
      if (typeof v === 'string' && v.length > 0) subs.add(v)
    }
  }
  return [...subs]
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
