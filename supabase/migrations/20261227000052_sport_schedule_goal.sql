-- Esportes V2 (E7): meta de distância opcional do agendamento (Figma 27:1994).
-- Aditiva e compatível: coluna nula, sem backfill. RLS/grants herdados da tabela.
-- Rollback: alter table bldr_club.sport_schedule drop column if exists goal_meters;
alter table bldr_club.sport_schedule
  add column if not exists goal_meters integer
  check (goal_meters is null or goal_meters between 100 and 500000);
