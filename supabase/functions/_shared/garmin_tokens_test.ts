// Garmin Rev 2.1 — R1: refresh, rotação, concorrência e desconexão.
// Respostas do fornecedor simuladas; nenhuma rede ou banco.
import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import {
  deleteRegistration, deregisterUser, GarminAuthError, GARMIN_USER_ID_URL,
  GARMIN_USER_PERMISSIONS_URL, GARMIN_USER_REGISTRATION_URL, type GarminTokenSet, refreshTokens,
} from './garmin.ts'
import {
  type DisconnectDeps, disconnectGarmin, ensureFreshToken, type StoredTokens,
} from './garmin_tokens.ts'

const NOW = Date.UTC(2026, 11, 26, 12)
const hours = (h: number) => new Date(NOW + h * 3600_000).toISOString()

function store(initial: Partial<StoredTokens> | null) {
  let row: StoredTokens | null = initial == null ? null : {
    accessToken: 'at-1', refreshToken: 'rt-1', expiresAt: hours(10), refreshExpiresAt: hours(2000),
    updatedAt: 'v1', status: 'connected', ...initial,
  }
  let version = 1
  const calls = { refresh: [] as string[], deregister: [] as string[], deleted: 0, writes: 0 }
  const deps = {
    read: async (_u: string) => row ? { ...row } : null,
    async writeRefreshed(_u: string, prev: string, set: GarminTokenSet) {
      if (!row || row.updatedAt !== prev) return false
      calls.writes++
      row = {
        ...row, accessToken: set.accessToken, refreshToken: set.refreshToken ?? row.refreshToken,
        expiresAt: set.expiresAt, updatedAt: `v${++version}`, status: 'connected',
      }
      return true
    },
    async markReauth(_u: string, prev: string) {
      if (row && row.updatedAt === prev) row = { ...row, status: 'reauth_required', updatedAt: `v${++version}` }
    },
    refresh: async (rt: string): Promise<GarminTokenSet> => {
      calls.refresh.push(rt)
      return { accessToken: `at-from-${rt}`, refreshToken: `${rt}+`, expiresAt: hours(24), refreshExpiresAt: hours(2160), scopes: [] }
    },
    deregister: async (at: string) => { calls.deregister.push(at); return 'revoked' as const },
    deleteTokens: async (_u: string) => { calls.deleted++; row = null },
    now: () => NOW,
  }
  return { deps: deps as DisconnectDeps, calls, get row() { return row }, set row(r) { row = r } }
}

// 1. Token válido: não renova.
Deno.test('refresh: token válido não chama a Garmin', async () => {
  const s = store({})
  const r = await ensureFreshToken(s.deps, 'u')
  assertEquals(r, { kind: 'ok', accessToken: 'at-1', refreshed: false })
  assertEquals(s.calls.refresh.length, 0)
})

// 2/3/6. Expirado (ou dentro da margem de 600 s) → renova e guarda o refresh novo.
Deno.test('refresh: dentro da margem de 600 s renova e rotaciona o refresh token', async () => {
  const s = store({ expiresAt: new Date(NOW + 300_000).toISOString() })
  const r = await ensureFreshToken(s.deps, 'u')
  assertEquals(r, { kind: 'ok', accessToken: 'at-from-rt-1', refreshed: true })
  assertEquals(s.row?.refreshToken, 'rt-1+') // rotação gravada
  assertEquals(s.row?.status, 'connected')
})

Deno.test('refresh: expirado há horas também renova', async () => {
  const s = store({ expiresAt: hours(-5) })
  assertEquals((await ensureFreshToken(s.deps, 'u')).kind, 'ok')
  assertEquals(s.calls.refresh, ['rt-1'])
})

// 4. Concorrência: outra execução grava antes → usamos o token dela, sem sobrescrever.
Deno.test('refresh concorrente: perdedor adota o token do vencedor (resposta fora de ordem não sobrescreve)', async () => {
  const s = store({ expiresAt: hours(-1) })
  const base = s.deps.refresh
  s.deps.refresh = async (rt) => {
    // Enquanto esta renovação está no ar, outra execução grava tokens novos.
    s.row = { ...s.row!, accessToken: 'at-winner', expiresAt: hours(24), updatedAt: 'v-winner' }
    return await base(rt)
  }
  const r = await ensureFreshToken(s.deps, 'u')
  assertEquals(r, { kind: 'ok', accessToken: 'at-winner', refreshed: true })
  assertEquals(s.row?.accessToken, 'at-winner')
  assertEquals(s.calls.writes, 0)
})

Deno.test('refresh concorrente: recusa do refresh antigo após o vencedor renovar não pede reconexão', async () => {
  const s = store({ expiresAt: hours(-1) })
  s.deps.refresh = async () => {
    s.row = { ...s.row!, accessToken: 'at-winner', expiresAt: hours(24), updatedAt: 'v-winner' }
    throw new GarminAuthError('Garmin token HTTP 400', 400)
  }
  assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'ok', accessToken: 'at-winner', refreshed: true })
  assertEquals(s.row?.status, 'connected')
})

// 5. Refresh recusado em definitivo → reauth_required, sem loop.
Deno.test('refresh rejeitado (400/401): marca reauth_required e para', async () => {
  for (const status of [400, 401]) {
    const s = store({ expiresAt: hours(-1) })
    let n = 0
    s.deps.refresh = async () => { n++; throw new GarminAuthError('x', status) }
    assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'reauth' })
    assertEquals(n, 1)
    assertEquals(s.row?.status, 'reauth_required')
    // Próxima chamada não tenta de novo (sem loop).
    assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'reauth' })
    assertEquals(n, 1)
  }
})

Deno.test('refresh: falha transitória tenta 1 vez a mais e devolve transient sem marcar reauth', async () => {
  const s = store({ expiresAt: hours(-1) })
  let n = 0
  s.deps.refresh = async () => { n++; throw new GarminAuthError('x', 503) }
  assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'transient' })
  assertEquals(n, 2)
  assertEquals(s.row?.status, 'connected')
})

Deno.test('refresh: 2ª tentativa transitória bem-sucedida', async () => {
  const s = store({ expiresAt: hours(-1) })
  let n = 0
  const base = s.deps.refresh
  s.deps.refresh = async (rt) => { if (++n === 1) throw new GarminAuthError('x', 0); return await base(rt) }
  assertEquals((await ensureFreshToken(s.deps, 'u')).kind, 'ok')
})

Deno.test('refresh: sem refresh token guardado → reauth', async () => {
  const s = store({ expiresAt: hours(-1), refreshToken: null })
  assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'reauth' })
})

// Desconexão.
Deno.test('desconexão: token válido → DELETE 2xx → revoked e tokens apagados', async () => {
  const s = store({})
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'revoked')
  assertEquals(s.calls.deregister, ['at-1'])
  assertEquals(s.row, null)
})

// 7. Token expirado: renova ANTES do DELETE.
Deno.test('desconexão com token expirado: renova e revoga com o token novo', async () => {
  const s = store({ expiresAt: hours(-30) })
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'revoked')
  assertEquals(s.calls.deregister, ['at-from-rt-1'])
})

// 8. Falha temporária: nada apagado; force_local libera.
Deno.test('desconexão com falha temporária: retry, tokens mantidos; force_local apaga sem fingir revogação', async () => {
  const s = store({})
  s.deps.deregister = async () => 'transient'
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'retry')
  assert(s.row != null)
  assertEquals(await disconnectGarmin(s.deps, 'u', { forceLocal: true }), 'local_only')
  assertEquals(s.row, null)
})

// 9. 401 não é revogação.
Deno.test('desconexão: 401 com token "válido" → renova e repete; não declara revogação sem confirmação', async () => {
  const s = store({})
  const seen: string[] = []
  s.deps.deregister = async (at) => { seen.push(at); return seen.length === 1 ? 'unauthorized' : 'revoked' }
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'revoked')
  assertEquals(seen, ['at-1', 'at-from-rt-1'])

  const t = store({})
  t.deps.deregister = async () => 'unauthorized'
  assertEquals(await disconnectGarmin(t.deps, 'u'), 'local_only') // nunca 'revoked'
  assertEquals(t.row, null)
})

Deno.test('desconexão: refresh recusado → local_only (revogação não confirmada), sem DELETE', async () => {
  const s = store({ expiresAt: hours(-1) })
  s.deps.refresh = async () => { throw new GarminAuthError('x', 400) }
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'local_only')
  assertEquals(s.calls.deregister.length, 0)
})

Deno.test('desconexão: 404 → already_removed; sem conexão → not_connected', async () => {
  const s = store({})
  s.deps.deregister = async () => 'not_found'
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'already_removed')
  assertEquals(await disconnectGarmin(store(null).deps, 'u'), 'not_connected')
})

// Endpoints oficiais (R1.5).
Deno.test('endpoints de usuário em partner-gateway (D01 §4–§8)', () => {
  assertEquals(GARMIN_USER_ID_URL, 'https://apis.garmin.com/partner-gateway/rest/user/id')
  assertEquals(GARMIN_USER_PERMISSIONS_URL, 'https://apis.garmin.com/partner-gateway/rest/user/permissions')
  assertEquals(GARMIN_USER_REGISTRATION_URL, 'https://apis.garmin.com/partner-gateway/rest/user/registration')
})

Deno.test('deregisterUser: DELETE no endpoint oficial com Bearer; classifica respostas', async () => {
  const seen: { url: string; method?: string; auth?: string }[] = []
  const f = (status: number) => (async (url: string, init?: RequestInit) => {
    seen.push({ url, method: init?.method, auth: (init?.headers as Record<string, string>)?.Authorization })
    return new Response(null, { status })
  }) as unknown as typeof fetch
  assertEquals(await deregisterUser('tok', f(204)), 'revoked')
  assertEquals(seen[0], { url: GARMIN_USER_REGISTRATION_URL, method: 'DELETE', auth: 'Bearer tok' })
  assertEquals(await deregisterUser('tok', f(404)), 'not_found')
  assertEquals(await deregisterUser('tok', f(401)), 'unauthorized')
  assertEquals(await deregisterUser('tok', f(503)), 'transient')
  assertEquals(await deregisterUser('tok', f(429)), 'transient')
  assertEquals(await deregisterUser('tok', f(400)), 'failed')
  const offline = (async () => { throw new TypeError('offline') }) as unknown as typeof fetch
  assertEquals(await deregisterUser('tok', offline), 'transient')
})

Deno.test('legado deleteRegistration (só delete-user-account): contrato booleano preservado', async () => {
  const f = (status: number) => (async () => new Response(null, { status })) as unknown as typeof fetch
  assertEquals(await deleteRegistration('t', f(204)), true)
  assertEquals(await deleteRegistration('t', f(401)), true)
  assertEquals(await deleteRegistration('t', f(500)), false)
})

Deno.test('refreshTokens: grant_type=refresh_token com client_secret; status HTTP preservado no erro', async () => {
  let body = ''
  const ok = (async (_u: string, init?: RequestInit) => {
    body = String(init?.body)
    return Response.json({ access_token: 'a2', refresh_token: 'r2', expires_in: 86400, refresh_token_expires_in: 7775998 })
  }) as unknown as typeof fetch
  const cfg = { clientId: 'cid', clientSecret: 'sec', redirectUri: 'x' }
  const set = await refreshTokens(cfg, 'r1', ok)
  assertEquals(set.refreshToken, 'r2')
  const p = new URLSearchParams(body)
  assertEquals(p.get('grant_type'), 'refresh_token')
  assertEquals(p.get('refresh_token'), 'r1')
  assertEquals(p.get('client_secret'), 'sec')
  const bad = (async () => new Response('{"error":"invalid_grant"}', { status: 400 })) as unknown as typeof fetch
  try { await refreshTokens(cfg, 'r1', bad); assert(false) } catch (e) {
    assert(e instanceof GarminAuthError)
    assertEquals(e.status, 400)
    assert(!e.message.includes('invalid_grant')) // corpo nunca vai para a mensagem
  }
})
