-- Garmin Rev 2.5.1 — marca respostas do HAVOK geradas com dados Garmin.
-- Aplicar individualmente ANTES do deploy de gerar-resposta-havok que grava
-- e lê `garmin_derived` (sem a coluna, a leitura do histórico falharia).
--
-- Uso (gerar-resposta-havok/analytics/garmin.ts):
-- - só volta ao modelo em turno com o AI Compliance Gate liberado
--   (consentimento ativo); após revogação, fica fora do contexto;
-- - nunca entra em havok_thread_summaries (reenviado em todo turno);
-- - continua visível ao usuário (histórico próprio) e sai na exclusão da
--   conta (cascata de auth.users → havok_threads → havok_messages).
-- Nunca usado para treinamento/avaliação de modelos (FRM-0952 §15.11).
set lock_timeout = '5s';
alter table bldr_club.havok_messages
  add column if not exists garmin_derived boolean not null default false;
reset lock_timeout;

-- Verificação (somente leitura):
-- select count(*) filter (where garmin_derived) from bldr_club.havok_messages; -- 0
-- ROLLBACK: só depois de voltar a função anterior:
--   alter table bldr_club.havok_messages drop column if exists garmin_derived;
