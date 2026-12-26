// Testes isolados (PGlite) da BL-39 — sem tocar produção.
// 1) Exclusão de template com UM DELETE: o CASCADE apaga os exercícios sob RLS
//    (correção C1.2) e o SET NULL preserva histórico e anula o plano.
// 2) Proposta docs/workouts/proposals/BL39_club_template_fk.sql (C1.1).
// Rodar: deno test -A supabase/tests/bl39_workout_integrity_test.ts
import { PGlite } from 'npm:@electric-sql/pglite@0.2.17'
import { assertEquals, assertRejects } from 'https://deno.land/std@0.224.0/assert/mod.ts'

const proposal = await Deno.readTextFile(
  new URL('../../docs/workouts/proposals/BL39_club_template_fk.sql', import.meta.url))

const A = '00000000-0000-0000-0000-00000000000a'
const B = '00000000-0000-0000-0000-00000000000b'
const T1 = '10000000-0000-0000-0000-000000000001'
const C1 = '20000000-0000-0000-0000-000000000001'

const schema = `
  create role authenticated nologin;
  create schema auth;
  create function auth.uid() returns uuid language sql stable as
    $$ select nullif(current_setting('request.jwt.claims', true)::jsonb->>'sub','')::uuid $$;
  grant usage on schema auth, public to authenticated;
  grant execute on all functions in schema auth to authenticated;
  create table public.workout_templates (id uuid primary key, user_id uuid, name text);
  create table public.workout_template_exercises (id serial primary key,
    workout_template_id uuid references public.workout_templates(id) on delete cascade);
  create table public.user_workouts (id serial primary key, user_id uuid, name text,
    workout_template_id uuid references public.workout_templates(id) on delete set null);
  create table public.club_workout_templates (id uuid primary key, created_by uuid, is_public bool default false, name text);
  create table public.weekly_plan_days (user_id uuid, dia_semana int, tipo text,
    template_id uuid references public.workout_templates(id) on delete set null,
    club_template_id text, template_name text, source text, primary key (user_id, dia_semana));
  create table public.weekly_plan_overrides (user_id uuid, week_start date, dia_semana int, tipo text,
    template_id uuid references public.workout_templates(id) on delete set null,
    club_template_id text, template_name text, source text, primary key (user_id, week_start, dia_semana));
  alter table public.workout_templates enable row level security;
  alter table public.workout_template_exercises enable row level security;
  alter table public.weekly_plan_days enable row level security;
  alter table public.club_workout_templates enable row level security;
  create policy own on public.workout_templates for all to authenticated using (user_id = auth.uid());
  create policy own_ex on public.workout_template_exercises for all to authenticated
    using (exists (select 1 from public.workout_templates t where t.id = workout_template_id and t.user_id = auth.uid()));
  create policy own_plan on public.weekly_plan_days for all to authenticated using (user_id = auth.uid());
  create policy del_club on public.club_workout_templates for delete to authenticated using (created_by = auth.uid());
  create policy sel_club on public.club_workout_templates for select to authenticated using (created_by = auth.uid() or is_public);
  grant all on all tables in schema public to authenticated;
  insert into public.workout_templates values ('${T1}', '${A}', 'Teste 2');
  insert into public.workout_template_exercises(workout_template_id) values ('${T1}'), ('${T1}');
  insert into public.user_workouts(user_id, name, workout_template_id) values ('${A}', 'Teste 2', '${T1}');
  insert into public.club_workout_templates values ('${C1}', '${A}', false, 'Club A');
  insert into public.weekly_plan_days values
    ('${A}', 5, 'treino', '${T1}', null, 'Teste 2', 'user'),
    ('${A}', 6, 'treino', null, '${C1}', 'Club A', 'club');
`

async function db() {
  const pg = new PGlite()
  await pg.exec(schema)
  return pg
}
async function as(pg: PGlite, uid: string, sql: string) {
  await pg.exec(`set role authenticated; select set_config('request.jwt.claims', '{"sub":"${uid}"}', false);`)
  try { return await pg.query(sql) } finally { await pg.exec('reset role;') }
}
const one = async (pg: PGlite, sql: string) => (await pg.query(sql)).rows[0] as Record<string, unknown>

Deno.test('C1.2: um DELETE do template apaga exercícios (CASCADE sob RLS), preserva histórico e anula o plano', async () => {
  const pg = await db()
  await as(pg, A, `delete from public.workout_templates where id = '${T1}'`)
  assertEquals((await one(pg, 'select count(*)::int n from public.workout_template_exercises')).n, 0)
  const h = await one(pg, 'select name, workout_template_id from public.user_workouts')
  assertEquals(h.name, 'Teste 2')
  assertEquals(h.workout_template_id, null)
  const d = await one(pg, 'select tipo, template_id, template_name from public.weekly_plan_days where dia_semana = 5')
  assertEquals([d.tipo, d.template_id, d.template_name], ['treino', null, 'Teste 2'])
})

Deno.test('C1.2: outro usuário não exclui nem o template nem os exercícios', async () => {
  const pg = await db()
  await as(pg, B, `delete from public.workout_templates where id = '${T1}'`)
  assertEquals((await one(pg, 'select count(*)::int n from public.workout_template_exercises')).n, 2)
})

Deno.test('C1.1 proposta: FK do club_template_id anula o plano na exclusão', async () => {
  const pg = await db()
  await pg.exec(proposal)
  await as(pg, A, `delete from public.club_workout_templates where id = '${C1}'`)
  const d = await one(pg, 'select club_template_id, template_name from public.weekly_plan_days where dia_semana = 6')
  assertEquals([d.club_template_id, d.template_name], [null, 'Club A'])
})

Deno.test('C1.1 proposta: aborta (sem alterar nada) se houver ID morto', async () => {
  const pg = await db()
  await pg.exec(`insert into public.weekly_plan_days values ('${B}', 1, 'treino', null, '${B}', 'Morto', 'club')`)
  await assertRejects(() => pg.exec(proposal))
  await pg.exec('rollback')
  const t = await one(pg, `select data_type from information_schema.columns where table_name='weekly_plan_days' and column_name='club_template_id'`)
  assertEquals(t.data_type, 'text')
})

Deno.test('C1.1 rollback volta ao estado anterior', async () => {
  const pg = await db()
  await pg.exec(proposal)
  const rb = proposal.split('-- ROLLBACK:')[1].split('\n').map((l) => l.replace(/^-- ?/, '')).join('\n')
  await pg.exec(rb)
  const t = await one(pg, `select data_type from information_schema.columns where table_name='weekly_plan_days' and column_name='club_template_id'`)
  assertEquals(t.data_type, 'text')
  assertEquals((await one(pg, `select count(*)::int n from pg_constraint where conname like '%club_template_id_fkey'`)).n, 0)
})
