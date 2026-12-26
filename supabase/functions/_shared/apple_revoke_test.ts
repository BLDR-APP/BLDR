import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import {
  APPLE_KEYS_URL, APPLE_REVOKE_URL, APPLE_TOKEN_URL, appleSubjects, buildClientSecret, hasAppleIdentity,
  isPlausibleCode, readAppleConfig, revokeWithAuthorizationCode, verifyAppleIdToken, type AppleSiwaConfig,
} from './apple_revoke.ts'

const env = (m: Record<string, string>) => ({ get: (k: string) => m[k] })

async function testKey(): Promise<{ cfg: AppleSiwaConfig; pub: CryptoKey }> {
  const pair = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, ['sign', 'verify'])
  const pkcs8 = new Uint8Array(await crypto.subtle.exportKey('pkcs8', pair.privateKey))
  const pem = `-----BEGIN PRIVATE KEY-----\n${btoa(String.fromCharCode(...pkcs8))}\n-----END PRIVATE KEY-----`
  return { cfg: { teamId: 'TEAM123456', keyId: 'KEY1234567', clientId: 'com.example.app', privateKeyPem: pem }, pub: pair.publicKey }
}

// "Apple" de teste: par RSA, JWKS e id_token RS256 assinados localmente.
const enc = (b: Uint8Array) => btoa(String.fromCharCode(...b)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
const encJson = (v: unknown) => enc(new TextEncoder().encode(JSON.stringify(v)))

async function fakeApple() {
  const pair = await crypto.subtle.generateKey(
    { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
    true, ['sign', 'verify'],
  )
  const jwk = await crypto.subtle.exportKey('jwk', pair.publicKey)
  const jwks = { keys: [{ ...jwk, kid: 'AK1', use: 'sig', alg: 'RS256' }] }
  const idToken = async (claims: Record<string, unknown>, kid = 'AK1') => {
    const input = `${encJson({ alg: 'RS256', kid })}.${encJson(claims)}`
    const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', pair.privateKey, new TextEncoder().encode(input))
    return `${input}.${enc(new Uint8Array(sig))}`
  }
  return { jwks, idToken }
}

const NOW = 1000
const okClaims = (sub = 'apple.sub.001') => ({
  iss: 'https://appleid.apple.com', aud: 'com.example.app', exp: NOW + 600, iat: NOW, sub,
})

/** fetch fake: /auth/token devolve [tokens]; /auth/keys o JWKS; revoke 200. */
function appleFetch(tokens: Record<string, unknown>, jwks: unknown, calls: { url: string; body?: URLSearchParams }[] = []) {
  return (async (url: string, init?: RequestInit) => {
    calls.push({ url, body: init?.body as URLSearchParams })
    if (url === APPLE_TOKEN_URL) return new Response(JSON.stringify(tokens))
    if (url === APPLE_KEYS_URL) return new Response(JSON.stringify(jwks))
    return new Response('', { status: 200 })
  }) as unknown as typeof fetch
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

Deno.test('troca o código, valida o id_token e revoga o refresh_token', async () => {
  const { cfg } = await testKey()
  const apple = await fakeApple()
  const calls: { url: string; body?: URLSearchParams }[] = []
  const fake = appleFetch({ refresh_token: 'r1', access_token: 'a1', id_token: await apple.idToken(okClaims()) }, apple.jwks, calls)
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', ['apple.sub.001'], fake, NOW), 'revoked')
  assertEquals(calls.map((c) => c.url), [APPLE_TOKEN_URL, APPLE_KEYS_URL, APPLE_REVOKE_URL])
  assertEquals(calls[0].body?.get('grant_type'), 'authorization_code')
  assertEquals(calls[0].body?.get('code'), 'code-abcdefghij')
  assertEquals(calls[2].body?.get('token'), 'r1')
  assertEquals(calls[2].body?.get('token_type_hint'), 'refresh_token')
  assertEquals(calls[2].body?.get('client_id'), 'com.example.app')
})

Deno.test('sem refresh_token revoga o access_token', async () => {
  const { cfg } = await testKey()
  const apple = await fakeApple()
  const calls: { url: string; body?: URLSearchParams }[] = []
  const fake = appleFetch({ access_token: 'a1', id_token: await apple.idToken(okClaims()) }, apple.jwks, calls)
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', ['apple.sub.001'], fake, NOW), 'revoked')
  assertEquals(calls[2].body?.get('token_type_hint'), 'access_token')
})

Deno.test('BL-35: Apple ID do código diferente do vinculado → NÃO revoga', async () => {
  const { cfg } = await testKey()
  const apple = await fakeApple()
  const calls: { url: string }[] = []
  const fake = appleFetch({ refresh_token: 'r1', id_token: await apple.idToken(okClaims('outro.apple.id')) }, apple.jwks, calls)
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', ['apple.sub.001'], fake, NOW), 'identity_mismatch')
  assert(!calls.some((c) => c.url === APPLE_REVOKE_URL))
  // Conta sem Apple ID verificável: nem troca o código.
  const none: { url: string }[] = []
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', [], appleFetch({}, apple.jwks, none), NOW), 'identity_mismatch')
  assertEquals(none.length, 0)
})

Deno.test('id_token inválido (assinatura, iss, aud, exp, kid, ausente) → NÃO revoga', async () => {
  const { cfg } = await testKey()
  const apple = await fakeApple()
  const other = await fakeApple()
  const cases: unknown[] = [
    undefined,
    'nao.e.jwt',
    await other.idToken(okClaims()), // assinado por outra chave
    await apple.idToken({ ...okClaims(), iss: 'https://evil.example' }),
    await apple.idToken({ ...okClaims(), aud: 'com.outro.app' }),
    await apple.idToken({ ...okClaims(), exp: NOW - 1 }),
    await apple.idToken(okClaims(), 'KID-DESCONHECIDO'),
  ]
  for (const id_token of cases) {
    const calls: { url: string }[] = []
    const fake = appleFetch({ refresh_token: 'r1', id_token }, apple.jwks, calls)
    assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', ['apple.sub.001'], fake, NOW), 'identity_unverified')
    assert(!calls.some((c) => c.url === APPLE_REVOKE_URL))
  }
  // aud em lista também é aceito quando contém o Client ID.
  assertEquals(
    await verifyAppleIdToken(await apple.idToken({ ...okClaims(), aud: ['x', 'com.example.app'] }), 'com.example.app', appleFetch({}, apple.jwks), NOW),
    'apple.sub.001',
  )
})

Deno.test('código inválido/expirado e falhas da Apple não lançam', async () => {
  const { cfg } = await testKey()
  const status = (n: number) => (async () => new Response('{}', { status: n })) as unknown as typeof fetch
  const subs = ['apple.sub.001']
  // Replay: a Apple recusa o código já usado com 400 → invalid_code.
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', subs, status(400)), 'invalid_code')
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', subs, status(500)), 'apple_error')
  const boom = (async () => { throw new Error('rede') }) as unknown as typeof fetch
  assertEquals(await revokeWithAuthorizationCode(cfg, 'code-abcdefghij', subs, boom), 'apple_error')
  const badKey = { ...cfg, privateKeyPem: 'lixo' }
  assertEquals(await revokeWithAuthorizationCode(badKey, 'code-abcdefghij', subs, status(200)), 'apple_error')
})

Deno.test('identidade Apple vem do servidor; formato do código', () => {
  assert(hasAppleIdentity({ identities: [{ provider: 'email' }, { provider: 'apple' }] }))
  assert(hasAppleIdentity({ app_metadata: { providers: ['email', 'apple'] } }))
  assert(!hasAppleIdentity({ app_metadata: { provider: 'email' }, identities: [] }))
  assert(isPlausibleCode('c1a2b3.0.abcd.EFGH-ijkl_mn'))
  assert(!isPlausibleCode('curto'))
  assert(!isPlausibleCode('tem espaço no meio'))
  assert(!isPlausibleCode(42))
  assertEquals(appleSubjects({ identities: [
    { provider: 'email', id: 'x' },
    { provider: 'apple', id: 'a1', provider_id: 'a1', identity_data: { sub: 'a1' } },
  ] }), ['a1'])
  assertEquals(appleSubjects({ identities: null }), [])
})
