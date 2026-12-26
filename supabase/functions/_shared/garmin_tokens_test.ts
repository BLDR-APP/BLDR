// Garmin Rev 2.1 — R1: refresh, rotação, concorrência e desconexão.
// Respostas do fornecedor simuladas; nenhuma rede ou banco.
import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import {
  deleteRegistration, deregisterUser, GarminAuthError, GARMIN_USER_ID_URL,
  GARMIN_USER_PERMISSIONS_URL, GARMIN_USER_REGISTRATION_URL, type GarminTokenSet, refreshTokens,
} from './garmin.ts'
import {
  type DisconnectDeps, disconnectGarmin, ensureFreshToken, refreshTokenAging, type StoredTokens,
} from './garmin_tokens.ts'

const NOW = Date.UTC(2026, 11, 26, 12)
const hours = (h: number) => new Date(NOW + h * 3600_000).toISOString()

/// Garmin falso fiel ao D01 §3: cada renovação devolve um refresh novo e o
/// usado deixa de valer (invalid_grant = 400).
function fakeGarmin() {
  let valid = new Set(['rt-1'])
  const calls: string[] = []
  return {
    calls,
    async refresh(rt: string): Promise<GarminTokenSet> {
      calls.push(rt)
      await new Promise((r) => setTimeout(r, 5)) // latência: abre a janela de corrida
      if (!valid.has(rt)) throw new GarminAuthError('Garmin token HTTP 400', 400)
      const next = `${rt}+`
      valid = new Set([next])
      return { accessToken: `at-from-${rt}`, refreshToken: next, expiresAt: hours(24), refreshExpiresAt: hours(2160), scopes: [] }
    },
  }
}

function store(initial: Partial<StoredTokens> | null) {
  type Row = StoredTokens & { leaseId: string | null }
  let row: Row | null = initial == null ? null : {
    accessToken: 'at-1', refreshToken: 'rt-1', expiresAt: hours(10), refreshExpiresAt: hours(2000),
    updatedAt: 'v1', status: 'connected', leaseId: null, leaseUntil: null, ...initial,
  }
  let version = 1
  let lease = 0
  const garmin = fakeGarmin()
  const calls = { refresh: garmin.calls, deregister: [] as string[], deleted: 0, writes: 0, claims: 0 }
  const deps = {
    read: async (_u: string) => row ? { ...row } : null,
    async claimLease(_u: string, id: string, until: string) {
      calls.claims++
      if (!row || row.status !== 'connected') return false
      if (row.leaseUntil && new Date(row.leaseUntil).getTime() >= NOW) return false
      row = { ...row, leaseId: id, leaseUntil: until }
      return true
    },
    async writeRefreshed(_u: string, id: string, set: GarminTokenSet) {
      if (!row || row.leaseId !== id) return false
      calls.writes++
      row = {
        ...row, accessToken: set.accessToken, refreshToken: set.refreshToken ?? row.refreshToken,
        expiresAt: set.expiresAt, updatedAt: `v${++version}`, status: 'connected', leaseId: null, leaseUntil: null,
      }
      return true
    },
    async markReauth(_u: string, id: string) {
      if (row && row.leaseId === id) row = { ...row, status: 'reauth_required', updatedAt: `v${++version}`, leaseId: null, leaseUntil: null }
    },
    async markReauthNoRefresh(_u: string) {
      if (row && !row.refreshToken) row = { ...row, status: 'reauth_required', updatedAt: `v${++version}` }
    },
    refresh: (rt: string) => garmin.refresh(rt),
    deregister: async (at: string) => { calls.deregister.push(at); return 'revoked' as const },
    deleteTokens: async (_u: string) => { calls.deleted++; row = null },
    now: () => NOW,
    sleep: (ms: number) => new Promise<void>((r) => setTimeout(r, Math.min(ms, 10))),
    newLeaseId: () => `lease-${++lease}`,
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

// 4. Concorrência REAL (Rev 2.2): duas execuções em paralelo com o mesmo
// refresh token. Sem lease, a 2ª receberia invalid_grant e marcaria reauth.
Deno.test('refresh concorrente: só 1 chamada à Garmin; ambos recebem o token novo; nada de reauth', async () => {
  const s = store({ expiresAt: hours(-1) })
  const [a, b, c] = await Promise.all([
    ensureFreshToken(s.deps, 'u'), ensureFreshToken(s.deps, 'u'), ensureFreshToken(s.deps, 'u'),
  ])
  assertEquals(s.calls.refresh, ['rt-1'])
  for (const r of [a, b, c]) assertEquals(r, { kind: 'ok', accessToken: 'at-from-rt-1', refreshed: true })
  assertEquals(s.row?.status, 'connected')
  assertEquals(s.row?.refreshToken, 'rt-1+')
})

Deno.test('refresh concorrente: lease ativo de outro processo que não conclui → transient (nunca reauth)', async () => {
  const s = store({ expiresAt: hours(-1), leaseUntil: new Date(NOW + 20_000).toISOString() } as Partial<StoredTokens>)
  assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'transient' })
  assertEquals(s.calls.refresh.length, 0)
  assertEquals(s.row?.status, 'connected')
})

Deno.test('lease vencido (processo morreu) é reassumido', async () => {
  const s = store({ expiresAt: hours(-1), leaseUntil: new Date(NOW - 1).toISOString() } as Partial<StoredTokens>)
  assertEquals((await ensureFreshToken(s.deps, 'u')).kind, 'ok')
})

Deno.test('mudança de permissões durante a renovação não descarta os tokens novos', async () => {
  const s = store({ expiresAt: hours(-1) })
  const base = s.deps.refresh
  s.deps.refresh = async (rt) => {
    s.row = { ...s.row!, updatedAt: 'v-permissions' } // garmin-activities atualizou permissões
    return await base(rt)
  }
  assertEquals((await ensureFreshToken(s.deps, 'u')).kind, 'ok')
  assertEquals(s.row?.refreshToken, 'rt-1+')
})

Deno.test('refresh antigo já consumido (sequencial): a releitura com lease usa o token novo', async () => {
  const s = store({ expiresAt: hours(-1) })
  await ensureFreshToken(s.deps, 'u')
  s.row = { ...s.row!, expiresAt: hours(-1) }
  assertEquals((await ensureFreshToken(s.deps, 'u')).kind, 'ok')
  assertEquals(s.calls.refresh, ['rt-1', 'rt-1+'])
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

Deno.test('refresh: 503/429 (não processado) repete 1 vez; rede/500 (ambíguo) NÃO repete com o mesmo refresh', async () => {
  for (const [status, expected] of [[503, 2], [429, 2], [0, 1], [500, 1]] as const) {
    const s = store({ expiresAt: hours(-1) })
    let n = 0
    s.deps.refresh = async () => { n++; throw new GarminAuthError('x', status) }
    assertEquals(await ensureFreshToken(s.deps, 'u'), { kind: 'transient' })
    assertEquals(n, expected)
    assertEquals(s.row?.status, 'connected')
  }
})

Deno.test('refresh: 503 seguido de sucesso', async () => {
  const s = store({ expiresAt: hours(-1) })
  let n = 0
  const base = s.deps.refresh
  s.deps.refresh = async (rt) => { if (++n === 1) throw new GarminAuthError('x', 503); return await base(rt) }
  assertEquals((await ensureFreshToken(s.deps, 'u')).kind, 'ok')
})

Deno.test('conexão inativa > 3 meses: refresh vencido → invalid_grant → reauth; desconexão → local_only', async () => {
  const s = store({ expiresAt: hours(-2200), refreshToken: 'rt-velho' })
  assertEquals(await disconnectGarmin(s.deps, 'u'), 'local_only')
  assertEquals(s.calls.deregister.length, 0)
})

Deno.test('refreshTokenAging: só perto do vencimento do refresh', () => {
  const r = (h: number) => ({ accessToken: 'a', refreshToken: 'r', expiresAt: null, refreshExpiresAt: hours(h), updatedAt: 'v', status: 'connected' as const })
  assert(refreshTokenAging(r(24 * 13), NOW))
  assert(!refreshTokenAging(r(24 * 30), NOW))
  assert(!refreshTokenAging(null, NOW))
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
