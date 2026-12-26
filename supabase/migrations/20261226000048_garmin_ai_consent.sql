-- Garmin Rev 2.5 — consentimento específico para IA + reprocessamento dos
-- eventos REAIS guardados como `stored_raw` enquanto a normalização estava
-- desligada. Aplicar individualmente (SQL Editor / `supabase db query`).
--
-- Developer Agreement FRM-0952 Rev.H §15.10: consentimento EXPLÍCITO antes de
-- qualquer processamento por IA e revogação fácil a qualquer momento.
-- Conectar a Garmin NÃO é consentimento para IA (linha separada, por usuário,
-- provedor e finalidade). O HAVOK só lê dados Garmin com `revoked_at is null`.

set lock_timeout = '5s';

-- 1. Consentimento de IA por provedor de wearable ------------------------------
create table if not exists public.wearable_ai_consents (
  user_id uuid not null references auth.users(id) on delete cascade,
  provider text not null check (provider in ('garmin')),
  purpose text not null default 'havok_personalized_inference'
    check (purpose in ('havok_personalized_inference')),
  -- Versão do texto aceito (Política de Privacidade / AI Transparency Statement).
  policy_version text not null check (length(policy_version) between 1 and 40),
  granted_at timestamptz not null default now(),
  revoked_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (user_id, provider, purpose)
);
alter table public.wearable_ai_consents enable row level security;
alter table public.wearable_ai_consents force row level security;

drop policy if exists "ai consent own select" on public.wearable_ai_consents;
create policy "ai consent own select" on public.wearable_ai_consents
  for select to authenticated using (user_id = auth.uid());
drop policy if exists "ai consent own insert" on public.wearable_ai_consents;
create policy "ai consent own insert" on public.wearable_ai_consents
  for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "ai consent own update" on public.wearable_ai_consents;
create policy "ai consent own update" on public.wearable_ai_consents
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

revoke all on public.wearable_ai_consents from public, anon, authenticated;
grant select, insert, update on public.wearable_ai_consents to authenticated;
grant select, insert, update, delete on public.wearable_ai_consents to service_role;

-- 2. Reprocessar entregas REAIS guardadas sem normalizar -----------------------
-- Simulados (simulated = true, os 12 do Data Generator) ficam como estão:
-- processRow os devolve como `simulated` e nunca os normaliza.
update bldr_club.garmin_push_events
   set status = 'received', outcome = null, attempts = 0, last_error = null,
       next_attempt_at = now(), claimed_at = null
 where status = 'processed' and outcome = 'stored_raw'
   and simulated = false and payload is not null;

reset lock_timeout;

-- Verificações (somente leitura):
-- select to_regclass('public.wearable_ai_consents');
-- select has_table_privilege('anon','public.wearable_ai_consents','select');      -- false
-- select count(*) filter (where simulated) from bldr_club.garmin_push_events;     -- 12
-- select status, outcome, count(*) from bldr_club.garmin_push_events group by 1,2;
--
-- ROLLBACK: o consentimento só é lido pelo HAVOK (fail-closed sem a tabela).
--   revoke all on public.wearable_ai_consents from authenticated;
--   (não apagar: é registro da escolha do titular).
