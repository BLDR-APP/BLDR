-- APLICADA em produção em 2026-12-26 (Garmin Rev 2.2, autorizada pelo proprietário). Antes: proposta GARMIN_046.
-- Aplicação individual (SQL Editor ou
-- `supabase db query --remote=vhxwujoymxkxyiognual --yes -f <este arquivo>`),
-- nunca db push. Pré-requisito do deploy de garmin-auth/garmin-activities
-- (docs/integrations/GARMIN_REMEDIATION_LOG.md §Publicação controlada).
--
-- Idempotente: pode ser reaplicada (IF NOT EXISTS / OR REPLACE / DROP POLICY
-- IF EXISTS). Testada em Postgres isolado (supabase/tests/garmin_046_migration_test.ts).
--
-- Locks: as tabelas novas não bloqueiam nada. Os ALTER TABLE ADD COLUMN
-- (nullable, sem default) em garmin_tokens e wearable_activities pegam
-- ACCESS EXCLUSIVE por milissegundos (só catálogo, sem reescrita). Rodar em
-- horário de pouco uso; `lock_timeout` evita fila atrás de transação longa.
set lock_timeout = '5s';

-- 1. Lease de renovação de token (S1) ----------------------------------------
alter table bldr_club.garmin_tokens
  add column if not exists refresh_lease_id uuid,
  add column if not exists refresh_lease_until timestamptz;

-- 2. Recepção durável do PUSH (D02/D03 §4) -----------------------------------
create table if not exists bldr_club.garmin_push_events (
  id bigint generated always as identity primary key,
  received_at timestamptz not null default now(),
  summary_type text not null,
  garmin_user_id text,
  user_id uuid references auth.users(id) on delete cascade,
  summary_id text,
  logical_key text not null,
  start_time_s bigint,
  duration_s integer,
  content_hash text not null,
  payload jsonb,
  status text not null default 'received'
    check (status in ('received', 'processing', 'processed', 'ignored', 'error', 'dead')),
  outcome text,
  attempts integer not null default 0 check (attempts >= 0),
  last_error text,
  claimed_at timestamptz,
  next_attempt_at timestamptz not null default now(),
  processed_at timestamptz,
  purge_after timestamptz not null default now() + interval '30 days',
  -- Sem conteúdo de usuário desconhecido (minimização; S4).
  constraint garmin_push_events_payload_needs_user check (payload is null or user_id is not null),
  -- Reenvio idêntico (mesmo conteúdo) → conflito → ignorado (idempotência).
  unique (summary_type, logical_key, content_hash)
);
create index if not exists garmin_push_events_due_idx
  on bldr_club.garmin_push_events (next_attempt_at, received_at)
  where status in ('received', 'error');
create index if not exists garmin_push_events_processing_idx
  on bldr_club.garmin_push_events (claimed_at)
  where status = 'processing';
create index if not exists garmin_push_events_user_idx
  on bldr_club.garmin_push_events (user_id, received_at desc);
create index if not exists garmin_push_events_purge_idx
  on bldr_club.garmin_push_events (purge_after);

alter table bldr_club.garmin_push_events enable row level security;
alter table bldr_club.garmin_push_events force row level security;
-- Sem policy: anon/authenticated não leem nem escrevem; só service_role
-- (que ignora RLS) usado pelas Edge Functions.
revoke all on bldr_club.garmin_push_events from public, anon, authenticated;
grant select, insert, update, delete on bldr_club.garmin_push_events to service_role;

-- Claim atômico (S2): elegíveis = received/error vencidos pelo backoff, ou
-- processing com lease vencido (instância morreu). SKIP LOCKED: dois
-- processadores nunca pegam a mesma linha. attempts sobe NO claim, então
-- uma linha que derruba a instância também conta para o limite.
create or replace function bldr_club.garmin_claim_push_events(
  p_limit integer default 50,
  p_max_attempts integer default 5,
  p_lease_seconds integer default 300
)
returns setof bldr_club.garmin_push_events
language sql
security definer
set search_path = pg_catalog, bldr_club
as $$
  with due as (
    select id from bldr_club.garmin_push_events
    where attempts < p_max_attempts
      and (
        (status in ('received', 'error') and next_attempt_at <= now())
        or (status = 'processing' and claimed_at < now() - make_interval(secs => p_lease_seconds))
      )
    order by received_at
    limit greatest(1, least(p_limit, 500))
    for update skip locked
  )
  update bldr_club.garmin_push_events e
     set status = 'processing', claimed_at = now(), attempts = e.attempts + 1
    from due
   where e.id = due.id
  returning e.*;
$$;
revoke all on function bldr_club.garmin_claim_push_events(integer, integer, integer) from public, anon, authenticated;
grant execute on function bldr_club.garmin_claim_push_events(integer, integer, integer) to service_role;

-- Linhas presas: processing com lease vencido e attempts já no limite viram
-- dead (visíveis; nunca somem em silêncio).
create or replace function bldr_club.garmin_mark_stuck_dead(p_max_attempts integer default 5)
returns integer
language sql
security definer
set search_path = pg_catalog, bldr_club
as $$
  with d as (
    update bldr_club.garmin_push_events
       set status = 'dead', last_error = coalesce(last_error, 'stuck'), claimed_at = null
     where status in ('processing', 'error') and attempts >= p_max_attempts
       and (claimed_at is null or claimed_at < now() - interval '5 minutes')
    returning 1
  ) select count(*)::integer from d;
$$;
revoke all on function bldr_club.garmin_mark_stuck_dead(integer) from public, anon, authenticated;
grant execute on function bldr_club.garmin_mark_stuck_dead(integer) to service_role;

-- Retenção (S4): só linhas TERMINADAS e vencidas. received/processing/error
-- nunca são purgadas; dead só depois de 90 dias (revisão manual antes).
create or replace function bldr_club.garmin_purge_push_events()
returns integer
language sql
security definer
set search_path = pg_catalog, bldr_club
as $$
  with d as (
    delete from bldr_club.garmin_push_events
    where (status in ('processed', 'ignored') and purge_after < now())
       or (status = 'dead' and received_at < now() - interval '90 days')
    returning 1
  ) select count(*)::integer from d;
$$;
revoke all on function bldr_club.garmin_purge_push_events() from public, anon, authenticated;
grant execute on function bldr_club.garmin_purge_push_events() to service_role;

-- 3. Resumos de saúde normalizados (D02 §5.1) --------------------------------
create table if not exists public.garmin_health_summaries (
  user_id uuid not null references auth.users(id) on delete cascade,
  summary_type text not null check (summary_type in ('dailies', 'sleeps', 'stressDetails')),
  start_time_s bigint not null,
  start_offset_s integer,
  duration_s integer not null check (duration_s >= 0),
  calendar_date date,
  summary_id text,
  -- Só os campos usados pelo BLDR (minimização), nomes oficiais da Garmin.
  metrics jsonb not null default '{}'::jsonb,
  -- Momento em que a GARMIN entregou a versão aplicada (precedência).
  received_at timestamptz not null default now(),
  primary key (user_id, summary_type, start_time_s)
);
create index if not exists garmin_health_summaries_user_date_idx
  on public.garmin_health_summaries (user_id, summary_type, calendar_date desc);
alter table public.garmin_health_summaries enable row level security;
drop policy if exists "garmin health own select" on public.garmin_health_summaries;
create policy "garmin health own select" on public.garmin_health_summaries
  for select to authenticated using (user_id = auth.uid());
revoke all on public.garmin_health_summaries from public, anon, authenticated;
grant select on public.garmin_health_summaries to authenticated;
grant select, insert, update, delete on public.garmin_health_summaries to service_role;

-- 4. Atividades: colunas opcionais (D03 §6.1). Nullable, sem default: linhas
-- existentes (WHOOP, Apple, Garmin) não mudam; RPCs de confirmação/XP intactas.
alter table public.wearable_activities
  add column if not exists device_name text,
  add column if not exists start_offset_seconds integer,
  add column if not exists average_speed_mps numeric,
  add column if not exists average_pace_min_per_km numeric,
  add column if not exists elevation_gain_m numeric,
  add column if not exists is_manual boolean,
  add column if not exists source_event_at timestamptz;

reset lock_timeout;

-- Verificações pós-migration (somente leitura):
-- select to_regclass('bldr_club.garmin_push_events'), to_regclass('public.garmin_health_summaries');
-- select has_table_privilege('authenticated','bldr_club.garmin_push_events','select');   -- false
-- select has_table_privilege('anon','public.garmin_health_summaries','select');          -- false
-- select has_function_privilege('authenticated','bldr_club.garmin_claim_push_events(integer,integer,integer)','execute'); -- false
-- select count(*) from information_schema.columns where table_schema='bldr_club'
--   and table_name='garmin_tokens' and column_name like 'refresh_lease_%';               -- 2
-- select count(*) from public.wearable_activities;                                        -- igual ao de antes
--
-- ROLLBACK (Rev 2.2: nunca apaga dados em silêncio). Antes: endpoints do
-- portal em On Hold e versões anteriores das funções publicadas.
-- 1) Conferir o que existe:
--    select status, count(*) from bldr_club.garmin_push_events group by 1;
--    select count(*) from public.garmin_health_summaries;
-- 2) Desativar sem apagar (preserva tudo o que foi recebido):
--    revoke all on public.garmin_health_summaries from authenticated;
--    alter table bldr_club.garmin_push_events rename to garmin_push_events_rollback_046;
--    alter table public.garmin_health_summaries rename to garmin_health_summaries_rollback_046;
--    drop function if exists bldr_club.garmin_claim_push_events(integer, integer, integer);
--    drop function if exists bldr_club.garmin_mark_stuck_dead(integer);
--    drop function if exists bldr_club.garmin_purge_push_events();
-- 3) As colunas novas de garmin_tokens/wearable_activities ficam (nullable,
--    inofensivas para o código anterior). Exclusão definitiva das tabelas
--    renomeadas só com autorização explícita, depois de exportar/avaliar.
