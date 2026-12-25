-- Profile & Settings V2 (P4): preferências de notificação por categoria.
-- Revisão 2 (estabilização da Rodada 1). Nunca aplicada em produção.
-- APLICAÇÃO MANUAL pelo responsável (dev = prod). Não aplicar automaticamente.
--
-- Modelo:
--   * O controle geral continua sendo user_profiles.notifications_enabled
--     (+ fcm_token). Desligado, suspende todas as notificações OPCIONAIS.
--   * Esta tabela guarda as 6 categorias. Elas não são apagadas quando o geral
--     é desligado; ao religar, valem de novo como estavam.
--   * Sem linha = todas as categorias ligadas (comportamento atual).
--   * Transacionais/segurança (Live Activity, auth, segurança da conta) não
--     passam por aqui.
--
-- Não altera tabelas existentes, triggers, crons nem a policy
-- "Permitir Leitura CRM". Não usa nenhuma credencial.
--
-- Rollback: ver o fim do arquivo. Não apagar a tabela depois que houver
-- preferências reais.

create table if not exists public.notification_preferences (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  workout    boolean not null default true,  -- Lembretes de treino
  rest       boolean not null default true,  -- Descanso e timers
  progress   boolean not null default true,  -- Progresso e conquistas
  community  boolean not null default true,  -- Comunidade
  hydration  boolean not null default true,  -- Lembretes de hidratação
  havok      boolean not null default true,  -- HAVOK
  updated_at timestamptz not null default now()
);

alter table public.notification_preferences enable row level security;

drop policy if exists notification_preferences_select_own on public.notification_preferences;
create policy notification_preferences_select_own
  on public.notification_preferences for select to authenticated
  using (user_id = auth.uid());

drop policy if exists notification_preferences_insert_own on public.notification_preferences;
create policy notification_preferences_insert_own
  on public.notification_preferences for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists notification_preferences_update_own on public.notification_preferences;
create policy notification_preferences_update_own
  on public.notification_preferences for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Sem policy de DELETE: o cliente nunca apaga (cascade cuida da exclusão de conta).

revoke all on public.notification_preferences from public, anon, authenticated;
grant select, insert, update on public.notification_preferences to authenticated;
-- service_role já ignora RLS; mantém só o necessário para os emissores.
grant select on public.notification_preferences to service_role;

-- updated_at mantido pelo banco (o cliente não precisa enviar).
create or replace function public.notification_preferences_touch()
returns trigger
language plpgsql
set search_path = pg_catalog, public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

revoke all on function public.notification_preferences_touch() from public, anon, authenticated;

drop trigger if exists notification_preferences_touch on public.notification_preferences;
create trigger notification_preferences_touch
  before update on public.notification_preferences
  for each row execute function public.notification_preferences_touch();

-- Para emissores em SQL (crons/triggers futuros). Edge Functions usam a
-- tabela diretamente com service_role.
create or replace function public.notification_allowed(p_user uuid, p_category text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select coalesce((select up.notifications_enabled from public.user_profiles up
                   where up.id = p_user), false)
     and coalesce((
       select case p_category
                when 'workout'   then np.workout
                when 'rest'      then np.rest
                when 'progress'  then np.progress
                when 'community' then np.community
                when 'hydration' then np.hydration
                when 'havok'     then np.havok
              end
       from public.notification_preferences np where np.user_id = p_user
     ), true)
     -- Categoria desconhecida nunca vira comunicação essencial: não envia.
     and p_category in ('workout', 'rest', 'progress', 'community', 'hydration', 'havok');
$$;

revoke all on function public.notification_allowed(uuid, text) from public, anon, authenticated;
grant execute on function public.notification_allowed(uuid, text) to service_role;

-- Validação:
--   select count(*) from public.notification_preferences;            -- 0 logo após aplicar
--   select public.notification_allowed('<uid>', 'workout');          -- = notifications_enabled
--   select public.notification_allowed('<uid>', 'qualquer');         -- false
--   select has_table_privilege('anon', 'public.notification_preferences', 'select');      -- false
--   select has_table_privilege('authenticated', 'public.notification_preferences', 'delete'); -- false
--   select has_table_privilege('authenticated', 'public.notification_preferences', 'truncate'); -- false
--   select has_function_privilege('authenticated', 'public.notification_allowed(uuid,text)', 'execute'); -- false
--   -- updated_at: update public.notification_preferences set rest = rest where user_id = '<uid>';
--   --             o valor de updated_at muda.
--   -- como usuário autenticado (app): upsert da própria linha funciona,
--   -- e select de outra linha retorna vazio.
--
-- Rollback que preserva dados (padrão):
--   1. Voltar as Edge Functions para a versão anterior (o app continua
--      funcionando: sem tabela ele mostra as categorias como indisponíveis).
--   2. drop function if exists public.notification_allowed(uuid, text);
--   3. Manter a tabela. Se for preciso tirá-la do caminho do app:
--        alter table public.notification_preferences
--          rename to notification_preferences_backup_<aaaammdd>;
--        revoke all on public.notification_preferences_backup_<aaaammdd>
--          from authenticated;
--   Só apagar a tabela (drop table) antes de existir qualquer linha
--   (select count(*) = 0).

