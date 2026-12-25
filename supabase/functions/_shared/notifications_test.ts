// deno test supabase/functions/_shared/notifications_test.ts
import { assert, assertEquals, assertRejects } from 'https://deno.land/std@0.168.0/testing/asserts.ts'
import { authorizeCron } from './cron_auth.ts'
import { classifyFcmError, mapPool } from './fcm.ts'
import {
  classifyClubEvent, fetchAllPages, filterByCategory, InvalidCategoryError, PREFS_BATCH,
} from './notification_preferences.ts'
import { currentStreak, dayKey, previousDay } from './streak.ts'

const env = (vars: Record<string, string>) => ({ get: (k: string) => vars[k] })
const req = (headers: Record<string, string> = {}) => new Request('http://x', { headers })
const SECRET = 'a'.repeat(32)

// ── Cron auth ────────────────────────────────────────────────────────────────
Deno.test('cron: secret correto passa', () => {
  assert(authorizeCron(req({ 'x-cron-secret': SECRET }), env({ CRON_SECRET: SECRET })).ok)
})
Deno.test('cron: secret errado recusa mesmo em transição', () => {
  const r = authorizeCron(req({ 'x-cron-secret': 'b'.repeat(32) }),
    env({ CRON_SECRET: SECRET, CRON_AUTH_TRANSITION: 'true' }))
  assertEquals(r.ok ? 0 : r.status, 401)
})
Deno.test('cron: sem header recusa fora da transição', () => {
  const r = authorizeCron(req(), env({ CRON_SECRET: SECRET }))
  assertEquals(r.ok ? 0 : r.status, 401)
})
Deno.test('cron: secret ausente recusa (503)', () => {
  const r = authorizeCron(req({ 'x-cron-secret': 'x' }), env({}))
  assertEquals(r.ok ? 0 : r.status, 503)
  const r2 = authorizeCron(req(), env({}))
  assertEquals(r2.ok ? 0 : r2.status, 503)
})
Deno.test('cron: sem header aceito só com CRON_AUTH_TRANSITION=true', () => {
  const r = authorizeCron(req(), env({ CRON_AUTH_TRANSITION: 'true' }))
  assert(r.ok && r.transition)
})

// ── Preferências ─────────────────────────────────────────────────────────────
type Resp = { data?: unknown[]; error?: { code: string } }
function fakeAdmin(responder: (ids: string[], call: number) => Resp) {
  let call = 0
  return {
    calls: () => call,
    from: (_t: string) => ({
      select: (_s: string) => ({
        in: (_c: string, ids: string[]) => Promise.resolve(responder(ids, call++)),
      }),
    }),
  }
}
const users = (n: number) => Array.from({ length: n }, (_, i) => ({ id: `u${i}`, notifications_enabled: true }))

Deno.test('prefs: sem linha = ligada; categoria desligada = não envia', async () => {
  const admin = fakeAdmin(() => ({ data: [{ user_id: 'u1', workout: false }, { user_id: 'u2', workout: true }] }))
  const out = await filterByCategory(admin, users(3), 'workout', env({}))
  assertEquals(out.allowed.map((u) => u.id), ['u0', 'u2'])
  assertEquals(out.muted, 1)
})
Deno.test('prefs: controle geral desligado não envia e não consulta', async () => {
  const admin = fakeAdmin(() => ({ data: [] }))
  const out = await filterByCategory(admin, [{ id: 'a', notifications_enabled: false }], 'havok', env({}))
  assertEquals(out.allowed.length, 0)
  assertEquals(admin.calls(), 0)
})
Deno.test('prefs: categoria inválida lança erro explícito', async () => {
  await assertRejects(() => filterByCategory(fakeAdmin(() => ({})), users(1), 'marketing', env({})),
    InvalidCategoryError)
})
Deno.test('prefs: tabela ausente sem flag suspende; com flag usa compat', async () => {
  const missing = () => ({ error: { code: '42P01' } })
  const strict = await filterByCategory(fakeAdmin(missing), users(2), 'workout', env({}))
  assertEquals([strict.allowed.length, strict.suspended, strict.mode], [0, 2, 'suspended'])
  const compat = await filterByCategory(fakeAdmin(missing), users(2), 'workout',
    env({ NOTIFICATION_PREFS_COMPAT: 'true' }))
  assertEquals([compat.allowed.length, compat.mode], [2, 'compat'])
})
Deno.test('prefs: falha de um lote suspende só aquele lote', async () => {
  const admin = fakeAdmin((_ids, call) => call === 1 ? { error: { code: '57014' } } : { data: [] })
  const out = await filterByCategory(admin, users(PREFS_BATCH + 10), 'hydration',
    env({ NOTIFICATION_PREFS_COMPAT: 'true' }))
  assertEquals(out.allowed.length, PREFS_BATCH)
  assertEquals(out.suspended, 10)
})

// ── Classificação Club ───────────────────────────────────────────────────────
Deno.test('club: tipos reais mapeados', () => {
  assertEquals(classifyClubEvent('community_profile', 'community').category, 'community')
  assertEquals(classifyClubEvent('wearable_workout_detected', 'wearable').category, 'workout')
  assertEquals(classifyClubEvent('level_up', null).category, 'progress')
  assertEquals(classifyClubEvent(null, 'info').category, 'community')
  const unknown = classifyClubEvent('novo_evento', 'xyz')
  assertEquals([unknown.category, unknown.known], ['community', false])
})

// ── FCM ──────────────────────────────────────────────────────────────────────
Deno.test('fcm: só remove token com evidência', () => {
  assert(classifyFcmError(404, { error: { status: 'NOT_FOUND', details: [{ errorCode: 'UNREGISTERED' }] } }).invalidToken)
  assert(classifyFcmError(400, { error: { status: 'INVALID_ARGUMENT', message: 'The registration token is not a valid FCM registration token' } }).invalidToken)
  assert(!classifyFcmError(400, { error: { status: 'INVALID_ARGUMENT', message: 'Invalid JSON payload received.' } }).invalidToken)
  assert(!classifyFcmError(401, { error: { status: 'UNAUTHENTICATED' } }).invalidToken)
  assert(!classifyFcmError(503, { error: { status: 'UNAVAILABLE' } }).invalidToken)
})
Deno.test('fcm: mapPool respeita o limite e a ordem', async () => {
  let active = 0, peak = 0
  const out = await mapPool([1, 2, 3, 4, 5, 6], 2, async (n) => {
    active++; peak = Math.max(peak, active)
    await new Promise((r) => setTimeout(r, 5))
    active--
    return n * 2
  })
  assertEquals(out, [2, 4, 6, 8, 10, 12])
  assertEquals(peak, 2)
})

// ── Paginação ────────────────────────────────────────────────────────────────
Deno.test('paginação: lê todas as páginas', async () => {
  const all = Array.from({ length: 2500 }, (_, i) => i)
  const got = await fetchAllPages((from, to) => Promise.resolve({ data: all.slice(from, to + 1), error: null }))
  assertEquals(got.length, 2500)
})

// ── Streak ───────────────────────────────────────────────────────────────────
Deno.test('streak: dias consecutivos no fuso, vários treinos = 1 dia', () => {
  const tz = 'America/Sao_Paulo'
  const days = new Set([
    dayKey('2026-12-25T02:00:00Z', tz), // 24/12 23h local
    dayKey('2026-12-25T15:00:00Z', tz),
    dayKey('2026-12-25T18:00:00Z', tz),
    dayKey('2026-12-23T12:00:00Z', tz),
  ])
  assertEquals(currentStreak(days, '2026-12-25'), 3)
})
Deno.test('streak: transições de horário de verão não quebram', () => {
  // EUA: 08/03/2026 (23 h) e 01/11/2026 (25 h).
  const tz = 'America/New_York'
  const spring = new Set(['2026-03-07', '2026-03-08', '2026-03-09'])
  assertEquals(currentStreak(spring, dayKey('2026-03-09T20:00:00Z', tz)), 3)
  const fall = new Set(['2026-10-31', '2026-11-01', '2026-11-02'])
  assertEquals(currentStreak(fall, '2026-11-02'), 3)
  assertEquals(previousDay('2026-03-01'), '2026-02-28')
})
Deno.test('streak: sem treino hoje = 0 (regra oficial)', () => {
  assertEquals(currentStreak(new Set(['2026-12-24']), '2026-12-25'), 0)
})
