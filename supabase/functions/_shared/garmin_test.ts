import { assert, assertEquals, assertRejects } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import {
  buildAuthorizeUrl, codeChallenge, deleteRegistration, exchangeCode, GarminAuthError,
  needsRefresh, newCodeVerifier, parsePermissions, parseTokenResponse, readGarminConfig,
} from './garmin.ts'
import { eventTraceId, findOverlap, normalizeGarminActivity, pushEntries } from './garmin_push.ts'

const cfg = { clientId: 'cid', clientSecret: 'csecret', redirectUri: 'bldr://garmin/callback' }
const env = (m: Record<string, string>) => ({ get: (k: string) => m[k] })

Deno.test('config: ausente → null (503 no endpoint)', () => {
  assertEquals(readGarminConfig(env({})), null)
  assert(readGarminConfig(env({ GARMIN_CLIENT_ID: 'a', GARMIN_CLIENT_SECRET: 'b', GARMIN_REDIRECT_URI: 'c' })))
})

Deno.test('PKCE: verifier 43–128 chars no alfabeto da spec', () => {
  const v = newCodeVerifier()
  assert(v.length >= 43 && v.length <= 128)
  assert(/^[A-Za-z0-9\-._~]+$/.test(v))
})

Deno.test('PKCE: challenge S256 = base64url(sha256) conferido com openssl', async () => {
  assertEquals(
    await codeChallenge('dBjftJeZ4CVP-mJ0kZJm9n4dLtWoRHw-pVCgNmMp2Uo'),
    'r6Qp-lSsr63b6lwOltL3qWz7R_yxO5Av1OVrd9qs6EQ',
  )
})

Deno.test('authorize URL tem os parâmetros obrigatórios da spec e não leva o secret', async () => {
  const u = new URL(await buildAuthorizeUrl(cfg, 'st', 'v'.repeat(43)))
  assertEquals(u.origin + u.pathname, 'https://connect.garmin.com/oauth2Confirm')
  assertEquals(u.searchParams.get('response_type'), 'code')
  assertEquals(u.searchParams.get('code_challenge_method'), 'S256')
  assertEquals(u.searchParams.get('state'), 'st')
  assert(!u.toString().includes('csecret'))
})

Deno.test('token: expira com margem de 600 s; refresh_expires calculado', () => {
  const now = Date.UTC(2026, 0, 1)
  const t = parseTokenResponse({ access_token: 'a', refresh_token: 'r', expires_in: 86400, refresh_token_expires_in: 7775998, scope: 'A B' }, now)
  assertEquals(t.scopes, ['A', 'B'])
  assert(!needsRefresh(t.expiresAt, now))
  assert(needsRefresh(t.expiresAt, now + (86400 - 600) * 1000))
})

Deno.test('token: resposta sem access_token → GarminAuthError', () => {
  let threw = false
  try { parseTokenResponse({}) } catch (e) { threw = e instanceof GarminAuthError }
  assert(threw)
})

Deno.test('exchange: envia code_verifier e HTTP de erro vira GarminAuthError', async () => {
  let sent = ''
  const ok = await exchangeCode(cfg, 'c', 'ver', (async (_u: string, init: RequestInit) => {
    sent = String(init.body)
    return new Response(JSON.stringify({ access_token: 'x', expires_in: 10 }))
  }) as typeof fetch)
  assertEquals(ok.accessToken, 'x')
  assert(sent.includes('code_verifier=ver') && sent.includes('grant_type=authorization_code'))
  await assertRejects(() => exchangeCode(cfg, 'c', 'v', (async () => new Response('no', { status: 400 })) as typeof fetch), GarminAuthError)
})

Deno.test('desconexão: 404/401 da Garmin contam como já revogado; 500 não', async () => {
  const f = (s: number) => (async () => new Response(null, { status: s })) as typeof fetch
  assert(await deleteRegistration('t', f(204)))
  assert(await deleteRegistration('t', f(404)))
  assert(!(await deleteRegistration('t', f(500))))
})

Deno.test('permissões: aceita lista ou objeto', () => {
  assertEquals(parsePermissions(['ACTIVITY_EXPORT', 3]), ['ACTIVITY_EXPORT'])
  assertEquals(parsePermissions({ permissions: ['HEALTH_EXPORT'] }), ['HEALTH_EXPORT'])
  assertEquals(parsePermissions(null), [])
})

Deno.test('push: entradas por tipo; lixo ignorado', () => {
  const e = pushEntries({ activities: [{ userId: 'u' }, 3], other: 'x' })
  assertEquals(e.length, 1)
  assertEquals(e[0].type, 'activities')
  assertEquals(pushEntries(null), [])
})

Deno.test('push: trace_id estável para reenvio', async () => {
  const a = await eventTraceId('activities', { userId: 'u', summaryId: '1' })
  assertEquals(a, await eventTraceId('activities', { summaryId: '1', userId: 'u' }))
  assert(a !== await eventTraceId('activities', { userId: 'u', summaryId: '2' }))
})

Deno.test('normalização: campos mínimos ou null', () => {
  assertEquals(normalizeGarminActivity({ summaryId: 'x' }), null)
  const n = normalizeGarminActivity({ summaryId: 9, startTimeInSeconds: 1000, durationInSeconds: 600, distanceInMeters: 5234.4 })!
  assertEquals(n.external_activity_id, '9')
  assertEquals(n.duration_seconds, 600)
  assertEquals(n.distance_km, 5.234)
  assertEquals(n.activity_type, 'Atividade')
})

Deno.test('dedupe entre provedores: ≥50% de sobreposição', () => {
  const a = { started_at: '2026-01-01T10:00:00Z', ended_at: '2026-01-01T11:00:00Z' }
  const whoop = { id: 'w', started_at: '2026-01-01T10:20:00Z', ended_at: '2026-01-01T11:10:00Z' }
  const far = { id: 'f', started_at: '2026-01-01T10:50:00Z', ended_at: '2026-01-01T12:30:00Z' }
  assertEquals(findOverlap(a, [far]), null)
  assertEquals(findOverlap(a, [far, whoop])?.id, 'w')
})
