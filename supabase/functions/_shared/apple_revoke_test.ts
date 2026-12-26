import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import {
  APPLE_REVOKE_URL, APPLE_TOKEN_URL, buildClientSecret, hasAppleIdentity, isPlausibleCode,
  readAppleConfig, revokeWithAuthorizationCode, type AppleSiwaConfig,
} from './apple_revoke.ts'

const env = (m: Record<string, string>) => ({ get: (k: string) => m[k] })

async function testKey(): Promise<{ cfg: AppleSiwaConfig; pub: CryptoKey }> {
  const pair = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, ['sign', 'verify'])
  const pkcs8 = new Uint8Array(await crypto.subtle.exportKey('pkcs8', pair.privateKey))
  const pem = `-----BEGIN PRIVATE KEY-----\n${btoa(String.fromCharCode(...pkcs8))}\n-----END PRIVATE KEY-----`
  return { cfg: { teamId: 'TEAM123456', keyId: 'KEY1234567', clientId: 'com.example.app', privateKeyPem: pem }, pub: pair.publicKey }
}

const dec = (s: string) => JSON.parse(atob(s.replace(/-/g, '+').replace(/_/g, '/')))

Deno.test('config: qualquer secret ausente → null; \\n do secret vira quebra', () => {
  assertEquals(readAppleConfig(env({ APPLE_SIWA_TEAM_ID: 'a' })), null)
  const c = readAppleConfig(env({
    APPLE_SIWA_TEAM_ID: 't', APPLE_SIWA_KEY_ID: 'k', APPLE_SIWA_CLIENT_ID: 'c', APPLE_SIWA_PRIVATE_KEY: 'a\\nb',
  }))
  assertEquals(c?.privateKeyPem, 'a\nb')
})

Deno.test('client_secret: ES256 válido com claims da Apple', async () => {
  const { cfg, pub } = await testKey()
  const jwt = await buildClientSecret(cfg, 1000)
  const [h, p, s] = jwt.split('.')
  assertEquals(dec(h), { alg: 'ES256', kid: 'KEY1234567', typ: 'JWT' })
  assertEquals(dec(p), { iss: 'TEAM123456', iat: 1000, exp: 1300, aud: 'https://appleid.apple.com', sub: 'com.example.app' })
  const sig: Uint8Array<ArrayBuffer> = Uint8Array.from(atob(s.replace(/-/g, '+').replace(/_/g, '/')), (c) => c.charCodeAt(0))
  assertEquals(sig.length, 64)
  assert(await crypto.subtle.verify({ name: 'ECDSA', hash: 'SHA-256' }, pub, sig, new TextEncoder().encode(`${h}.${p}`)))
})

Deno.test('troca o código e revoga o refresh_token', async () => {
  const { cfg } = await testKey()
  const calls: { url: string; body: URLSearchParams }[] = []
  const fake = (async (url: string, init: RequestInit) => {
    calls.push({ url, body: init.body as URLSearchParams })
    if (url === APPLE_TOKEN_URL) return new Response(JSON.stringify({ refresh_token: 'r1', access_token: 'a1' }))
    return new Response('', { status: 200 })
  }) as unknown as typeof fetch
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', fake, 1000), 'revoked')
  assertEquals(calls.map((c) => c.url), [APPLE_TOKEN_URL, APPLE_REVOKE_URL])
  assertEquals(calls[0].body.get('grant_type'), 'authorization_code')
  assertEquals(calls[0].body.get('code'), 'code-abcdefghij')
  assertEquals(calls[1].body.get('token'), 'r1')
  assertEquals(calls[1].body.get('token_type_hint'), 'refresh_token')
  assertEquals(calls[1].body.get('client_id'), 'com.example.app')
})

Deno.test('sem refresh_token revoga o access_token', async () => {
  const { cfg } = await testKey()
  let hint = ''
  const fake = (async (url: string, init: RequestInit) => {
    if (url === APPLE_TOKEN_URL) return new Response(JSON.stringify({ access_token: 'a1' }))
    hint = (init.body as URLSearchParams).get('token_type_hint') ?? ''
    return new Response('', { status: 200 })
  }) as unknown as typeof fetch
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', fake), 'revoked')
  assertEquals(hint, 'access_token')
})

Deno.test('código inválido/expirado e falhas da Apple não lançam', async () => {
  const { cfg } = await testKey()
  const status = (n: number) => (async () => new Response('{}', { status: n })) as unknown as typeof fetch
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', status(400)), 'invalid_code')
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', status(500)), 'apple_error')
  const boom = (async () => { throw new Error('rede') }) as unknown as typeof fetch
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', boom), 'apple_error')
  const badKey = { ...cfg, privateKeyPem: 'lixo' }
  assertEquals(await revokeWithAuthorizationCode(badKey, 'code-abcdefghij', status(200)), 'apple_error')
})

Deno.test('identidade Apple vem do servidor; formato do código', () => {
  assert(hasAppleIdentity({ identities: [{ provider: 'email' }, { provider: 'apple' }] }))
  assert(hasAppleIdentity({ app_metadata: { providers: ['email', 'apple'] } }))
  assert(!hasAppleIdentity({ app_metadata: { provider: 'email' }, identities: [] }))
  assert(isPlausibleCode('c1a2b3.0.abcd.EFGH-ijkl_mn'))
  assert(!isPlausibleCode('curto'))
  assert(!isPlausibleCode('tem espaço no meio'))
  assert(!isPlausibleCode(42))
})
