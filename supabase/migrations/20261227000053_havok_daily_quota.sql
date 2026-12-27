-- HAVOK v2 — contador diário do plano grátis (3 mensagens/dia).
-- havok_messages tem política ALL para o dono (o usuário pode apagar o
-- histórico), então o limite não pode depender dela. Este contador só é
-- escrito pelo servidor (service_role, via função), e o usuário só lê o seu.
-- Chat e foto de refeição (Nutrição) somam no mesmo total.
-- A view legada bldr_club.havok_daily_usage (message_count, builds antigos)
-- continua intacta.
-- Aplicar individualmente (SQL Editor / supabase db query --remote). Aditivo.

create table if not exists bldr_club.havok_daily_quota (
  user_id uuid not null references auth.users(id) on delete cascade,
  usage_date date not null,
  messages integer not null default 0 check (messages >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, usage_date)
);

alter table bldr_club.havok_daily_quota enable row level security;

drop policy if exists havok_daily_quota_read_own on bldr_club.havok_daily_quota;
create policy havok_daily_quota_read_own on bldr_club.havok_daily_quota
  for select to authenticated using (user_id = auth.uid());

grant select on bldr_club.havok_daily_quota to authenticated;
grant all on bldr_club.havok_daily_quota to service_role;

-- Incremento atômico; devolve o total do dia após somar.
create or replace function bldr_club.havok_usage_increment(p_user_id uuid, p_day date)
returns integer
language sql
security definer
set search_path = bldr_club, pg_temp
as $$
  insert into bldr_club.havok_daily_quota as u (user_id, usage_date, messages)
  values (p_user_id, p_day, 1)
  on conflict (user_id, usage_date)
  do update set messages = u.messages + 1, updated_at = now()
  returning u.messages;
$$;

revoke all on function bldr_club.havok_usage_increment(uuid, date) from public, anon, authenticated;
grant execute on function bldr_club.havok_usage_increment(uuid, date) to service_role;

-- Rollback:
-- drop function if exists bldr_club.havok_usage_increment(uuid, date);
-- drop table if exists bldr_club.havok_daily_quota;
