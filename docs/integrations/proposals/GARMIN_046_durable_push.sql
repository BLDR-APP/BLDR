-- PROPOSTA — NÃO APLICADA. Garmin Rev 2.1 (R2/R3). Aplicação individual
-- (SQL Editor ou `supabase db query --remote=<ref> --yes -f`), nunca db push.
-- Pré-requisito do deploy do novo `garmin-activities` (ver
-- docs/integrations/GARMIN_REMEDIATION_LOG.md §Plano de publicação).
--
-- 1. bldr_club.garmin_push_events — recepção DURÁVEL do PUSH (D02/D03 §4):
--    a função grava aqui ANTES de responder 200; o processamento lê daqui.
--    Retenção: 30 dias (purge_after); payload só para tipos em escopo.
-- 2. public.garmin_health_summaries — resumos de saúde normalizados
--    (dailies, sleeps, stressDetails), substituição por início+duração
--    (D02 §5.1). Leitura pelo próprio usuário (card da Home).
-- 3. public.wearable_activities — colunas opcionais da Activity API
--    (D03 §6.1): modelo do dispositivo (atribuição D09), offset, pace,
--    velocidade, elevação, manual. Todas nullable: WHOOP não muda.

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
    check (status in ('received', 'processed', 'ignored', 'error')),
  outcome text,
  attempts integer not null default 0,
  last_error text,
  processed_at timestamptz,
  purge_after timestamptz not null default now() + interval '30 days',
  -- Reenvio idêntico da Garmin (mesmo conteúdo) → conflito → ignorado.
  -- Versão atualizada (conteúdo diferente) → nova linha; o processamento
  -- aplica a precedência oficial.
  unique (summary_type, logical_key, content_hash)
);
create index if not exists garmin_push_events_pending_idx
  on bldr_club.garmin_push_events (received_at)
  where status in ('received', 'error');
create index if not exists garmin_push_events_user_idx
  on bldr_club.garmin_push_events (user_id, received_at desc);
alter table bldr_club.garmin_push_events enable row level security;
revoke all on bldr_club.garmin_push_events from public, anon, authenticated;
grant all on bldr_club.garmin_push_events to service_role;

create or replace function bldr_club.garmin_purge_push_events()
returns integer
language sql
security definer
set search_path = pg_catalog, bldr_club
as $$
  with d as (
    delete from bldr_club.garmin_push_events
    where purge_after < now() and status <> 'received'
    returning 1
  ) select count(*)::integer from d;
$$;
revoke all on function bldr_club.garmin_purge_push_events() from public, anon, authenticated;
grant execute on function bldr_club.garmin_purge_push_events() to service_role;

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
  received_at timestamptz not null default now(),
  primary key (user_id, summary_type, start_time_s)
);
create index if not exists garmin_health_summaries_user_date_idx
  on public.garmin_health_summaries (user_id, summary_type, calendar_date desc);
alter table public.garmin_health_summaries enable row level security;
drop policy if exists "garmin health own select" on public.garmin_health_summaries;
create policy "garmin health own select" on public.garmin_health_summaries
  for select to authenticated using (user_id = auth.uid());
revoke all on public.garmin_health_summaries from public, anon;
grant select on public.garmin_health_summaries to authenticated;
grant all on public.garmin_health_summaries to service_role;

alter table public.wearable_activities
  add column if not exists device_name text,
  add column if not exists start_offset_seconds integer,
  add column if not exists average_speed_mps numeric,
  add column if not exists average_pace_min_per_km numeric,
  add column if not exists elevation_gain_m numeric,
  add column if not exists is_manual boolean;

-- Verificações (somente leitura):
-- select to_regclass('bldr_club.garmin_push_events'), to_regclass('public.garmin_health_summaries');
-- select has_table_privilege('authenticated','bldr_club.garmin_push_events','select'); -- false
--
-- Rollback (perde eventos ainda não processados — só antes de reabilitar os
-- endpoints no portal, ou com os endpoints em On Hold):
-- alter table public.wearable_activities drop column if exists device_name,
--   drop column if exists start_offset_seconds, drop column if exists average_speed_mps,
--   drop column if exists average_pace_min_per_km, drop column if exists elevation_gain_m,
--   drop column if exists is_manual;
-- drop table if exists public.garmin_health_summaries;
-- drop function if exists bldr_club.garmin_purge_push_events();
-- drop table if exists bldr_club.garmin_push_events;
