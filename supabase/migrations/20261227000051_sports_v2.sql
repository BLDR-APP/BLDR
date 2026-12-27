-- Frente Esportes V2 (E2, E5, E7, E8, E9) — 2026-12-27
--
-- Não destrutiva e idempotente: só ADD COLUMN com default, CREATE TABLE IF
-- NOT EXISTS, índices e policies. Nenhum dado existente é alterado.
--
-- Achados que motivam a migration (produção, leitura):
--   * bldr_club.match_sessions NÃO existia: o Match Tracker gravava em uma
--     tabela inexistente (insert sem await → falha silenciosa).
--   * bldr_club.user_activities não tinha activity_type (a leitura
--     `activitiesBetween` pedia a coluna e falhava).
--   * user_activities só tinha policies de SELECT e INSERT; a exclusão de
--     corrida existente no app não tinha policy.
--
-- Rollback (manual, só se nenhum build publicado depender):
--   drop table if exists bldr_club.route_favorites, bldr_club.sport_schedule,
--     bldr_club.round_sessions;                  -- tabelas novas
--   -- match_sessions: manter (dados de usuários a partir daqui).
--   alter table bldr_club.user_activities drop column if exists activity_type;
--   drop policy if exists user_activities_delete_own on bldr_club.user_activities;

-- ── E8: modalidade das atividades GPS ────────────────────────────────────
alter table bldr_club.user_activities
  add column if not exists activity_type text not null default 'run';

do $$ begin
  alter table bldr_club.user_activities
    add constraint user_activities_activity_type_chk
    check (activity_type in ('run', 'walk', 'ride'));
exception when duplicate_object then null; end $$;

create index if not exists user_activities_user_created_idx
  on bldr_club.user_activities (user_id, created_at desc);

drop policy if exists user_activities_delete_own on bldr_club.user_activities;
create policy user_activities_delete_own on bldr_club.user_activities
  for delete to authenticated using (auth.uid() = user_id);

-- ── E2: partidas (Match Tracker) ─────────────────────────────────────────
create table if not exists bldr_club.match_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  modality text not null check (char_length(modality) between 1 and 40),
  result text not null check (result in ('win', 'loss', 'draw')),
  sets jsonb not null default '[]'::jsonb check (jsonb_typeof(sets) = 'array'),
  intensity smallint check (intensity between 1 and 10),
  duration_sec integer check (duration_sec between 0 and 86400),
  played_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);
create index if not exists match_sessions_user_played_idx
  on bldr_club.match_sessions (user_id, played_at desc);

-- ── E2/E5: sessões do Round Timer (antes só locais) ──────────────────────
create table if not exists bldr_club.round_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  -- Idempotência: o app gera um id por sessão; reenvio não duplica.
  client_id text not null check (char_length(client_id) between 8 and 64),
  modality text not null check (char_length(modality) between 1 and 40),
  rounds_planned smallint not null check (rounds_planned between 1 and 99),
  rounds_completed smallint not null check (rounds_completed between 0 and 99),
  round_sec integer not null check (round_sec between 1 and 3600),
  rest_sec integer not null check (rest_sec between 0 and 3600),
  work_sec integer not null check (work_sec between 0 and 86400),
  total_sec integer not null check (total_sec between 0 and 86400),
  played_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (user_id, client_id)
);
create index if not exists round_sessions_user_played_idx
  on bldr_club.round_sessions (user_id, played_at desc);

-- ── E7: agenda esportiva ─────────────────────────────────────────────────
create table if not exists bldr_club.sport_schedule (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('run', 'walk', 'ride', 'rounds', 'match')),
  title text check (title is null or char_length(title) <= 80),
  scheduled_at timestamptz not null,
  duration_min smallint check (duration_min between 5 and 600),
  notes text check (notes is null or char_length(notes) <= 280),
  status text not null default 'planned'
    check (status in ('planned', 'done', 'skipped')),
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists sport_schedule_user_when_idx
  on bldr_club.sport_schedule (user_id, scheduled_at);

-- ── E9: rotas favoritas (referência à atividade; sem duplicar rota) ──────
create table if not exists bldr_club.route_favorites (
  user_id uuid not null references auth.users (id) on delete cascade,
  activity_id uuid not null references bldr_club.user_activities (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, activity_id)
);

-- ── RLS: cada usuário só vê e altera as próprias linhas ──────────────────
alter table bldr_club.match_sessions enable row level security;
alter table bldr_club.round_sessions enable row level security;
alter table bldr_club.sport_schedule enable row level security;
alter table bldr_club.route_favorites enable row level security;

drop policy if exists match_sessions_own on bldr_club.match_sessions;
create policy match_sessions_own on bldr_club.match_sessions
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists round_sessions_own on bldr_club.round_sessions;
create policy round_sessions_own on bldr_club.round_sessions
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists sport_schedule_own on bldr_club.sport_schedule;
create policy sport_schedule_own on bldr_club.sport_schedule
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Favoritar só uma atividade própria.
drop policy if exists route_favorites_own on bldr_club.route_favorites;
create policy route_favorites_own on bldr_club.route_favorites
  for all to authenticated
  using (auth.uid() = user_id)
  with check (
    auth.uid() = user_id and exists (
      select 1 from bldr_club.user_activities a
      where a.id = activity_id and a.user_id = auth.uid()
    )
  );

revoke all on bldr_club.match_sessions, bldr_club.round_sessions,
  bldr_club.sport_schedule, bldr_club.route_favorites from anon;
grant select, insert, update, delete on bldr_club.match_sessions,
  bldr_club.round_sessions, bldr_club.sport_schedule to authenticated;
grant select, insert, delete on bldr_club.route_favorites to authenticated;
grant all on bldr_club.match_sessions, bldr_club.round_sessions,
  bldr_club.sport_schedule, bldr_club.route_favorites to service_role;

-- updated_at da agenda
create or replace function bldr_club.touch_sport_schedule()
returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists sport_schedule_touch on bldr_club.sport_schedule;
create trigger sport_schedule_touch before update on bldr_club.sport_schedule
  for each row execute function bldr_club.touch_sport_schedule();
