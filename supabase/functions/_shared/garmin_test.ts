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

Deno.test('legado deleteRegistration (delete-user-account): 404/401 contam como removido; 500 não', async () => {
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

// ---- garmin_connect (callback HTTPS) ----
import {
  appReturnUrl, completeConnection, type ConnectDeps, isWellFormedState,
} from './garmin_connect.ts'

const goodState = 'A'.repeat(43)
function fakeDeps(over: Partial<ConnectDeps> = {}, store = new Map<string, { user_id: string; code_verifier: string; expires_at: string }>()) {
  const saved: string[] = []
  const deps: ConnectDeps = {
    consumeState: async (s) => { const v = store.get(s) ?? null; store.delete(s); return v },
    exchange: async () => ({ accessToken: 'at', refreshToken: 'rt', expiresAt: null, refreshExpiresAt: null, scopes: [] }),
    garminUserId: async () => 'g1',
    permissions: async () => ['ACTIVITY_EXPORT'],
    linkedToOther: async () => false,
    saveTokens: async (u) => { saved.push(u); return true },
    ...over,
  }
  return { deps, store, saved }
}
const future = () => new Date(Date.now() + 60_000).toISOString()

Deno.test('callback: conecta e consome o state (replay → expired)', async () => {
  const { deps, store, saved } = fakeDeps()
  store.set(goodState, { user_id: 'u1', code_verifier: 'v', expires_at: future() })
  assertEquals((await completeConnection(deps, { state: goodState, code: 'c' })).outcome, 'connected')
  assertEquals(saved, ['u1'])
  assertEquals((await completeConnection(deps, { state: goodState, code: 'c' })).outcome, 'expired')
})

Deno.test('callback: state vencido, desconhecido ou de outro usuário', async () => {
  const { deps, store } = fakeDeps()
  store.set(goodState, { user_id: 'u1', code_verifier: 'v', expires_at: new Date(Date.now() - 1).toISOString() })
  assertEquals((await completeConnection(deps, { state: goodState, code: 'c' })).outcome, 'expired')
  assertEquals((await completeConnection(deps, { state: 'B'.repeat(43), code: 'c' })).outcome, 'expired')
  store.set(goodState, { user_id: 'u1', code_verifier: 'v', expires_at: future() })
  assertEquals((await completeConnection(deps, { state: goodState, code: 'c', expectedUserId: 'u2' })).outcome, 'expired')
})

Deno.test('callback: recusa do usuário consome o state sem trocar código', async () => {
  let exchanged = false
  const { deps, store } = fakeDeps({ exchange: async () => { exchanged = true; throw new Error() } })
  store.set(goodState, { user_id: 'u1', code_verifier: 'v', expires_at: future() })
  assertEquals((await completeConnection(deps, { state: goodState, oauthError: 'access_denied' })).outcome, 'denied')
  assert(!exchanged && !store.has(goodState))
})

Deno.test('callback: Garmin recusa troca → denied; conta de outro → conflict; falha ao salvar → failed', async () => {
  const mk = (over: Partial<ConnectDeps>) => {
    const f = fakeDeps(over); f.store.set(goodState, { user_id: 'u1', code_verifier: 'v', expires_at: future() }); return f.deps
  }
  assertEquals((await completeConnection(mk({ exchange: async () => { throw new GarminAuthError('x') } }), { state: goodState, code: 'c' })).outcome, 'denied')
  assertEquals((await completeConnection(mk({ linkedToOther: async () => true }), { state: goodState, code: 'c' })).outcome, 'conflict')
  assertEquals((await completeConnection(mk({ saveTokens: async () => false }), { state: goodState, code: 'c' })).outcome, 'failed')
})

Deno.test('callback: retorno fixo ao app, sem code/token, state só se bem formado', () => {
  const u = new URL(appReturnUrl('connected', goodState))
  assertEquals(`${u.protocol}//${u.host}${u.pathname}`, 'bldr://garmin/callback')
  assertEquals([...u.searchParams.keys()].sort(), ['result', 'state'])
  assertEquals(new URL(appReturnUrl('invalid', 'https://evil.example')).searchParams.get('state'), null)
  assert(!isWellFormedState('x') && !isWellFormedState(null) && isWellFormedState(goodState))
})

// Rev 2.5: estresse e passos com significado Garmin; sem dado → ausente.
Deno.test('dailies: estresse e passos; -1 (dados insuficientes) fica ausente', async () => {
  const { normalizeHealthSummary, minimizedPayload } = await import('./garmin_push.ts')
  const base = { startTimeInSeconds: 1, durationInSeconds: 86400, calendarDate: '2026-12-20' }
  const ok = normalizeHealthSummary('dailies', { ...base, averageStressLevel: 31.4, maxStressLevel: 88, steps: 9120 })!
  if (ok.metrics.averageStressLevel !== 31 || ok.metrics.maxStressLevel !== 88 || ok.metrics.steps !== 9120) throw new Error('mapeamento')
  const none = normalizeHealthSummary('dailies', { ...base, averageStressLevel: -1, maxStressLevel: -2 })!
  if ('averageStressLevel' in none.metrics || 'maxStressLevel' in none.metrics || 'steps' in none.metrics) throw new Error('ausente virou valor')
  const min = minimizedPayload('dailies', { ...base, averageStressLevel: 30, bodyBatteryChargedValue: 40, spo2: 97 })!
  if (min.averageStressLevel !== 30 || 'spo2' in min || 'bodyBatteryChargedValue' in min) throw new Error('minimização')
})
