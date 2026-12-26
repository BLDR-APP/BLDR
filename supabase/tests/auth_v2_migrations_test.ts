// Testes isolados (PGlite, Postgres em WASM — sem tocar produção) da
// migration 044 (claim_requested_username) e da contenção BL-37
// (user_profiles_lock_role). O esquema espelha o de produção auditado em
// 25/12/2026: grants de anon/authenticated, RLS e policies de user_profiles,
// e os helpers auth.uid()/auth.role()/auth.jwt() do Supabase.
//
// Rodar: deno test -A supabase/tests/auth_v2_migrations_test.ts
import { PGlite } from 'npm:@electric-sql/pglite@0.2.17'
import { assertEquals, assertRejects } from 'https://deno.land/std@0.224.0/assert/mod.ts'

const root = new URL('../', import.meta.url)
const m044 = await Deno.readTextFile(new URL('migrations/20261225000044_claim_requested_username.sql', root))
const bl37 = await Deno.readTextFile(new URL('migrations/20261226000045_lock_user_profiles_role.sql', root))

const A = '00000000-0000-0000-0000-00000000000a'
const B = '00000000-0000-0000-0000-00000000000b'
const C = '00000000-0000-0000-0000-00000000000c'

const schema = `
  create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls;
  create schema auth;
  create function auth.jwt() returns jsonb language sql stable as
    $$ select coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb $$;
  create function auth.uid() returns uuid language sql stable as $$ select nullif(auth.jwt()->>'sub','')::uuid $$;
  create function auth.role() returns text language sql stable as $$ select nullif(auth.jwt()->>'role','') $$;
  grant usage on schema auth to anon, authenticated, service_role;
  grant execute on all functions in schema auth to anon, authenticated, service_role;
  create type public.user_role as enum ('admin','trainer','member');
  create table public.user_profiles (
    id uuid primary key, email text, full_name text, username text unique,
    role public.user_role default 'member', onboarding_completed boolean default false,
    onboarding_data jsonb, updated_at timestamptz);
  alter table public.user_profiles enable row level security;
  create policy "user can select own profile" on public.user_profiles for select to authenticated using (id = auth.uid());
  create policy "Permitir Leitura CRM" on public.user_profiles for select to authenticated using (true);
  create policy "user can update own profile" on public.user_profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
  create policy "user can upsert own profile" on public.user_profiles for insert to authenticated with check (id = auth.uid());
  grant usage on schema public to anon, authenticated, service_role;
  grant all on public.user_profiles to anon, authenticated, service_role;
  insert into public.user_profiles(id, email, full_name, username) values
    ('${B}', 'b@x', 'B', 'ocupado'),
    ('${C}', 'c@x', 'C', 'ja.tenho');
`

async function fresh() {
  const db = new PGlite()
  await db.exec(schema)
  await db.exec(m044)
  await db.exec(bl37)
  return db
}

/** Executa como o papel do JWT (como o PostgREST faz) e volta a postgres. */
async function as<T>(db: PGlite, claims: Record<string, unknown> | null, sql: string, params: unknown[] = []): Promise<T[]> {
  await db.query(`select set_config('request.jwt.claims', $1, false)`, [claims ? JSON.stringify(claims) : ''])
  const role = (claims?.role as string | undefined) ?? null
  if (role) await db.exec(`set role ${role}`)
  try {
    return (await db.query<T>(sql, params)).rows
  } finally {
    await db.exec('reset role')
    await db.query(`select set_config('request.jwt.claims', '', false)`)
  }
}

const user = (sub: string, requested?: string) => ({
  sub, role: 'authenticated', user_metadata: requested === undefined ? {} : { requested_username: requested },
})
const claim = async (db: PGlite, claims: Record<string, unknown>) =>
  (await as<{ r: string }>(db, claims, 'select public.claim_requested_username() as r'))[0].r
const profile = async (db: PGlite, id: string) =>
  (await db.query<{ username: string | null; role: string }>('select username, role::text from public.user_profiles where id=$1', [id])).rows[0]

// ---------- C1 — claim_requested_username ----------

Deno.test('044: sem perfil → pending (nada gravado)', async () => {
  const db = await fresh()
  assertEquals(await claim(db, user(A, 'pedro.lima')), 'pending')
  assertEquals(await profile(db, A), undefined)
})

Deno.test('044: aplica após o onboarding; idempotente; não toca terceiros', async () => {
  const db = await fresh()
  // Onboarding: upsert sem role (como o app faz).
  await as(db, user(A), `insert into public.user_profiles(id,email,full_name,onboarding_completed) values ($1,'a@x','A',true)
    on conflict (id) do update set full_name=excluded.full_name, onboarding_completed=true`, [A])
  assertEquals(await claim(db, user(A, ' Pedro.Lima ')), 'applied')
  assertEquals((await profile(db, A)).username, 'pedro.lima')
  assertEquals(await claim(db, user(A, 'pedro.lima')), 'already_set')
  assertEquals(await claim(db, user(A, 'outro.nome')), 'already_set')
  assertEquals((await profile(db, A)).username, 'pedro.lima')
  assertEquals((await profile(db, B)).username, 'ocupado')
  assertEquals((await profile(db, C)).username, 'ja.tenho')
})

Deno.test('044: formato inválido, ocupado, sem pedido, username existente preservado', async () => {
  const db = await fresh()
  await db.query(`insert into public.user_profiles(id) values ($1)`, [A])
  assertEquals(await claim(db, user(A, 'ab')), 'invalid')
  assertEquals(await claim(db, user(A, 'com espaço')), 'invalid')
  assertEquals(await claim(db, user(A, "x'; drop table x;--")), 'invalid')
  assertEquals(await claim(db, user(A)), 'none')
  assertEquals(await claim(db, user(A, 'ocupado')), 'taken')
  assertEquals((await profile(db, A)).username, null)
  assertEquals((await profile(db, B)).username, 'ocupado')
  assertEquals(await claim(db, user(C, 'novo.nome')), 'already_set')
  assertEquals((await profile(db, C)).username, 'ja.tenho')
})

Deno.test('044: anon e chamada sem sessão não alteram nada', async () => {
  const db = await fresh()
  await assertRejects(() => as(db, { role: 'anon' }, 'select public.claim_requested_username()'))
  // Sem sub (sessão ausente) → none.
  assertEquals(await claim(db, { role: 'authenticated', user_metadata: { requested_username: 'x.y.z' } }), 'none')
})

Deno.test('044: security invoker + search_path fixo + grants restritos', async () => {
  const db = await fresh()
  const f = (await db.query<{ secdef: boolean; cfg: string[] | null }>(
    `select prosecdef secdef, proconfig cfg from pg_proc where proname='claim_requested_username'`)).rows[0]
  assertEquals(f.secdef, false)
  assertEquals(f.cfg, ['search_path=public, pg_temp'])
  const can = async (r: string) => (await db.query<{ ok: boolean }>(
    `select has_function_privilege('${r}','public.claim_requested_username()','execute') ok`)).rows[0].ok
  assertEquals(await can('anon'), false)
  assertEquals(await can('authenticated'), true)
})

// ---------- BL-37 — user_profiles_lock_role ----------

Deno.test('BL-37: usuário comum não muda o próprio role (UPDATE, INSERT, UPSERT)', async () => {
  const db = await fresh()
  await as(db, user(A), `insert into public.user_profiles(id, role) values ($1, 'admin')`, [A])
  assertEquals((await profile(db, A)).role, 'member')
  await as(db, user(A), `update public.user_profiles set role='admin' where id=$1`, [A])
  assertEquals((await profile(db, A)).role, 'member')
  await as(db, user(A), `insert into public.user_profiles(id, role, full_name) values ($1,'trainer','Novo')
    on conflict (id) do update set role=excluded.role, full_name=excluded.full_name`, [A])
  const p = (await db.query<{ role: string; full_name: string }>('select role::text, full_name from public.user_profiles where id=$1', [A])).rows[0]
  assertEquals(p, { role: 'member', full_name: 'Novo' }) // resto do upsert segue
  await as(db, { role: 'anon' }, `update public.user_profiles set role='admin'`)
  assertEquals((await profile(db, B)).role, 'member')
})

Deno.test('BL-37: onboarding, perfil e claim seguem funcionando', async () => {
  const db = await fresh()
  await as(db, user(A), `insert into public.user_profiles(id,email,full_name,onboarding_data,onboarding_completed,updated_at)
    values ($1,'a@x','A','{"v":3}',true,now()) on conflict (id) do update set onboarding_completed=true`, [A])
  await as(db, user(A), `update public.user_profiles set full_name='Ana', username='ana.b' where id=$1`, [A])
  const p = (await db.query<{ full_name: string; username: string; role: string }>('select full_name, username, role::text from public.user_profiles where id=$1', [A])).rows[0]
  assertEquals(p, { full_name: 'Ana', username: 'ana.b', role: 'member' })
})

Deno.test('BL-37: service_role e postgres (Admin/SQL Editor) continuam alterando', async () => {
  const db = await fresh()
  await as(db, { role: 'service_role' }, `update public.user_profiles set role='trainer' where id=$1`, [B])
  assertEquals((await profile(db, B)).role, 'trainer')
  await db.query(`update public.user_profiles set role='member' where id=$1`, [B])
  assertEquals((await profile(db, B)).role, 'member')
})

Deno.test('rollback de ambas remove tudo sem tocar dados', async () => {
  const db = await fresh()
  await db.exec(`drop trigger if exists user_profiles_lock_role on public.user_profiles;
    drop function if exists public.user_profiles_lock_role();
    drop function if exists public.claim_requested_username();`)
  const n = (await db.query<{ n: number }>(`select count(*)::int n from pg_proc where proname in ('claim_requested_username','user_profiles_lock_role')`)).rows[0].n
  assertEquals(n, 0)
  assertEquals((await profile(db, B)).username, 'ocupado')
})
