# BLDR Workout Library — Implementation Log (Frente 1)

Referências: handoff 06, specs 03/04, relatório da Etapa A e documento de
aprovação "Aprovação da Etapa A e Diretrizes" (prevalece). Figma
`ZGcVqTZ7SkIpJ9ChMGxmdk` — 8:34, 14:454, 31:251, 27:251.

## Estado atual
| Fase | Status |
|---|---|
| A — Auditoria | ✅ aprovada (GO B1–B7) |
| B1 — Foundation | ✅ concluída |
| B2 — Tela principal | ⏳ em andamento → checkpoint obrigatório |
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

## Pendências e riscos
- 🔐 Chave RapidAPI hardcoded em `lib/services/exercise_db_rapid_service.dart`
  (~l.238). Pendência de segurança separada; valor não registrado.
- Release: com catálogo vazio, a nova tela substitui uma biblioteca
  operacional por "Em breve" → **não gerar build de release antes da
  Frente 2** (decisão do documento de aprovação §8.1).
- Os 3 arquivos `analytics` citados no handoff não existem no working tree.
