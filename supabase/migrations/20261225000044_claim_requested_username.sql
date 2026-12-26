-- C1 (Auth V2 — Final Remediation) — username opcional do cadastro.
--
-- STATUS: NÃO APLICADA. Aplicar só com autorização do responsável, pelo
-- SQL Editor (ou `supabase db query --remote=vhxwujoymxkxyiognual --yes -f`).
-- Sem ela o app usa o caminho equivalente pelo cliente (RLS + UNIQUE).
--
-- O que faz: aplica no perfil do PRÓPRIO usuário o username pedido no
-- cadastro (metadado `requested_username`, lido do JWT da sessão — dado
-- controlado pelo cliente, tratado como NÃO confiável):
--   * formato validado no servidor: ^[a-z0-9._]{3,30}$;
--   * nunca sobrescreve username existente (WHERE username IS NULL);
--   * unicidade pela constraint UNIQUE existente (unique_violation → taken);
--   * sem perfil ainda (nasce no onboarding) → 'pending' (nada se perde);
--   * idempotente: chamar de novo devolve already_set/pending.
-- Não altera tabelas, políticas, dados de outros usuários nem auth.users.
--
-- Rollback: drop function public.claim_requested_username();

create or replace function public.claim_requested_username()
returns text
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_uid uuid := auth.uid();
  v_req text := lower(trim(coalesce(auth.jwt() -> 'user_metadata' ->> 'requested_username', '')));
  v_current text;
  v_found boolean;
begin
  if v_uid is null then
    return 'none';
  end if;
  if v_req = '' then
    return 'none';
  end if;
  if v_req !~ '^[a-z0-9._]{3,30}$' then
    return 'invalid';
  end if;

  select username, true into v_current, v_found
    from public.user_profiles where id = v_uid;
  if not coalesce(v_found, false) then
    return 'pending';
  end if;
  if v_current is not null and v_current <> '' then
    return 'already_set';
  end if;

  begin
    update public.user_profiles
       set username = v_req, updated_at = now()
     where id = v_uid and (username is null or username = '');
  exception when unique_violation then
    return 'taken';
  end;
  return case when found then 'applied' else 'already_set' end;
end;
$$;

revoke all on function public.claim_requested_username() from public, anon;
grant execute on function public.claim_requested_username() to authenticated;
