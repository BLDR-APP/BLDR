-- Garmin → BAE → HAVOK interno — finalidade de consentimento PRÓPRIA.
-- NÃO APLICADA: aplicar individualmente só com autorização
-- (`supabase db query --remote=vhxwujoymxkxyiognual --yes -f <este arquivo>`).
--
-- 'havok_internal_analytics' = cálculo determinístico pelo BLDR Analytics
-- Engine e exibição no app, sem envio a fornecedor de IA. É uma linha
-- separada de 'havok_personalized_inference' (IA externa): um consentimento
-- não implica o outro. Mesma RLS (só o dono lê/grava/revoga).
-- Reversível: voltar o check ao valor único (linhas internas devem ser
-- apagadas antes).

set lock_timeout = '5s';

alter table public.wearable_ai_consents
  drop constraint if exists wearable_ai_consents_purpose_check;
alter table public.wearable_ai_consents
  add constraint wearable_ai_consents_purpose_check
  check (purpose in ('havok_personalized_inference', 'havok_internal_analytics'));
