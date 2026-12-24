# BLDR Workout Library — Implementation Log (Frente 1)

Referências: handoff 06, specs 03/04, relatório da Etapa A e documento de
aprovação "Aprovação da Etapa A e Diretrizes" (prevalece). Figma
`ZGcVqTZ7SkIpJ9ChMGxmdk` — 8:34, 14:454, 31:251, 27:251.

## Estado atual
| Fase | Status |
|---|---|
| A — Auditoria | ✅ aprovada (GO B1–B7) |
| B1 — Foundation | ✅ concluída |
| B2 — Tela principal | ✅ implementada — ⏸ CHECKPOINT aguardando aprovação |
| B3–B7 | ⏸ pendentes |

## Decisões vigentes (aprovação da Etapa A)
- Tipografia: só textos < 11 sobem para 11; ≥ 11 preservados; crescimento
  > 15% em card/linha = pedir aprovação.
- B6 só em memória, desconectada de Meus Treinos; nenhum dado no Supabase.
- A nova tela substitui a "Biblioteca BLDR" pelo MESMO item do menu do FAB;
  sem feature flag de navegação; fixtures isoladas na camada de dados.
- Cabeçalho do detalhe fixo (27:251), sem colapso.
- Componentes compartilhados intocados; variantes locais em
  `lib/features/workout_library/presentation/widgets/`.
- Prefixo l10n `wlib_*`. Toast sem ação "Ver". Engine intocado.

## Histórico

### 2026-12-24 — B1 Foundation
**Criados**
- `lib/features/workout_library/domain/entities/library_plan.dart` — ficha,
  edição (P-U1), sessão A–G, exercício (músculos primários/secundários,
  alternativas, descanso, técnica, `exerciseDbId` só se validado),
  prescrição (fixa/faixa, s/min, por lado, aquecimento, RIR), padrão
  semanal (com variantes) ou rotativo, fontes (P-U2), `EngineGap` e
  `engineRepresentable` derivados da auditoria A-02.
- `domain/entities/library_filter.dart` — OU no grupo, E entre grupos;
  rotativas só casam sem chip de dias.
- `domain/repositories/library_repositories.dart` — `LibraryCatalogRepository`
  e `LibraryImportRepository` (contrato para trocar fixtures pelo catálogo
  real sem tocar na UI).
- `domain/usecases/library_usecases.dart` — `GetLibraryPlans`,
  `FilterLibraryPlans` (seções + contagem P-U4), `LibraryImportRules`
  (compatível com Engine ≠ autorizado), `ImportLibraryPlan`.
- `data/dev_fixtures/library_dev_fixtures.dart` — 13 fichas FICTÍCIAS
  (`isDevFixture`, `publishable=false`, `exerciseDbId=null`).
- `data/repositories/library_catalog_repositories.dart` — vazio (release) e
  fixtures (dev), com `--dart-define=WLIB_DEV_STATE=loading|error|empty`.
- `workout_library_di.dart` — `kDebugMode && …`: em release o ramo das
  fixtures é eliminado em compilação.
- `test/features/workout_library/library_domain_test.dart` (17 testes).

**Modificados**
- `lib/core/di/injection.dart` — 1 import + `registerWorkoutLibrary(getIt)`.
- `lib/l10n/app_{pt,en,it}.arb` + gerados — 30 chaves `wlib_*`.

**Decisões**
- Tokens: os valores do Figma sem token v2 equivalente (#9A9BA0, #383838,
  #C4C4C4, #303030, #555, #C9A227) ficam num arquivo LOCAL da feature
  (`presentation/widgets/wlib_tokens.dart`, B2) para não editar
  `bldr_tokens.dart` (fora do escopo autorizado). Candidatos a promoção.
- Navegação: a troca do destino do item "Biblioteca BLDR" entra na B2,
  junto com a tela, para não haver um commit com tela intermediária.

**Testes**: `flutter test test/features/workout_library` 17 ✅;
`dart analyze lib` 889 (= baseline).

### 2026-12-24 — B2 Tela principal (checkpoint)
**Criados**
- `presentation/library_screen.dart` — header fixo (vidro ‹ + título),
  subtítulo + contador real P-U4 + botão de filtro, seções Clássicos → GOAT →
  Em casa (seção vazia some), skeleton `BldrRedacted` com placeholder
  constante inerte, vazio "Em breve", erro com "Tentar novamente", erro com
  dado → toast; SWR `workout_library/catalog` (medium); `PageStorageKey`.
- `presentation/widgets/library_plan_card.dart` — card, `SplitDots`, badge DEV,
  `WlibLabels` (rótulos 100% derivados do domínio; P-U5 "Ciclo de N dias").
- `presentation/widgets/wlib_glass_button.dart` — vidro local 29 visual / 44
  de toque; nativo no iOS, fallback blur+gradiente (tokens da NavBar v3, sem
  alterá-la) no Android; ponto P-U3.
- `presentation/widgets/wlib_tokens.dart` — tokens locais (ver B1).
- `test/features/workout_library/library_screen_test.dart` (12 testes +
  geração de screenshots com `WLIB_SHOTS=<dir>`).

**Modificados**
- `workouts_screen.dart` — `_openBldrLibrary()` passa a abrir `LibraryScreen`
  (mesmo item do menu do FAB). Corpo antigo (tela empilhada) removido; a seção
  legada `_buildBldrSection`, `BldrCarousel`, `BldrWorkoutCard` e
  `BldrSectionHeader` seguem intactos e em uso.

**Divergências / ajustes dimensionais (pedem aprovação)**
- Card: 77 → **93 px (+20,8%)**, acima do gatilho de 15%. Causa: 5/7/10 → 11.
  Compensado com padding vertical 7, entrelinha 1,15 na descrição, divisória
  com 5 px de folga e descrição limitada a 2 linhas.
- Pontos A–G: 12 → 15 px para a letra em 11. Na ficha de 7 sessões a linha de
  info trunca ("~7…") em 440; em 320 trunca mais.
- Logo: o asset `BLDR_CLEAN_BGLESS.png` é o wordmark horizontal, não o
  monograma empilhado do Figma. Não há asset equivalente no repo.
- Título em 320 + textScaler 1,3 trunca ("BIBLIOTECA DE…").

**Testes**: 29 da feature ✅; `flutter test test/features test/core` 637 ✅
(608 baseline + 29 novos); `dart analyze lib` 889 (= baseline).
Screenshots fora do repo: `~/Desktop/wlib_checkpoint/`.

## Pendências e riscos
- 🔐 Chave RapidAPI hardcoded em `lib/services/exercise_db_rapid_service.dart`
  (~l.238). Pendência de segurança separada; valor não registrado.
- Release: com catálogo vazio, a nova tela substitui uma biblioteca
  operacional por "Em breve" → **não gerar build de release antes da
  Frente 2** (decisão do documento de aprovação §8.1).
- Os 3 arquivos `analytics` citados no handoff não existem no working tree.
