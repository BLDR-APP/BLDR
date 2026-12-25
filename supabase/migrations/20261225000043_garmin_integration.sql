-- Profile V2 / P5 — infraestrutura Garmin (Connect Developer Program).
-- Substitui a proposta 20260829000017 (nunca aplicada): mesma tabela
-- bldr_club.garmin_tokens, mais o estado PKCE e o status para o app.
-- Aplicação individual (SQL Editor ou `supabase db query -f`). Nunca db push.
--
-- Protocolo (OAuth2 PKCE Specification, Garmin, consultado em 25/12/2026):
--   authorize  GET  https://connect.garmin.com/oauth2Confirm (S256)
--   token      POST https://diauth.garmin.com/di-oauth2-service/oauth/token
--   user id    GET  https://apis.garmin.com/wellness-api/rest/user/id
--   permissões GET  https://apis.garmin.com/wellness-api/rest/user/permissions
--   desconexão DELETE https://apis.garmin.com/wellness-api/rest/user/registration
--
-- Depende de: public.wearable_activities (provider 'garmin' já permitido) e
-- public.wearable_webhook_events (20260829000018, presentes em produção).

create table if not exists bldr_club.garmin_tokens (
  user_id uuid primary key references auth.users(id) on delete cascade,
  access_token text not null,
  refresh_token text,
  expires_at timestamptz,
  refresh_expires_at timestamptz,
  garmin_user_id text,
  scopes text[] not null default '{}',
  permissions text[] not null default '{}',
  status text not null default 'connected'
    check (status in ('connected', 'reauth_required')),
  connected_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
-- Compatível com a proposta 017 caso tenha sido criada parcialmente.
alter table bldr_club.garmin_tokens
  add column if not exists refresh_expires_at timestamptz,
  add column if not exists permissions text[] not null default '{}',
  add column if not exists status text not null default 'connected';

create unique index if not exists garmin_tokens_garmin_user_idx
  on bldr_club.garmin_tokens (garmin_user_id) where garmin_user_id is not null;

alter table bldr_club.garmin_tokens enable row level security;
-- Sem policies: só Edge Functions (service_role). Tokens nunca vão ao app.
revoke all on bldr_club.garmin_tokens from public, anon, authenticated;
grant all on bldr_club.garmin_tokens to service_role;

-- Estado PKCE de curta duração (code_verifier nunca sai do servidor).
create table if not exists bldr_club.garmin_oauth_states (
  state text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  code_verifier text not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '10 minutes'
);
alter table bldr_club.garmin_oauth_states enable row level security;
revoke all on bldr_club.garmin_oauth_states from public, anon, authenticated;
grant all on bldr_club.garmin_oauth_states to service_role;

-- Status para o app (sem tokens).
create or replace function public.garmin_connection_status()
returns table (connected boolean, status text, permissions text[],
               connected_at timestamptz)
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select true, t.status, t.permissions, t.connected_at
  from bldr_club.garmin_tokens t
  where t.user_id = auth.uid();
$$;
revoke all on function public.garmin_connection_status() from public, anon;
grant execute on function public.garmin_connection_status() to authenticated;

-- Verificações (somente leitura):
-- select to_regclass('bldr_club.garmin_tokens'), to_regclass('bldr_club.garmin_oauth_states');
-- select has_table_privilege('authenticated','bldr_club.garmin_tokens','select'); -- false

-- Rollback (apaga conexões Garmin; executar só antes do go-live ou após
-- chamar a desconexão de cada usuário):
-- drop function if exists public.garmin_connection_status();
-- drop table if exists bldr_club.garmin_oauth_states;
-- drop table if exists bldr_club.garmin_tokens;
