// Garmin Rev 2.2 (S3/S10): migration 046 executada num Postgres ISOLADO
// (PGlite, em memória). Nada toca produção. Stubs mínimos de auth, papéis e
// das tabelas existentes (043 / wearable_activities).
import { PGlite } from 'npm:@electric-sql/pglite@0.2.17'

function assert(c: unknown, m = 'assertion failed'): asserts c { if (!c) throw new Error(m) }
function assertEquals(a: unknown, b: unknown, m = '') {
  assert(JSON.stringify(a) === JSON.stringify(b), `${m} expected ${JSON.stringify(b)}, got ${JSON.stringify(a)}`)
}

const migration = await Deno.readTextFile(
  new URL('../../supabase/migrations/20261226000046_garmin_durable_push.sql', import.meta.url),
)

const STUBS = `
  create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls;
  create schema auth; create schema bldr_club;
  grant usage on schema bldr_club, public, auth to anon, authenticated, service_role;
  create table auth.users (id uuid primary key);
  create function auth.uid() returns uuid language sql stable as
    $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
  grant execute on function auth.uid() to anon, authenticated, service_role;
  create table bldr_club.garmin_tokens (
    user_id uuid primary key references auth.users(id) on delete cascade,
    access_token text not null, refresh_token text, expires_at timestamptz,
    refresh_expires_at timestamptz, garmin_user_id text,
    permissions text[] not null default '{}',
    status text not null default 'connected' check (status in ('connected','reauth_required')),
    updated_at timestamptz not null default now());
  alter table bldr_club.garmin_tokens enable row level security;
  grant all on bldr_club.garmin_tokens to service_role;
  create table public.wearable_activities (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    provider text not null, external_activity_id text not null,
    started_at timestamptz not null, ended_at timestamptz not null,
    status text not null default 'pending', unique (provider, external_activity_id));
  grant all on public.wearable_activities to service_role;
  insert into auth.users values ('00000000-0000-0000-0000-00000000000a'), ('00000000-0000-0000-0000-00000000000b');
  insert into public.wearable_activities (user_id, provider, external_activity_id, started_at, ended_at, status)
    values ('00000000-0000-0000-0000-00000000000a', 'whoop', 'w1', now(), now(), 'confirmed');
  insert into bldr_club.garmin_tokens (user_id, access_token, refresh_token)
    values ('00000000-0000-0000-0000-00000000000a', 'at', 'rt');
`
const A = '00000000-0000-0000-0000-00000000000a'
const B = '00000000-0000-0000-0000-00000000000b'

async function fresh() {
  const db = new PGlite()
  await db.exec(STUBS)
  await db.exec(migration)
  return db
}

// deno-lint-ignore no-explicit-any
const one = async (db: PGlite, sql: string, p: unknown[] = []) => ((await db.query(sql, p)).rows[0] ?? {}) as any

const ins = (db: PGlite, over: Record<string, unknown> = {}) => db.query(
  `insert into bldr_club.garmin_push_events (summary_type, logical_key, content_hash, user_id, payload, status, received_at)
   values ($1, $2, $3, $4, $5, $6, $7)`,
  [over.type ?? 'activities', over.key ?? 'k', over.hash ?? crypto.randomUUID(), 'user' in over ? over.user : A,
    over.payload === undefined ? '{"a":1}' : over.payload, over.status ?? 'received', over.at ?? new Date().toISOString()],
)

Deno.test('046: aplica e é idempotente (reaplicar não falha nem duplica)', async () => {
  const db = await fresh()
  await db.exec(migration)
  assertEquals((await one(db, `select count(*)::int n from pg_indexes where tablename = 'garmin_push_events'`)).n >= 5, true)
  assertEquals((await one(db, `select count(*)::int n from public.wearable_activities`)).n, 1, 'atividades existentes')
  assertEquals((await one(db, `select status from public.wearable_activities`)).status, 'confirmed')
  assertEquals((await one(db, `select refresh_lease_id from bldr_club.garmin_tokens`)).refresh_lease_id, null)
})

Deno.test('046: eventos brutos inacessíveis para anon/authenticated; só service_role', async () => {
  const db = await fresh()
  await ins(db)
  for (const role of ['anon', 'authenticated']) {
    let denied = false
    try { await db.exec(`set role ${role}; select * from bldr_club.garmin_push_events;`) } catch (_) { denied = true }
    await db.exec('reset role')
    assert(denied, `${role} leu eventos brutos`)
    let rpcDenied = false
    try { await db.exec(`set role ${role}; select * from bldr_club.garmin_claim_push_events(1);`) } catch (_) { rpcDenied = true }
    await db.exec('reset role')
    assert(rpcDenied, `${role} executou o claim`)
  }
  await db.exec('set role service_role')
  assertEquals((await one(db, `select count(*)::int n from bldr_club.garmin_push_events`)).n, 1)
  await db.exec('reset role')
})

Deno.test('046: resumos de saúde — cada usuário lê só os próprios; anon nada', async () => {
  const db = await fresh()
  await db.exec(`insert into public.garmin_health_summaries (user_id, summary_type, start_time_s, duration_s)
    values ('${A}', 'dailies', 1, 10), ('${B}', 'dailies', 1, 10)`)
  await db.exec(`set role authenticated; set request.jwt.claim.sub = '${A}'`)
  const rows = (await db.query(`select user_id from public.garmin_health_summaries`)).rows
  await db.exec('reset role')
  assertEquals(rows.length, 1)
  let anonDenied = false
  try { await db.exec(`set role anon; select * from public.garmin_health_summaries`) } catch (_) { anonDenied = true }
  await db.exec('reset role')
  assert(anonDenied)
})

Deno.test('046: idempotência por (tipo, chave, hash) e conteúdo exige usuário conhecido', async () => {
  const db = await fresh()
  await ins(db, { hash: 'h' })
  let dup = false
  try { await ins(db, { hash: 'h' }) } catch (_) { dup = true }
  assert(dup)
  let orphan = false
  try { await ins(db, { user: null, payload: '{"x":1}' }) } catch (_) { orphan = true }
  assert(orphan, 'payload sem usuário aceito')
  await ins(db, { user: null, payload: null, status: 'ignored' })
})

Deno.test('046: claim — elegibilidade, attempts no claim, lease vencido, backoff e limite', async () => {
  const db = await fresh()
  await ins(db, { key: 'due' })
  await ins(db, { key: 'later' })
  await db.exec(`update bldr_club.garmin_push_events set status = 'error', next_attempt_at = now() + interval '1 hour' where logical_key = 'later'`)
  await ins(db, { key: 'stuck' })
  await db.exec(`update bldr_club.garmin_push_events set status = 'processing', claimed_at = now() - interval '10 minutes', attempts = 1 where logical_key = 'stuck'`)
  await ins(db, { key: 'busy' })
  await db.exec(`update bldr_club.garmin_push_events set status = 'processing', claimed_at = now(), attempts = 1 where logical_key = 'busy'`)
  await ins(db, { key: 'exhausted' })
  await db.exec(`update bldr_club.garmin_push_events set status = 'error', attempts = 5, next_attempt_at = now() - interval '1 minute' where logical_key = 'exhausted'`)
  await ins(db, { key: 'done', status: 'processed' })

  const got = (await db.query(`select logical_key, status, attempts from bldr_club.garmin_claim_push_events(50) order by logical_key`)).rows
  assertEquals(got, [{ logical_key: 'due', status: 'processing', attempts: 1 }, { logical_key: 'stuck', status: 'processing', attempts: 2 }])
  // Segundo claim imediato não pega as mesmas linhas.
  assertEquals((await db.query(`select * from bldr_club.garmin_claim_push_events(50)`)).rows.length, 0)
  // Esgotadas viram dead (visíveis).
  assertEquals((await one(db, `select bldr_club.garmin_mark_stuck_dead() n`)).n, 1)
  assertEquals((await one(db, `select status from bldr_club.garmin_push_events where logical_key = 'exhausted'`)).status, 'dead')
})

Deno.test('046: purge só remove terminados e vencidos; pendentes e dead recentes ficam', async () => {
  const db = await fresh()
  for (const [key, status] of [['p', 'processed'], ['i', 'ignored'], ['r', 'received'], ['e', 'error'], ['x', 'processing'], ['d', 'dead']]) {
    await ins(db, { key, status, payload: status === 'ignored' ? null : '{"a":1}' })
  }
  await db.exec(`update bldr_club.garmin_push_events set purge_after = now() - interval '1 day'`)
  assertEquals((await one(db, `select bldr_club.garmin_purge_push_events() n`)).n, 2)
  const left = (await db.query(`select logical_key from bldr_club.garmin_push_events order by 1`)).rows.map((r: any) => r.logical_key)
  assertEquals(left, ['d', 'e', 'r', 'x'])
  await db.exec(`update bldr_club.garmin_push_events set received_at = now() - interval '91 days' where logical_key = 'd'`)
  assertEquals((await one(db, `select bldr_club.garmin_purge_push_events() n`)).n, 1)
})

Deno.test('046: exclusão da conta remove eventos e resumos do usuário (cascade)', async () => {
  const db = await fresh()
  await ins(db)
  await db.exec(`insert into public.garmin_health_summaries (user_id, summary_type, start_time_s, duration_s) values ('${A}', 'sleeps', 1, 1)`)
  await db.exec(`delete from auth.users where id = '${A}'`)
  assertEquals((await one(db, `select count(*)::int n from bldr_club.garmin_push_events`)).n, 0)
  assertEquals((await one(db, `select count(*)::int n from public.garmin_health_summaries`)).n, 0)
})

Deno.test('046: rollback documentado preserva os dados (rename, sem drop de tabela)', async () => {
  const db = await fresh()
  await ins(db)
  const block = migration.slice(migration.indexOf('-- ROLLBACK'))
  assert(!/drop table/i.test(block), 'rollback não pode dropar tabela')
  const sql = block.split('\n').filter((l) => /^--\s{4}(alter|revoke|drop function)/.test(l))
    .map((l) => l.replace(/^--\s{4}/, '')).join('\n')
  await db.exec(sql)
  assertEquals((await one(db, `select count(*)::int n from bldr_club.garmin_push_events_rollback_046`)).n, 1)
  await db.exec(migration) // reaplicar depois do rollback funciona
})
