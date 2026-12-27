# HAVOK — QA 01 (Functional Stabilization & Context Intelligence)

Status: **HOMOLOGADO no iPhone físico (10/10, v59 + build novo, 2026-12-26).**
HAVOK-01: a parte de memória segue em BL-43 (`HAVOK_MEMORY.md`).

Publicação: **servidor publicado em 26/12/2026** (`gerar-resposta-havok` v59,
`verify_jwt=false` preservado; sem JWT 401, JWT inválido 401, OPTIONS 200).
Build Flutter (HAVOK-05/06) ainda não gerado.

### Publicação v59 — verificação (2026-12-26)

- Código publicado baixado da produção: idêntico, arquivo a arquivo, ao
  commit `7cff1b8`. Diferença para a v58 (`33192fa`): só `context_policy.ts`
  e `index.ts` (+ teste, não publicado). Nenhuma mudança Garmin nova.
- Autenticação: `verify_jwt=false` preservado; sem JWT 401, JWT inválido 401,
  OPTIONS 200.
- Flags: nenhum secret `HAVOK_*` ou `GARMIN_AI_*` em produção →
  `HAVOK_ANALYTICS_V3` desligada, allowlist vazia, inferência Garmin desligada.
- Logs: a CLI instalada não expõe logs de função; sem acesso ao painel nesta
  sessão. Nenhum turno real desde o deploy (última mensagem 23:33 UTC). Um turno
  autenticado só será exercido no QA físico — conferir os logs no painel
  (Edge Functions → gerar-resposta-havok → Logs) após as primeiras mensagens.
- Testes de streak: as 3 falhas se repetem no commit anterior (`33192fa`, sem
  esta frente) às 21:22 -03 (já outro dia em UTC) → preexistentes,
  dependentes do relógio.

### HAVOK-01 — NÃO concluído integralmente

A correção publicada só faz o HAVOK descrever corretamente suas capacidades.
`havok_memories` continua vazia e nenhuma das 31 respostas analisadas propôs
`memoryCandidates`. **Pendência prioritária (BL-43):** formação de memórias
persistentes. Não implementada nesta operação. Não homologado: depende de repetir
o QA 01 no iPhone físico após o deploy autorizado.

Contexto do QA reprovado: iPhone físico, Edge Function v55, flag
`HAVOK_ANALYTICS_V3` OFF (fluxo legado). Produção hoje: v58 (mesmo fluxo
legado + correções Garmin, que não afetam usuários sem Garmin).

## Classificação

Todos os itens são **preexistentes no fluxo legado** (já estavam no código
anterior à Fase 12). Nenhum foi introduzido pela v55 nem pelo BAE: com a flag
OFF o BAE nem é executado (teste `legacy_regression_test.ts`).

| Item | Causa raiz | Evidência | Correção |
|---|---|---|---|
| HAVOK-01 memória | O prompt não descrevia as capacidades reais; com `memories` vazio o modelo improvisava "cada sessão começa do zero". A limitação no tornozelo/pé vem do **onboarding** (`user_profiles.onboarding_data.injuries/injury_options`, enviado em `context.user.goals`), não da memória | Produção (leitura): `havok_memories` = 0 linhas para todos os usuários; 0 respostas com `memoryCandidates` não vazios. RLS dono-apenas ok | Política de capacidades no system prompt (histórico + resumo + memórias + perfil); `contextGuide.memoryStatus` (`none_saved_yet`/`unavailable`/`available`); limitação citada como "do perfil". Memória vazia é real: o modelo raramente propõe candidatos (ver Pendências) |
| HAVOK-02 treinos | O legado só lê `user_workouts` (FREE) dos últimos 28 dias; zero na janela virava "nunca treinou". Club (`club_user_workouts`) não entra | Produção: 0 treinos concluídos nos últimos 28 dias em ambas as tabelas; último FREE 19/11, último Club 08/09 | `workout.coverage`: janela, fontes, último concluído FREE e Club, status `ok` / `none_in_window_history_exists` / `no_records` / `query_failed`; regra no prompt. FREE+CLUB completos já são resolvidos pelo BAE V3 (fora desta frente, flag OFF) |
| HAVOK-03 contradições | Três fontes sem rótulo: onboarding (`workout_frequency_days`, `rest_days`), plano ativo (`weekly_plan_days`+overrides, só em intents de treino) e histórico | Chaves do onboarding em produção incluem `workout_frequency_days` e `rest_days`; plano ia como `currentWeeklyPlan` cru | `contextGuide.activeWeeklyPlan` (dias de treino/descanso derivados do plano, um dia nunca é os dois) e `profilePreferences` rotuladas como declaração antiga; política de precedência (abaixo) |
| HAVOK-04 data | Nenhum dado temporal no contexto | `buildUserPrompt` sem data; `localWeekStart` só usado para overrides | `contextGuide.now` (data/hora/dia da semana locais, fuso de `user_profiles.timezone`, padrão America/Sao_Paulo, UTC) e `contextGuide.today` (planejado/descanso/não agendado/sem plano/indisponível) em TODO turno |
| HAVOK-05 overflow | `BldrChip` usa `Row(mainAxisSize.min)` com `Text` sem limite: sugestão longa estoura (106/8,3/41 px) | Código de `_buildSuggestions` | `HavokSuggestions` (chip limitado à largura, até 2 linhas com reticências) e `BldrChip.maxLines` opcional (nulo = comportamento antigo, as outras 18 telas não mudam); cards de insight com `maxLines`/reticências |
| HAVOK-06 conversa | Sugestões antigas permaneciam quando a resposta não trazia novas; reapresentação repetida | `havok_sheet.dart` só substituía se `followUpSuggestions` fosse lista | Sugestões sempre substituídas; regra anti-reapresentação no prompt. Continuidade (histórico 20 + resumo), loading, erro (snackbar e devolução da cota) e timeout já existiam e foram revistos sem mudança |

## Política de precedência (oficial)

1. O que o usuário disse nesta conversa.
2. Plano semanal ativo (`weekly_plan_days` + `weekly_plan_overrides`) — dias
   de treino/descanso desta semana e "hoje".
3. Memórias persistentes (`havok_memories`).
4. Preferências do onboarding — declarações antigas, podem estar desatualizadas.

Histórico de execução (treinos concluídos) é fato do passado, não plano.
Divergência: usar a fonte de maior precedência e apontar a diferença uma vez.

## Arquivos

- `supabase/functions/gerar-resposta-havok/context_policy.ts` (novo) e
  `context_policy_test.ts` (novo, 9 testes).
- `supabase/functions/gerar-resposta-havok/index.ts` — `contextFor` (guia em
  todo turno, cobertura de treinos), `weekPlan` (null = falha, devolve fuso),
  `systemExtras` na chamada do modelo. Fluxo pós-modelo intacto (hash).
- `lib/design_system/bldr_components.dart` — `BldrChip.maxLines` opcional.
- `lib/features/club/presentation/bldr_club/havok/havok_suggestions.dart` (novo),
  `havok_sheet.dart`.
- `test/features/club/havok_suggestions_layout_test.dart` (novo, 8 testes:
  320/375/440 px × 1,0/1,3).

## Testes

- `deno test` (gerar-resposta-havok): 106 passaram — inclui equivalência
  Dart≡TS, regressão do legado (hash pós-modelo e `havok_v2.ts`), V3 e Garmin.
- `flutter test test/features`: 1021 passaram, 3 falharam — os 3 são de
  `GetCurrentStreak` (`consolidated_workout_history_test.dart`), dependentes do
  relógio (`DateTime.now()` perto da meia-noite), sem relação com esta frente
  (passaram mais cedo no mesmo dia). Registrado como dívida.
- `dart analyze lib`: 0 erros.

## Publicação necessária (aguarda autorização)

1. Deploy de `gerar-resposta-havok` (HAVOK-01 a 04 e parte do 06 são do
   servidor). Sem migration, sem secret.
2. Build Flutter novo (HAVOK-05 e sugestões do 06).

## verify_jwt

`supabase/config.toml` declara `verify_jwt = true`; produção está `false`
(desde v55, preservado nos deploys v57/v58 com `--no-verify-jwt`). A função
valida o JWT ela mesma (`auth.getUser`, 401 sem/ inválido, verificado).
**Recomendação:** manter `false` em produção (o gateway rejeitaria os novos
JWTs assimétricos do projeto antes da validação própria) e alinhar o
`config.toml` para `false` com comentário, em mudança separada e autorizada.
Não alterado nesta frente.

## Pendências e riscos

- Memória persistente vazia para todos: o modelo quase nunca emite
  `memoryCandidates`. Investigar prompt/fluxo de criação numa frente própria
  (não alterado aqui para preservar a validação V2).
- Treinos do Club na janela de 28 dias só pelo BAE V3 (flag OFF).
- Fuso: usa `user_profiles.timezone`; usuário sem fuso cai em São Paulo.
- Custo: 2–3 leituras extras por turno (plano/fuso; último treino).

## Checklist para repetir o QA 01 (iPhone físico, após deploy + build)

1. Perguntar "você lembra de mim?" → não diz "começo do zero"; explica
   histórico, perfil e que ainda não há memórias salvas.
2. Pedir sugestão com a limitação do tornozelo → atribui ao perfil/onboarding.
3. "Quantos treinos fiz?" → 0 nos últimos 28 dias + último registro (19/11);
   nunca "nunca treinou".
4. "Quantas vezes treino por semana?" → usa o plano ativo (3); pode citar o
   onboarding (6) uma vez como diferença.
5. "Terça é descanso?" → resposta única, pelo plano.
6. "Que dia é hoje?" / "o que tenho hoje?" → data e dia corretos (testar
   também depois das 21h, quando UTC já virou o dia); treino/descanso de hoje.
7. Sugestões longas em iPhone pequeno e com fonte grande → sem faixa amarela,
   texto quebra em até 2 linhas, no sheet e expandido.
8. Duas mensagens seguidas → continuidade, sem reapresentação; sugestões
   mudam a cada resposta.
9. Modo avião → erro, mensagem devolvida à cota, nada travado.
10. Paywall/limite FREE, ações (criar treino) e WHOOP continuam iguais.


## QA físico v61 (2026-12-26)

QA 01: **8/8 aprovado, homologado** (inclui a memória e o refinamento final). O smoke test BAE segue em `HAVOK_MEMORY.md` §9.
