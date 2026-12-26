# Today's Workout Consistency Audit — Rev 1.0 (2026-12-26)

Decisão: **HOLD** na correção (precisa de decisão de produto). Auditoria
concluída; nenhuma alteração de código de produção nem de dados reais.
Backlog: **BL-39**.

## 1. Baseline (T0)

- Branch `main`, HEAD `3fcab27` (Auth V2 Closure). Alterações locais do
  responsável preservadas (`pubspec.yaml`, `project.pbxproj`, `supabase/.temp`).
- Redacted Loading: F0 `1624cca` · F1 `96f104c` · F2 `5bb27ef` · F3 `007be12`
  · F4 `b125207` · F5 `723dece`.
- Baseline: `dart analyze lib` 0 erros (863 issues preexistentes); suíte
  Flutter 965 testes verdes.

## 2. Fluxo de dados (T1)

```
weekly_plan_days (recorrente) ─┐
weekly_plan_overrides (semana) ┴─► SupabaseWeeklyPlanDatasource
   └─► WeeklyPlanRepositoryImpl.getWeeklyPlan / getOverrides  (mapper → PlanDay)
        └─► GetWeekPlan(weekStart) + WeekPlanMerger   ◄── FONTE ÚNICA
             ├─► Minha Semana (weekly_plan_screen.dart: rótulo = treino.name)
             ├─► Home (active_workout_card_widget.dart: exige treino.id)
             │     └─► resolveTodayWorkoutState → planned/rest/noPlan
             │     └─► SwrCache 'home/today_workout' (realtime, sempre revalida)
             ├─► Workout Hub (workouts_screen.dart: TodayWorkoutResolver, exige id)
             │     └─► SwrCache 'workouts/hub'
             ├─► Widget iOS (widget_data_service.dart: usa treino.name)
             └─► Active Workout (StartWorkout/StartClubWorkout pelo templateId)
```

Todas as telas leem a mesma fonte (`GetWeekPlan`). A diferença está em
**como cada uma interpreta** uma linha sem ID.

## 3. Persistência — caso concreto (T2, read-only)

Consulta `supabase db query --read-only` em produção, sem expor dados pessoais:

| Verificação | Resultado |
|---|---|
| Linhas "Teste 2" em `weekly_plan_days` | dias 5, 6 e 7, `tipo='treino'`, `source='user'` |
| `template_id` / `club_template_id` | **ambos NULL** |
| Template de mesmo nome do mesmo usuário | **0** (o dono da linha não tem nenhum template) |
| FK `weekly_plan_days_template_id_fkey` | `ON DELETE SET NULL` |
| Overrides "Teste 2" | 0 |
| Linhas órfãs no total (nome sem ID) | 7 linhas, 2 usuários |

Conclusão: o treino **não está persistido de forma iniciável**. O template foi
excluído; o banco anulou o `template_id` e manteve o `template_name`. Não é
estado otimista nem cache: é o que o backend devolve. Hoje é sábado (dia 6).

## 4. Resolução do dia (T3)

- Dia da semana: `DateTime.now().weekday` (1=seg…7=dom) nas três telas; semana
  por `WeekCalendar.weekStartFor` (fuso do aparelho). Sem divergência.
- **Divergência comprovada:** Minha Semana mostra `treino.name` quando não há ID
  (regra aprovada D4 em `MINHA_SEMANA.md`). Home (`treino.id != null`) e Hub
  (`TodayWorkoutResolver` por ID) tratam a linha como sem treino → card
  "Sem treino planejado" (`dashboard_noplan_title`).
- Timezone: sem problema.

## 5. Redacted Loading / cache (T4)

**Não tem relação.** O snapshot da Home é `SwrTtl.realtime` e sempre revalida;
o Hub revalida a cada entrada na aba; a resposta do backend já vem sem ID.
Invalidação: voltar à Home faz `markStalePrefix('home/')` e recria o card;
sair da Minha Semana pela Home recarrega o card. Nenhum defeito encontrado.

## 6. Causa raiz (T5) e propostas (aguardam decisão)

- **Origem:** persistência (template excluído → `ON DELETE SET NULL`) +
  interpretação diferente da linha órfã entre telas (regra de negócio).
- **Arquivos:** `active_workout_card_widget.dart:160` e
  `today_workout_resolver.dart:39` exigem ID; `weekly_plan_screen.dart:242`
  usa o nome.
- **Commit de origem:** a FK vem de `20260805000001_add_weekly_plan_days.sql`;
  a regra D4 vem da Minha Semana v2 (`730904e`). Nenhum commit recente.

Não implementado (condição de HOLD: muda regra de negócio ou dados):

- **P1 — Minha Semana** passa a marcar a linha órfã como "treino removido"
  (troca obrigatória), alinhando às outras telas. Muda D4 e precisa de texto
  novo nos `.arb`.
- **P2 — Home e Hub** mostram um estado "treino indisponível — escolher outro"
  com CTA para a Minha Semana. É um estado novo, sem mockup.
- **P3 — Prevenção:** ao excluir um template, avisar se ele está no plano e
  limpar o dia (vira "sem treino"). Muda o fluxo de exclusão.
- O reparo dos 7 registros atuais é alteração de dados reais: só com
  autorização.

## 7. Testes (T7)

- Novo: `test/features/workouts/today_workout_consistency_test.dart` (6 testes:
  treino planejado, linha órfã, descanso, dia sem linha, ajuste da semana e
  virada da semana).
- Itens sem cobertura de código novo (troca de conta, app resume, cold start,
  Active Workout) não mudaram; dependem da correção escolhida.

## 8. Checklist de QA físico (iPhone)

1. Conta com o "Teste 2" (sábado): Minha Semana mostra o nome; Home e Hub
   mostram "Sem treino planejado" (reproduz).
2. Tocar o dia na Minha Semana → "Trocar treino" → escolher um template
   existente → Home e Hub passam a mostrar o treino ao voltar.
3. Iniciar pela Home → abre o Active Workout do template escolhido.
4. Excluir esse template em Meus Treinos → reproduz a linha órfã.
5. Repetir com rede ruim: nenhum "Sem treino planejado" antes do skeleton
   terminar.
