-- PROPOSTA — NÃO APLICADA (BL-39 / C1.1, 2026-12-26). Aplicar só com
-- autorização específica, individualmente, pelo SQL Editor.
--
-- Problema: weekly_plan_days.club_template_id e weekly_plan_overrides.
-- club_template_id são TEXT sem FK. Excluir um club_workout_template deixa o
-- ID morto no plano (Home mostra "planejado" e o início falha com toast).
-- Produção hoje (read-only): 5 linhas com club_template_id, 0 mortas.
--
-- Efeito: mesmo comportamento dos templates pessoais — excluir o template
-- anula o ID no mesmo comando (ON DELETE SET NULL); o nome fica e o app
-- mostra "Treino indisponível" (P2). Perda de acesso ao CLUB não exclui nada
-- (RLS de club_workout_templates é por dono/is_public, não por assinatura).
-- Compatível com versões antigas: o PostgREST aceita o UUID em texto e devolve
-- string; o app lê `as String?`.

begin;

-- 1. Pré-checagem: aborta se houver valor que não é UUID ou ID morto.
do $$
declare bad int;
begin
  select count(*) into bad from (
    select club_template_id v from public.weekly_plan_days where club_template_id is not null
    union all
    select club_template_id from public.weekly_plan_overrides where club_template_id is not null
  ) x
  where v !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     or not exists (select 1 from public.club_workout_templates t where t.id::text = x.v);
  if bad > 0 then
    raise exception 'BL-39: % club_template_id inválidos/mortos — sanear antes', bad;
  end if;
end $$;

-- 2. Tipo e FK.
alter table public.weekly_plan_days
  alter column club_template_id type uuid using club_template_id::uuid;
alter table public.weekly_plan_overrides
  alter column club_template_id type uuid using club_template_id::uuid;

alter table public.weekly_plan_days
  add constraint weekly_plan_days_club_template_id_fkey
  foreign key (club_template_id) references public.club_workout_templates(id)
  on delete set null;
alter table public.weekly_plan_overrides
  add constraint weekly_plan_overrides_club_template_id_fkey
  foreign key (club_template_id) references public.club_workout_templates(id)
  on delete set null;

commit;

-- ROLLBACK:
-- begin;
-- alter table public.weekly_plan_days drop constraint if exists weekly_plan_days_club_template_id_fkey;
-- alter table public.weekly_plan_overrides drop constraint if exists weekly_plan_overrides_club_template_id_fkey;
-- alter table public.weekly_plan_days alter column club_template_id type text using club_template_id::text;
-- alter table public.weekly_plan_overrides alter column club_template_id type text using club_template_id::text;
-- commit;
