-- BL-37 — Contenção de integridade de user_profiles.role (autorizada em 26/12/2026).
--
-- STATUS: APLICADA em produção em 26/12/2026 (db query --yes -f, individual).
--
-- Achado (auditoria read-only de 25/12/2026, produção vhxwujoymxkxyiognual):
--   * `authenticated` tem UPDATE/INSERT na coluna public.user_profiles.role e
--     as policies "user can update own profile" / "users_manage_own_user_profiles"
--     liberam a própria linha → qualquer usuário pode gravar o próprio `role`.
--   * Nenhum consumidor concede privilégio por `user_profiles.role` hoje
--     (policies, funções, views, Edge Functions e app verificados) → não
--     explorável hoje; integridade comprometida para consumidores futuros.
--   * `handle_new_user` (que lia `role` do metadata) NÃO existe em produção
--     e auth.users não tem triggers. Nunca reaplicar as migrations
--     20250816004909/20250817033341.
--
-- Contenção: o banco ignora mudanças de `role` vindas de clientes
-- (anon/authenticated); só service_role/postgres alteram. Não muda nenhuma
-- linha existente (todas 'member'), nem policies, nem a "Permitir Leitura CRM".
--
-- Impacto: onboarding (upsert sem `role`), perfil, comunidade e Admin com
-- service_role seguem iguais. Um cliente que enviar `role` terá o valor
-- ignorado (sem erro).
--
-- Rollback:
--   drop trigger if exists user_profiles_lock_role on public.user_profiles;
--   drop function if exists public.user_profiles_lock_role();

create or replace function public.user_profiles_lock_role()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    if tg_op = 'INSERT' then
      new.role := 'member';
    elsif new.role is distinct from old.role then
      new.role := old.role;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists user_profiles_lock_role on public.user_profiles;
create trigger user_profiles_lock_role
  before insert or update of role on public.user_profiles
  for each row execute function public.user_profiles_lock_role();
