-- Garmin Rev 2.4 — isolamento de eventos simulados + agendamento operacional.
-- Aplicar individualmente (supabase db query --remote=<ref> --yes -f <arquivo>).
-- Idempotente. Não altera dados de usuário fora de bldr_club.garmin_push_events.

-- 1. Eventos simulados (Data Generator / verificação) ------------------------
alter table bldr_club.garmin_push_events
  add column if not exists simulated boolean not null default false;

-- Todos os eventos existentes em 26/12/2026 vieram do Data Generator
-- (16:22–16:27 UTC, testes do proprietário): marcados como simulados.
update bldr_club.garmin_push_events
   set simulated = true
 where received_at < timestamptz '2026-12-26 17:00:00+00' and simulated = false;

-- 2. Agendamento (pg_cron + pg_net; segredo lido do Vault, padrão existente) -
-- Reprocessamento: pendências/erros vencidos sem depender de novo PUSH.
select cron.unschedule(jobid) from cron.job where jobname in
  ('garmin-push-drain', 'garmin-push-stuck', 'garmin-push-purge');

select cron.schedule('garmin-push-drain', '*/10 * * * *', $cron$
  select net.http_post(
    url := 'https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-activities?mode=drain',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cron-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')),
    body := '{}'::jsonb,
    timeout_milliseconds := 25000)
$cron$);

-- Linhas presas em 'processing' no limite de tentativas → dead (visíveis).
select cron.schedule('garmin-push-stuck', '7 * * * *',
  $cron$ select bldr_club.garmin_mark_stuck_dead(5) $cron$);

-- Limpeza da FILA operacional (não é política de retenção de dados de saúde):
-- só linhas terminadas após purge_after (30 dias) e dead após 90 dias.
select cron.schedule('garmin-push-purge', '30 3 * * *',
  $cron$ select bldr_club.garmin_purge_push_events() $cron$);

-- Verificação:
-- select count(*) filter (where simulated) from bldr_club.garmin_push_events;  -- 12
-- select jobname, schedule, active from cron.job where jobname like 'garmin-push-%'; -- 3
-- Rollback:
-- select cron.unschedule(jobid) from cron.job where jobname like 'garmin-push-%';
-- alter table bldr_club.garmin_push_events drop column if exists simulated;
