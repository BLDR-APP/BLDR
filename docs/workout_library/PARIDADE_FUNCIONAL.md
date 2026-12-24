# Biblioteca de Treinos — Matriz de paridade funcional (B7)

Legenda: **P** Preservado · **S** Substituído por equivalente · **F2**
Temporariamente indisponível (Frente 2) · **D** Pendente de decisão.

| # | Funcionalidade / regra | Local original | Novo comportamento | Classe | Evidência / teste | Limitações | Pendência Frente 2 |
|---|---|---|---|---|---|---|---|
| 1 | Entrada "Biblioteca BLDR" no FAB | `workouts_screen.dart` `_openBldrLibrary` | Mesmo item abre `LibraryScreen` (sem flag, sem nova entrada) | S | diff de `_openBldrLibrary`; B2 | — | — |
| 2 | Demais atalhos do FAB | `workouts_screen.dart` | Intactos | P | diff restrito | — | — |
| 3 | Lista em grade de templates públicos (`is_public`) com Muscle Map | tela empilhada em `_openBldrLibrary` | Continua no hub: `_buildBldrSection` / "Ver todos" (`BldrCarousel`, `BldrWorkoutCard`) | P | código do hub inalterado | Tela cheia antiga removida | Unificar catálogo real na nova tela |
| 4 | Ver detalhes do template público | `_viewWorkoutDetails` | Preservado no hub | P | hub inalterado | — | — |
| 5 | Iniciar treino a partir do template | `_startWorkout` (Workout Engine) | Preservado no hub; engine intocado | P | hub inalterado | Nova tela não inicia treino | Iniciar a partir da cópia importada |
| 6 | Busca (`_searchQuery`/`_filtered`) | hub | Preservada no hub; nova tela usa filtros (dias, objetivo, nível, equipamento) | P + S | `library_filter_ui_test.dart` | Sem busca textual na nova tela | D: busca textual na nova tela? |
| 7 | Estado vazio `workouts_bldr_empty` | tela antiga | "Em breve" / sem resultados com "Limpar filtros" | S | `library_screen_test.dart` | — | — |
| 8 | Regras Free/CLUB | hub / paywall | Não alteradas; nova tela não aplica gating (só fixtures dev) | P | sem diff | — | D: gating das fichas reais |
| 9 | Biblioteca do HAVOK | HAVOK | Intocada | P | sem diff | — | — |
| 10 | Importar para Meus Treinos | inexistente | Simulado em memória (debug); release indisponível | F2 | `library_import_test.dart` | Não aparece em Meus Treinos | Persistência real + destino |
| 11 | Prescrições ricas (faixa, RIR, por lado, aquec., técnica, minutos, rotativo) | inexistente | Exibidas sem conversão; importação bloqueada se o engine não representa | P (dados) / F2 (import) | `library_detail_test.dart`, `library_domain_test.dart` | Só DEV-CL01 é importável | Evoluir engine ou mapeamento |
| 12 | Edições Adaptada/Histórica | inexistente | P-U1 sheet; indisponível bloqueada | novo | `library_editions_test.dart` | — | Conteúdo editorial real |
| 13 | Referências | inexistente | P-U2 sheet, só com fontes | novo | `library_editions_test.dart` | — | Fontes reais |
| 14 | GIF do exercício | `ExerciseDbRapidService` (outras telas) | Via `GetExerciseGif` → repositório; só IDs validados | S | `library_detail_test.dart` | Fixtures sem ID → rótulo "GIF" | Curadoria de IDs |
| 15 | Muscle Map | `BldrMuscleMap` / `MuscleNormalizer` | Mini silhueta + ampliado com componentes oficiais | P | `library_detail_test.dart` | — | — |
| 16 | Carregamento | — | Redacted + SWR (`workout_library/catalog`) | P (regra do projeto) | teste de revisita sem skeleton | — | — |

Nenhuma regra de negócio removida sem mapeamento. Itens **D**: busca textual
na nova tela (6) e gating Free/CLUB das fichas reais (8) — decisões de produto
para a Frente 2.
