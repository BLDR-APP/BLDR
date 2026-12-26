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

---

# Rev 2.0 — Remediação P2 + P3 (2026-12-26)

Autorizado: P2 + P3. Não autorizado: P1 isolada, alteração dos registros
órfãos, migrations.

## A1 — Exclusão de template (P3)

**Caminhos de exclusão** (`DeleteWorkoutTemplate` → `WorkoutService.deleteWorkoutTemplate`):

| Caminho | Tratamento |
|---|---|
| Hub → sheet do treino → Excluir (`workouts_screen.dart`) | aviso de vínculos |
| Detalhes do treino → Excluir (`workout_details_screen.dart`) | aviso de vínculos |
| Onboarding → "gerar de novo" (`onboarding_completion_screen.dart`) | sem aviso: o plano novo substitui os dias logo em seguida (`saveWeeklyPlan`) |
| Templates do Club (`DeleteClubTemplate`) | fora do escopo (`club_template_id` sem FK; ver riscos) |
| Versões antigas do app | excluem sem aviso; o resultado é a mesma linha órfã, agora tratada (P2) |

**Referências no banco** (consulta read-only):

| Tabela | FK | Efeito da exclusão |
|---|---|---|
| `workout_template_exercises` | `ON DELETE CASCADE` | exercícios do template removidos |
| `user_workouts.workout_template_id` | `ON DELETE SET NULL` | **histórico, XP e evolução preservados** |
| `weekly_plan_days.template_id` | `ON DELETE SET NULL` | dia vira "treino removido" (nome mantido) |
| `weekly_plan_overrides.template_id` | `ON DELETE SET NULL` | idem, nos ajustes da semana |

**Decisão de integridade:** a anulação do ID acontece **no mesmo comando
DELETE** (FK), portanto já é atômica, idempotente, isolada pelo RLS do dono e
vale para qualquer caminho e versão do app. Por isso **não foi preciso backend
novo**: o estado resultante ("treino removido") passou a ser um estado
reconhecido (P2), distinto de descanso, sem treino e concluído. Não há
limpeza extra no cliente (nada de operações independentes que deixariam o
plano alterado se a exclusão falhasse).

**Aviso** (`template_delete_confirmation.dart` + `GetTemplatePlanUsage`): antes
de confirmar, conta os dias do recorrente e dos ajustes da semana atual + 4
futuras que usam o template. Com vínculos, `BldrV2ConfirmDialog` com
"Excluir treino?" e o número de dias, dizendo que eles ficarão como "Treino
indisponível" — o que o banco realmente faz. Sem vínculos, ou se a consulta
falhar, o diálogo atual da tela é mantido. PT/EN/IT.

**Proposta de backend (não necessária, não aplicada):** se o produto quiser que
a exclusão transforme o dia em "sem treino" (apagando também o nome), seria
uma RPC `delete_workout_template(p_id)` `security invoker` fazendo, numa
transação, `update weekly_plan_days/overrides set template_name = null where
template_id = p_id and user_id = auth.uid()` seguido do `delete`. Contra: apaga
a informação "treino removido" que o P2 agora mostra. Recomendação: não fazer.

## A2 — Estado "Treino indisponível" (P2)

Regra única `TodayWorkoutResolver.isUnavailable(PlanDay)`: dia de treino (não
descanso) com nome e sem ID, **lido com sucesso do backend**.

| Superfície | Antes | Depois |
|---|---|---|
| Home | "Sem treino planejado" | "Treino indisponível" + "AJUSTAR PLANEJAMENTO ›" → Minha Semana (`TodayWorkoutState.unavailable`, mesma casca `BldrTrainCardV2`) |
| Workout Hub | sem hero | mesmo card, no lugar do hero; abre a Minha Semana |
| Minha Semana | nome (D4) | nome (D4) + "Indisponível" na linha de grupos; trocar/remover pelos fluxos atuais; nada obrigatório |
| Treino de Hoje / Active Workout | não iniciava (sem ID) | continua sem iniciar; cenários válidos inalterados |
| Widget iOS | mostrava o nome | só treino com ID (contrato nativo inalterado: nome vazio = sem treino) |

Falha de rede: Home e Hub tratavam a falha do `GetWeekPlan` como plano vazio
(`valueOrNull ?? []`) e mostravam "sem treino". Agora vira erro: a Home mostra
o card de erro existente; o Hub mantém o conteúdo em tela e avisa por toast.
`GetWeekPlan` continua a fonte única; cache, skeleton e timezone intocados.

## A3 — Registros órfãos existentes (proposta, não executada)

- Dry run (read-only, 2026-12-26): **7 linhas, 2 contas**, todas em
  `weekly_plan_days`, `source='user'`; 0 em `weekly_plan_overrides`.
- Critério: `tipo='treino' and template_id is null and club_template_id is
  null and coalesce(template_name,'') <> ''`. Hoje coincide com todas as
  linhas só com nome (D4 legítimo e órfão não se distinguem no banco; ambos
  não são iniciáveis e passam a ser mostrados como "Indisponível").
- Com o P2, os registros **já são exibidos corretamente**; saneamento não é
  necessário para a consistência. Se autorizado no futuro (deixar como "sem
  treino"):
  ```sql
  create table if not exists public._bl39_backup as
    select * from public.weekly_plan_days where false;
  insert into public._bl39_backup select * from public.weekly_plan_days
   where tipo='treino' and template_id is null and club_template_id is null
     and coalesce(template_name,'') <> '';
  update public.weekly_plan_days d set template_name = null
    from public._bl39_backup b
   where d.user_id = b.user_id and d.dia_semana = b.dia_semana;
  -- rollback:
  -- update public.weekly_plan_days d set template_name = b.template_name
  --   from public._bl39_backup b
  --  where d.user_id = b.user_id and d.dia_semana = b.dia_semana;
  ```
  Não recria templates nem associa a outros treinos; histórico intocado.

## A5 — Testes

`today_workout_consistency_test.dart`, de 6 para 18 testes: regra única,
precedência dos estados, ajuste da semana sobre órfã, `GetTemplatePlanUsage`
(nenhum, um, vários dias, descanso não conta, falha), diálogo (sem vínculos
mantém o atual; com vínculos em PT/EN/IT; cancelar não exclui).
Suíte: 983 verdes. `dart analyze lib`: 0 erros, 863 issues (baseline).

Sem teste automatizado (vão para o QA físico): renderização do card na Home e no
Hub (não há harness de widget para essas telas), cold start, app resume,
widget iOS no aparelho.

## Riscos residuais

- Template do Club excluído: `club_template_id` não tem FK, então a linha fica
  com ID morto; o card tenta iniciar e falha com o toast existente. Fora do
  escopo (BL-39 nota).
- Versões antigas: continuam sem aviso; o estado resultante é tratado.
- `WorkoutService.deleteWorkoutTemplate` faz dois DELETEs (exercícios e depois
  template); falha no meio deixa o template sem exercícios. Preexistente; o
  CASCADE tornaria o primeiro desnecessário.

## QA físico (complemento ao §8)

1. Excluir um template que está em 2 dias → aviso "Excluir treino?" com "2 dias".
2. Cancelar → nada muda. Confirmar → os dias aparecem "Indisponível" na
   Minha Semana; Home e Hub mostram "Treino indisponível" se for hoje.
3. "AJUSTAR PLANEJAMENTO" abre a Minha Semana; trocar o treino → Home/Hub
   voltam a mostrar o treino e o botão de iniciar.
4. Modo avião na Home → card de erro (não "Sem treino planejado").
5. Template sem vínculos → diálogo antigo.
6. Widget iOS no dia órfão → sem nome de treino.
7. EN e IT: textos dos itens 1–3.

---

# Rev 2.1 — Integridade final (2026-12-26)

## Status

- **P2: GO** (técnico; QA físico pendente). Home, Hub, Minha Semana, Treino de
  Hoje, Active Workout e widget iOS preservados. Agora com teste de widget do
  card da Home (`test/features/workouts/presentation/home_today_card_test.dart`:
  válido, órfão, sem treino, descanso, falha de rede, EN/IT).
- **P3: GO CONDICIONAL — prevenção NÃO integral.** O app avisa antes de excluir
  (agora também no caminho do Club) e a exclusão é atômica, mas excluir um
  template vinculado **continua criando** a referência nominal indisponível
  (opção A abaixo). Versões antigas excluem sem aviso.

## C1.1 — `club_template_id`

- Origem: `club_workout_templates.id` (uuid), gravado como **text** em
  `weekly_plan_days`/`weekly_plan_overrides`, **sem FK**.
- Acesso: RLS por dono (`created_by`/`user_id`) ou `is_public`; **não depende
  da assinatura**. Perder o CLUB não esconde nem exclui o template (o gate é
  na UI, `ResolveClubAccess`) — perda comercial ≠ exclusão.
- Exclusão: `club_wte__template_fk` `ON DELETE CASCADE` (exercícios);
  `club_user_workouts.workout_template_id` `ON DELETE SET NULL` (histórico
  preservado); o plano fica com ID morto.
- Produção (read-only): 5 linhas com `club_template_id`, **0 mortas** hoje.
- Template inexistente hoje: Home mostra "planejado"; iniciar falha com o
  toast existente (não inicia treino inexistente). Distinguir "removido" de
  "falha temporária" no app exigiria trocar `.single()` por `maybeSingle()` nos
  serviços compartilhados (contrato) → **HOLD localizado**.
- **Proposta** (não aplicada): `docs/workouts/proposals/BL39_club_template_fk.sql`
  — pré-checagem que aborta com ID inválido/morto, `text → uuid`, FK
  `ON DELETE SET NULL` nas duas tabelas, rollback. Testada em PGlite
  (`supabase/tests/bl39_workout_integrity_test.ts`: anula o plano na exclusão,
  aborta sem alterar com ID morto, rollback volta ao estado anterior).

## C1.2 — Os dois DELETEs

| | Antes | Depois |
|---|---|---|
| `WorkoutService.deleteWorkoutTemplate` | DELETE exercícios → DELETE template | **um DELETE** do template |
| `ClubWorkoutsService.deleteClubWorkoutTemplate` | idem | **um DELETE** |

- O primeiro DELETE era redundante: as duas FKs de exercícios são
  `ON DELETE CASCADE`. Falha entre os dois deixava o template **sem
  exercícios** (perda de dados). Agora é um comando atômico.
- A cascata roda mesmo com RLS (ações referenciais ignoram RLS) — provado em
  PGlite; outro usuário continua sem conseguir excluir.
- Histórico e XP intactos (`SET NULL`). Versões antigas: sem mudança no banco.
  Sem RPC/migration.

## C1.3 — Prevenção: A × B

| | A. Preservar referência nominal (atual) | B. Limpar referências futuras na exclusão |
|---|---|---|
| Como | FK `SET NULL` + "Treino indisponível" | RPC transacional que anula `template_name` dos dias atuais/futuros e exclui |
| Usuário vê | o que estava planejado e que sumiu; decide trocar/remover | o dia vira "sem treino", sem rastro |
| Atomicidade | já atômica (FK) | exige RPC nova (backend) |
| Versões antigas | tratadas (P2) | continuam gerando órfãos até atualizarem |
| Risco | nenhum novo | migration + contrato novo; apaga informação |
| Recomendação | **manter A** | só se o produto quiser "sem rastro" |

Nenhuma regra de negócio adicional foi alterada.

## C1.4 — Registros existentes

Os 7 registros órfãos continuam intocados; tratamento P2 preservado; proposta
de saneamento (§A3) mantida, sem execução.

## Testes

PGlite: 5 novos (`bl39_workout_integrity_test.ts`). Flutter: +7 (card da Home).
Suíte: 1004 verdes. Builds iOS e Android OK.

## QA físico (complemento)

1. Excluir template do Club que está no plano → aviso com o número de dias.
2. Excluir template pessoal → exercícios somem junto; histórico mantém o treino.
3. Sem rede durante a exclusão → nada muda (sem template "vazio").
