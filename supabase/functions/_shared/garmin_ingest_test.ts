// Garmin Rev 2.1 — R2: recepção durável, idempotência, substituição,
// fora de ordem, falhas e eventos de controle. Fixtures SINTÉTICAS.
import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import {
  backoffMs, type IngestDeps, MAX_ATTEMPTS, type ProcessDeps, processPending, receivePush, type StoredRow,
} from './garmin_ingest.ts'
import {
  activityEventIsNewer, canonicalJson, clientIp, healthReplaces, ipInGarminRanges, latestBodyBattery, logicalKey,
  minimizedPayload, normalizeHealthSummary, pushScope,
} from './garmin_push.ts'

const GU = 'garmin-user-synthetic'
const BU = '00000000-0000-0000-0000-00000000000a'

const activity = (over: Record<string, unknown> = {}) => ({
  userId: GU, summaryId: 'S-1', activityId: 1001, activityType: 'RUNNING',
  startTimeInSeconds: 1798200000, startTimeOffsetInSeconds: -10800, durationInSeconds: 1800,
  averageHeartRateInBeatsPerMinute: 140, maxHeartRateInBeatsPerMinute: 170,
  activeKilocalories: 300, distanceInMeters: 5000, deviceName: 'Forerunner 265',
  startingLatitudeInDegree: -19.9, startingLongitudeInDegree: -43.9, ...over,
})
const daily = (over: Record<string, unknown> = {}) => ({
  userId: GU, summaryId: 'D-1', calendarDate: '2026-12-26', startTimeInSeconds: 1798167600,
  startTimeOffsetInSeconds: -10800, durationInSeconds: 43200, restingHeartRateInBeatsPerMinute: 52,
  steps: 9000, ...over,
})

/// Banco em memória com a mesma unicidade da migration 046.
function memoryDb(opts: { failInsert?: boolean; users?: Record<string, string> } = {}) {
  const rows: StoredRow[] = []
  let seq = 0
  const ingest: IngestDeps = {
    resolveUsers: async (ids) => new Map(ids.filter((i) => (opts.users ?? { [GU]: BU })[i])
      .map((i) => [i, (opts.users ?? { [GU]: BU })[i]])),
    async insertRows(batch) {
      if (opts.failInsert) throw new Error('db down')
      let n = 0
      for (const r of batch) {
        if (rows.some((x) => x.summary_type === r.summary_type && x.logical_key === r.logical_key && x.content_hash === r.content_hash)) continue
        rows.push({ ...r, id: ++seq, attempts: 0, received_at: new Date(seq * 1000).toISOString() } as StoredRow & { status: string })
        n++
      }
      return n
    },
  }
  return { rows, ingest }
}

function processor(db: ReturnType<typeof memoryDb>, over: Partial<ProcessDeps> = {}) {
  const state = {
    activities: new Map<string, { status: string; data: Record<string, unknown>; eventAt: string }>(),
    health: new Map<string, { duration_s: number; metrics: Record<string, unknown>; receivedAt: string }>(),
    tokensDeleted: [] as string[], permissions: [] as string[][], refreshed: [] as string[],
    connected: new Set([BU]),
    clock: Date.UTC(2026, 11, 26, 12),
  }
  // deno-lint-ignore no-explicit-any
  const m = (r: any) => r as { status: string; claimed_at?: number; next_attempt_at?: number; outcome?: string }
  const deps: ProcessDeps = {
    normalizeActivities: true, normalizeHealth: true,
    now: () => state.clock,
    // Mesma semântica do RPC garmin_claim_push_events (migration 046).
    async claim(limit) {
      const lease = 5 * 60_000
      const eligible = db.rows.filter((r) => {
        const x = m(r)
        const due = (x.next_attempt_at ?? 0) <= state.clock
        return r.attempts < MAX_ATTEMPTS && (
          (['received', 'error'].includes(x.status) && due) ||
          (x.status === 'processing' && (x.claimed_at ?? 0) < state.clock - lease))
      }).slice(0, limit)
      for (const r of eligible) {
        Object.assign(r, { status: 'processing', claimed_at: state.clock, attempts: r.attempts + 1 })
      }
      return eligible.map((r) => ({ ...r }))
    },
    async finish(id, status, outcome, next) {
      const r = db.rows.find((x) => x.id === id)!
      if (m(r).status !== 'processing') return
      Object.assign(r, { status, outcome, next_attempt_at: next ? new Date(next).getTime() : undefined })
    },
    isConnected: async (u) => state.connected.has(u),
    deleteTokens: async (u) => { state.tokensDeleted.push(u); state.connected.delete(u) },
    updatePermissions: async (_u, p) => { state.permissions.push(p) },
    overlapping: async () => [],
    async upsertActivity(_u, a, eventAt) {
      const id = String(a.external_activity_id)
      const cur = state.activities.get(id)
      if (!cur) { state.activities.set(id, { status: 'pending', data: a, eventAt }); return 'inserted' }
      if (cur.status !== 'pending') return 'kept'
      if (!activityEventIsNewer(cur.eventAt, eventAt)) return 'stale'
      Object.assign(cur, { data: a, eventAt })
      return 'updated'
    },
    async upsertHealth(u, h, eventAt) {
      const k = `${u}:${h.summary_type}:${h.start_time_s}`
      const cur = state.health.get(k)
      if (!healthReplaces(cur?.duration_s ?? null, h.duration_s, cur?.receivedAt ?? null, eventAt)) return false
      state.health.set(k, { duration_s: h.duration_s, metrics: h.metrics, receivedAt: eventAt })
      return true
    },
    maybeRefreshToken: async (u) => { state.refreshed.push(u) },
    ...over,
  }
  return { deps, state }
}

// 1. Evento válido: grava antes de responder; processa depois.
Deno.test('PUSH válido: gravado (minimizado) e processado; atividade fica pending', async () => {
  const db = memoryDb()
  const r = await receivePush({ activities: [activity()] }, db.ingest)
  assertEquals([r.ok, r.received, r.stored, r.duplicates], [true, 1, 1, 0])
  const stored = db.rows[0]
  assertEquals(stored.user_id, BU)
  assert(!('startingLatitudeInDegree' in (stored.payload ?? {}))) // GPS nunca guardado
  assertEquals(stored.payload?.deviceName, 'Forerunner 265')
  const p = processor(db)
  const out = await processPending(p.deps)
  assertEquals(out.processed, 1)
  const a = p.state.activities.get('S-1')!
  assertEquals(a.status, 'pending') // XP só após confirmação do usuário
  assertEquals(a.data.device_name, 'Forerunner 265')
  assertEquals(a.data.start_offset_seconds, -10800)
  assertEquals(p.state.refreshed, [BU])
})

// 2. Payload inválido / vazio.
Deno.test('PUSH inválido: lixo ignorado; corpo vazio → ok sem gravar', async () => {
  const db = memoryDb()
  assertEquals((await receivePush('x', db.ingest)).received, 0)
  assertEquals((await receivePush({ activities: [1, null, 'a'] }, db.ingest)).received, 0)
  const r = await receivePush({ activities: [activity({ startTimeInSeconds: 'x' })] }, db.ingest)
  assertEquals(r.stored, 1)
  const p = processor(db)
  await processPending(p.deps)
  assertEquals(p.state.activities.size, 0)
  // deno-lint-ignore no-explicit-any
  assertEquals((db.rows[0] as any).outcome, 'invalid')
})

// 3. Reenvio idêntico (Garmin repete após timeout).
Deno.test('duplicado idêntico: não grava de novo nem duplica atividade/XP', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity()] }, db.ingest)
  const again = await receivePush({ activities: [activity()] }, db.ingest)
  assertEquals([again.stored, again.duplicates], [0, 1])
  const p = processor(db)
  await processPending(p.deps)
  assertEquals(p.state.activities.size, 1)
})

// 4. Resumo atualizado (D02 §5.1): duração maior substitui.
Deno.test('resumo atualizado: versão mais longa substitui a anterior', async () => {
  const db = memoryDb()
  await receivePush({ dailies: [daily({ durationInSeconds: 43200, restingHeartRateInBeatsPerMinute: 55 })] }, db.ingest)
  await receivePush({ dailies: [daily({ durationInSeconds: 86400, restingHeartRateInBeatsPerMinute: 52 })] }, db.ingest)
  assertEquals(db.rows.length, 2) // mesmo logical_key, conteúdo diferente
  const p = processor(db)
  await processPending(p.deps)
  const h = [...p.state.health.values()][0]
  assertEquals(h.duration_s, 86400)
  assertEquals(h.metrics.restingHeartRateInBeatsPerMinute, 52)
})

// 5. Fora de ordem: a versão curta chegando depois não substitui.
Deno.test('fora de ordem: versão mais curta que chega depois não sobrescreve', async () => {
  const db = memoryDb()
  await receivePush({ dailies: [daily({ durationInSeconds: 86400, restingHeartRateInBeatsPerMinute: 52 })] }, db.ingest)
  await receivePush({ dailies: [daily({ durationInSeconds: 43200, restingHeartRateInBeatsPerMinute: 60 })] }, db.ingest)
  const p = processor(db)
  await processPending(p.deps)
  const h = [...p.state.health.values()][0]
  assertEquals([h.duration_s, h.metrics.restingHeartRateInBeatsPerMinute], [86400, 52])
  // deno-lint-ignore no-explicit-any
  assertEquals((db.rows[1] as any).outcome, 'superseded')
})

Deno.test('atividade atualizada: substitui enquanto pending; confirmada nunca muda', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity()] }, db.ingest)
  const p = processor(db)
  await processPending(p.deps)
  await receivePush({ manuallyUpdatedActivities: [activity({ activeKilocalories: 320 })] }, db.ingest)
  await processPending(p.deps)
  assertEquals(p.state.activities.get('S-1')!.data.calories, 320)
  p.state.activities.get('S-1')!.status = 'confirmed'
  await receivePush({ manuallyUpdatedActivities: [activity({ activeKilocalories: 999 })] }, db.ingest)
  await processPending(p.deps)
  assertEquals(p.state.activities.get('S-1')!.data.calories, 320)
})

// 6. Falha de persistência → 500 (Garmin reenvia).
Deno.test('falha ao gravar: ok=false (endpoint responde 500 e a Garmin reenvia)', async () => {
  const r = await receivePush({ activities: [activity()] }, memoryDb({ failInsert: true }).ingest)
  assertEquals(r.ok, false)
  const r2 = await receivePush({ activities: [activity()] }, {
    ...memoryDb().ingest, resolveUsers: async () => { throw new Error('x') },
  })
  assertEquals(r2.ok, false)
})

// 7/8. Falha de processamento → backoff, retomada, dead-letter (Rev 2.2).
Deno.test('falha de processamento: error com backoff; retomada só após next_attempt_at; dead após MAX_ATTEMPTS', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity()] }, db.ingest)
  let fail = true
  const p = processor(db, {
    upsertActivity: async () => { if (fail) throw new Error('activity_insert'); return 'inserted' },
  })
  assertEquals((await processPending(p.deps)).errors, 1)
  // deno-lint-ignore no-explicit-any
  assertEquals((db.rows[0] as any).status, 'error')
  fail = false
  assertEquals((await processPending(p.deps)).processed, 0) // ainda em backoff
  p.state.clock += backoffMs(1)
  assertEquals((await processPending(p.deps)).processed, 1)

  const db2 = memoryDb()
  await receivePush({ activities: [activity()] }, db2.ingest)
  const q = processor(db2, { upsertActivity: async () => { throw new Error('boom') } })
  for (let i = 0; i < MAX_ATTEMPTS + 3; i++) { await processPending(q.deps); q.state.clock += 7 * 3600_000 }
  assertEquals(db2.rows[0].attempts, MAX_ATTEMPTS)
  // deno-lint-ignore no-explicit-any
  assertEquals((db2.rows[0] as any).status, 'dead') // mantido para revisão, nunca perdido em silêncio
  assertEquals([backoffMs(1), backoffMs(3), backoffMs(20)], [120_000, 480_000, 6 * 3600_000])
})

Deno.test('instância morreu no meio (processing sem finish): lease vence e a linha é retomada', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity()] }, db.ingest)
  const crash = processor(db, { finish: async () => { throw new Error('killed') }, upsertActivity: async () => { throw new Error('killed') } })
  await processPending(crash.deps) // claim feito; nada finalizado
  // deno-lint-ignore no-explicit-any
  assertEquals((db.rows[0] as any).status, 'processing')
  const p = processor(db)
  p.state.clock = crash.state.clock
  assertEquals((await processPending(p.deps)).processed, 0) // lease ainda vale
  p.state.clock += 6 * 60_000
  assertEquals((await processPending(p.deps)).processed, 1)
  assertEquals(p.state.activities.size, 1)
})

Deno.test('dois processadores concorrentes: cada linha é processada uma única vez', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity({ summaryId: 'A' }), activity({ summaryId: 'B' })] }, db.ingest)
  const p = processor(db)
  let inserts = 0
  const base = p.deps.upsertActivity
  p.deps.upsertActivity = async (...args) => { inserts++; return await base(...args) }
  const [x, y] = await Promise.all([processPending(p.deps), processPending(p.deps)])
  assertEquals(x.processed + y.processed, 2)
  assertEquals(inserts, 2)
})

Deno.test('sem novo PUSH: o dreno (mesmo processPending) recupera pendências', async () => {
  const db = memoryDb()
  await receivePush({ dailies: [daily()] }, db.ingest)
  // nenhum processamento após o 200 (waitUntil não rodou)
  const drain = processor(db)
  assertEquals((await processPending(drain.deps, 200)).processed, 1)
})

Deno.test('desconectado após a recepção: evento pendente não recria dados', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity()], dailies: [daily()] }, db.ingest)
  const p = processor(db)
  p.state.connected.clear()
  const out = await processPending(p.deps)
  assertEquals(out.byOutcome.disconnected, 2)
  assertEquals(p.state.activities.size + p.state.health.size, 0)
})

Deno.test('mesma duração fora de ordem: a entrega mais nova vence; atividade editada pode reduzir duração', async () => {
  const db = memoryDb()
  await receivePush({ dailies: [daily({ restingHeartRateInBeatsPerMinute: 50 })] }, db.ingest) // id 1, t=1s
  await receivePush({ dailies: [daily({ restingHeartRateInBeatsPerMinute: 51 })] }, db.ingest) // id 2, t=2s
  const p = processor(db)
  // processa a mais nova primeiro (ex.: a antiga estava em backoff)
  const [older, newer] = db.rows
  Object.assign(older, { next_attempt_at: Number.MAX_SAFE_INTEGER })
  await processPending(p.deps)
  Object.assign(older, { next_attempt_at: 0 })
  await processPending(p.deps)
  assertEquals([...p.state.health.values()][0].metrics.restingHeartRateInBeatsPerMinute, 51)
  void newer

  await receivePush({ activities: [activity({ durationInSeconds: 3600 })] }, db.ingest)
  await processPending(p.deps)
  await receivePush({ manuallyUpdatedActivities: [activity({ durationInSeconds: 1200 })] }, db.ingest)
  await processPending(p.deps)
  assertEquals(p.state.activities.get('S-1')!.data.duration_seconds, 1200) // edição legítima aplicada
})

// 9. Deregistration.
Deno.test('deregistration: apaga os tokens do usuário', async () => {
  const db = memoryDb()
  await receivePush({ deregistrations: [{ userId: GU }] }, db.ingest)
  const p = processor(db)
  await processPending(p.deps)
  assertEquals(p.state.tokensDeleted, [BU])
  assertEquals(p.state.refreshed, []) // não renova quem saiu
})

// 10. Mudança de permissões.
Deno.test('userPermissionsChange: grava a nova lista', async () => {
  const db = memoryDb()
  await receivePush({ userPermissionsChange: [{ userId: GU, summaryId: 'P-1', permissions: ['HEALTH_EXPORT', 7], changeTimeInSeconds: 1 }] }, db.ingest)
  const p = processor(db)
  await processPending(p.deps)
  assertEquals(p.state.permissions, [['HEALTH_EXPORT']])
})

// 11. Usuário desconhecido / errado.
Deno.test('usuário desconhecido: registrado sem conteúdo e nunca atribuído a outro', async () => {
  const db = memoryDb()
  const r = await receivePush({ activities: [activity({ userId: 'outro' })] }, db.ingest)
  assertEquals(r.unknown_user, 1)
  assertEquals(db.rows[0].payload, null)
  assertEquals(db.rows[0].user_id, null)
  const p = processor(db)
  await processPending(p.deps)
  assertEquals(p.state.activities.size, 0)
})

Deno.test('fora do escopo (Women\'s Health, GPS, epochs): sem conteúdo guardado', async () => {
  const db = memoryDb()
  const r = await receivePush({ mct: [{ userId: GU, summaryId: 'W' }], activityDetails: [{ userId: GU, summaryId: 'G' }], epochs: [{ userId: GU }] }, db.ingest)
  assertEquals(r.out_of_scope, 3)
  assert(db.rows.every((x) => x.payload === null))
  assertEquals(pushScope('mct'), 'out_of_scope')
})

Deno.test('normalização desligada: guarda e marca stored_raw, sem criar atividade nem saúde', async () => {
  const db = memoryDb()
  await receivePush({ activities: [activity()], dailies: [daily()] }, db.ingest)
  const p = processor(db, { normalizeActivities: false, normalizeHealth: false })
  const out = await processPending(p.deps)
  assertEquals(out.byOutcome.stored_raw, 2)
  assertEquals(p.state.activities.size + p.state.health.size, 0)
})

// Regras puras.
Deno.test('saúde: só campos oficiais; ausente continua ausente (nunca zero)', () => {
  assertEquals(normalizeHealthSummary('dailies', daily({ restingHeartRateInBeatsPerMinute: undefined, steps: undefined }))?.metrics, {})
  const s = normalizeHealthSummary('sleeps', { userId: GU, startTimeInSeconds: 10, durationInSeconds: 28800, overallSleepScore: { value: 87, qualifierKey: 'GOOD' } })
  assertEquals(s?.metrics, { overallSleepScore: 87, sleepDurationInSeconds: 28800 })
  const st = normalizeHealthSummary('stressDetails', { userId: GU, startTimeInSeconds: 100, durationInSeconds: 540, timeOffsetBodyBatteryValues: { '0': 55, '360': 59, '180': 56 } })
  assertEquals(st?.metrics.bodyBattery, { value: 59, atSeconds: 460 })
  assertEquals(latestBodyBattery({ '0': -1, '10': 140 }, 0), null)
  assertEquals(normalizeHealthSummary('epochs', daily()), null)
})

Deno.test('chaves e minimização', () => {
  assertEquals(logicalKey('dailies', daily()), `${GU}:1798167600`)
  assertEquals(logicalKey('activities', activity()), `${GU}:S-1`)
  assertEquals(minimizedPayload('dailies', daily())?.steps, 9000) // Rev 2.5
  assertEquals(minimizedPayload('dailies', daily({ spo2: 97 }))?.spo2, undefined)
  assertEquals(canonicalJson({ b: 1, a: [{ d: 2, c: 1 }] }), '{"a":[{"c":1,"d":2}],"b":1}')
  assert(healthReplaces(null, 1) && healthReplaces(10, 10) && !healthReplaces(10, 9))
  assert(healthReplaces(10, 10, '2026-12-26T10:00:00Z', '2026-12-26T11:00:00Z'))
  assert(!healthReplaces(10, 10, '2026-12-26T11:00:00Z', '2026-12-26T10:00:00Z'))
  assert(activityEventIsNewer(null, 'x') && !activityEventIsNewer('2026-12-26T11:00:00Z', '2026-12-26T10:00:00Z'))
})

// 12. Origem não autorizada (allowlist opcional).
Deno.test('faixas de IP da Garmin (D02/D03 §4)', () => {
  assert(ipInGarminRanges('204.77.163.10'))
  assert(ipInGarminRanges('98.199.125.1'))
  assert(!ipInGarminRanges('8.8.8.8'))
  assert(!ipInGarminRanges(null))
  assert(!ipInGarminRanges('2001:db8::1'))
  assertEquals(clientIp(new Headers({ 'cf-connecting-ip': '204.77.162.1', 'x-forwarded-for': '1.2.3.4' })), '204.77.162.1')
  assertEquals(clientIp(new Headers({ 'x-forwarded-for': '204.77.162.1' })), null)
})

// Rev 2.4: eventos simulados nunca normalizam nem aplicam controle.
Deno.test('simulado: marcado na recepção e nunca normalizado/aplicado', async () => {
  // deno-lint-ignore no-explicit-any
  const inserted: any[] = []
  const r = await receivePush({ activities: [{ userId: 'g1', summaryId: 's1', activityId: 1, startTimeInSeconds: 1, durationInSeconds: 60 }] }, {
    resolveUsers: async () => new Map([['g1', 'u1']]),
    insertRows: async (rows) => { inserted.push(...rows); return rows.length },
  }, { simulated: true })
  assert(r.ok && inserted.length === 1 && inserted[0].simulated === true)

  const calls: string[] = []
  const finished: string[] = []
  const rows = [
    { id: 1, user_id: 'u1', attempts: 1, received_at: '2026-12-26T00:00:00Z', simulated: true, summary_type: 'activities', payload: { activityId: 1, startTimeInSeconds: 1, durationInSeconds: 60 } },
    { id: 2, user_id: 'u1', attempts: 1, received_at: '2026-12-26T00:00:00Z', simulated: true, summary_type: 'deregistrations', payload: {} },
  ]
  // deno-lint-ignore no-explicit-any
  const out = await processPending({
    normalizeActivities: true, normalizeHealth: true,
    claim: async () => rows as any,
    finish: async (_id: number, _s: string, o: string) => { finished.push(o) },
    isConnected: async () => true,
    deleteTokens: async () => { calls.push('deleteTokens') },
    updatePermissions: async () => { calls.push('perm') },
    overlapping: async () => { calls.push('overlap'); return [] },
    upsertActivity: async () => { calls.push('upsert'); return 'inserted' },
    upsertHealth: async () => { calls.push('health'); return true },
  // deno-lint-ignore no-explicit-any
  } as any)
  assertEquals(out.byOutcome, { simulated: 2 })
  assertEquals(calls, [])
  assertEquals(finished, ['simulated', 'simulated'])
})
