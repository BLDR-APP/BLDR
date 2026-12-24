# BLDR Workout Library — Implementation Log (Frente 1)

Referências: handoff 06, specs 03/04, relatório da Etapa A e documento de
aprovação "Aprovação da Etapa A e Diretrizes" (prevalece). Figma
`ZGcVqTZ7SkIpJ9ChMGxmdk` — 8:34, 14:454, 31:251, 27:251.

## Estado atual
| Fase | Status |
|---|---|
| A — Auditoria | ✅ aprovada (GO B1–B7) |
| B1 — Foundation | ✅ concluída |
| B2 — Tela principal | ✅ refinada (validação visual consolidada após B7) |
| B3 — Filtros | ✅ |
| B4 — Detalhe, GIF e Muscle Map | ✅ |
| B5 — Edições (P-U1) e Referências (P-U2) | ✅ |
| B6 — Importação simulada em memória | ✅ |
| B7 — QA, paridade e fechamento | ✅ |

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

### 2026-12-24 — B2 refinamentos (1ª validação no iPhone físico)
Retorno do Gabriel: estrutura aprovada como direção; altura de 93 aceita
provisoriamente; pedidos 1–6 abaixo. B3 só após aprovação expressa.
1–2. **Liquid Glass e cores**: o vidro passou a ser o `LiquidGlassIconButton`
   oficial do pacote `ios_liquid_glass` (mesmo `UIGlassEffect` regular/dark da
   NavBar v3; fosco do pacote com borda e reflexo no Android/iOS < 26), com
   press e háptico do pacote. Ícone Tabler 24 branco (`textWhite`), como no
   Figma 8:168/8:183. Sem cores próprias. Toque 44, visual 29.
3. **Monograma**: `BldrLogoMark` oficial (BL/DR empilhado, asset do splash),
   18 de altura no canto superior direito; não é texto.
4. **Divider**: o componente 27:31 não existia no Flutter → variante local
   `WlibDivider` com o gradiente exato do SVG oficial (#353535 0% → #D4AF37 em
   49% → #353535 0%, traço 1). `BldrGoldDivider` não foi usado (largura fixa
   202 e cores diferentes).
5. **Hierarquia**: objetivo ouro 80%, 600, caixa alta, espaçamento 0,9 →
   nome branco 700 → descrição #9A9BA0 400 → metadados ouro 500.
6. **Responsividade**: margem lateral proporcional abaixo de 440 (46 → 33,5
   em 320); metadados nunca truncam por causa dos pontos — quando não cabem,
   os pontos descem para linha própria à direita; título do header em até 2
   linhas (320 + 1,3).
7. Altura: 94 em 440 (cards com 5–7 sessões e metadados longos podem ganhar
   uma linha; em 320 + 1,3 todos ganham, de forma consistente).

Arquivos: `wlib_glass_button.dart` (reescrito), `wlib_divider.dart` (novo),
`library_plan_card.dart`, `library_screen.dart`, `wlib_tokens.dart`, teste.

### 2026-12-24 — Autorização de continuidade B3–B7
- Checkpoints visuais passam a ser versionados em
  `docs/workout_library/checkpoints/<fase>/` (substitui a regra anterior).
  Prefixo `auto_` = gerado por teste automatizado; `device_`/`sim_` ficam
  reservados para capturas em aparelho/simulador.
- B2: 17 arquivos movidos de `~/Desktop/wlib_checkpoint/` para
  `checkpoints/B2/` (SHA-1 conferido arquivo a arquivo antes de apagar a origem).
- Push para `origin/main` autorizado ao fim da B7.
- Mapeamento da Biblioteca anterior: ver matriz de paridade (B7).

### 2026-12-24 — B3 Filtros
- `presentation/widgets/wlib_filter_popover.dart` — popover ancorado ao
  botão (Figma 16:46): largura 342, raio 24, borda #C9A227; seções Dias
  (2–6), Objetivo, Nível (chips locais 29/20, borda #383838 ou ouro) e
  Equipamentos (rádio 14); Limpar / Aplicar filtros (39). Edição em
  rascunho: × e toque fora descartam; "Limpar" zera o rascunho. Chips em
  `Wrap` (quebram em 320/1,3). Título 16 → 17 e × → Tabler `x` 20.
- Tela: P-U3 funcional (ponto dourado e rótulo "Filtros ativos"), P-U4 "X de
  N", estado "sem resultados" com "Limpar filtros".
- `BldrFilterChipV2` não reutilizado: visual diferente do Figma.
- Testes: `library_filter_ui_test.dart` (8) + `wlib_harness.dart`
  (utilitários compartilhados; screenshots via `WLIB_SHOTS`).
- Evidências: `checkpoints/B3/auto_popover_{440,320,440_ts13,320_ts13}.png`,
  `auto_popover_empty_440.png`, `auto_popover_selected_440.png`,
  `auto_filtered_440.png`, `auto_no_results_440.png`.
- Limitação: chips com 29 de altura (Figma) — alvo de toque abaixo de 44;
  aumentar exigiria crescer o popover. Registrado para a validação final.
- Validação: 645 testes ✅; analyze 889.

### 2026-12-24 — B4 Detalhe, GIF e Muscle Map
- `presentation/plan_detail_screen.dart` — cabeçalho FIXO (sem colapso):
  vidro ‹, título em caixa alta (até 2 linhas), monograma `BldrLogoMark` 22,
  metadados (agenda • nível • min) e (equipamento • objetivo). Descrição
  centralizada 13 e card "Como usar" (borda ouro, raio 16) rolam por baixo.
  Cards de sessão (raio 18, letra 30/15, nome 12, meta "N exercícios •
  grupos" e ~min). Botão "Adicionar a Meus Treinos" 265×52 (raio 20) aparece
  após 120 px de rolagem e permanece; respeita safe area e reduz movimento.
- `widgets/wlib_exercise_row.dart` — nome 11 + prescrição (ouro negrito +
  complemento cinza) com faixa, unidade, por lado, aquecimento, alternativas,
  descanso, RIR e técnica — sem conversão (`wlib_exercise_labels.dart`).
- **GIF + Muscle Map (evolução autorizada)**: duas caixas gêmeas 28×24, raio 7,
  borda ouro 0,5, vão 4. GIF via `GetExerciseGif` →
  `ExerciseMediaRepositoryImpl` → `ExerciseDbRapidService.getById`
  (integração existente, só leitura); sem `exerciseDbId` validado mostra o
  rótulo "GIF" do Figma. Mini silhueta = `BldrMuscleMap` oficial (tamanho
  card) reduzido com `FittedBox`; vista por `MuscleNormalizer.viewScores`/
  `dominantView` (oficiais), BOTH quando a face menor ≥ 60% da maior.
  Toque na silhueta → `BldrV2Sheet` com o mapa oficial `hero` em BOTH e
  legenda primários/secundários; toque no GIF → sheet com o GIF ampliado
  (ou "Demonstração indisponível").
- Domínio: `ExerciseMediaRepository` + `GetExerciseGif` (registrados no DI da
  feature). Nenhum ID do ExerciseDB inventado (fixtures continuam `null`).
- l10n: grupos musculares, contagem de exercícios, prescrição.
- Ajuste dimensional: textos 7/8/10 → 11; linhas de exercício ~34 px
  (Figma ~29). Alvo de toque das mídias ~34 (não 44) para não dobrar a
  altura das linhas — registrar na validação final.
- Testes: `library_detail_test.dart` (vista anatômica, prescrição, cabeçalho
  fixo, botão com limiar persistente, mapa ampliado, 12 renders).
- Evidências: `checkpoints/B4/auto_detail_{DEV-CL02,DEV-GT01,DEV-CL03}_
  {440,320,440_ts13,320_ts13}.png`, `auto_detail_scrolled_440.png`,
  `auto_muscle_map_enlarged_440.png`.
- Validação: 664 testes ✅ (feature 56); analyze 889.

### 2026-12-24 — B5 Edições e Referências
- `presentation/library_plan_route.dart` (`LibraryPlanRoute`) guarda a
  edição selecionada e alimenta o `PlanDetailScreen` (sessões, prescrições,
  "Como usar" e referências seguem a edição).
- P-U1: "Adaptada ▾" (negrito, chevron Tabler) ao fim da 2ª linha de
  metadados, só quando há mais de uma edição. Abre `BldrV2Sheet` "Edições"
  com cards (borda ouro na selecionada + check); edição indisponível mostra
  "• indisponível", fica desabilitada e não fecha o sheet.
- P-U2: linha "Referências ›" abaixo do "Como usar", só quando a edição tem
  fontes. Abre `BldrV2Sheet` com título, tipo (primária/secundária/editorial)
  e classificação (documentada/reconstrução/adaptação/indisponível).
- Testes: `library_editions_test.dart` (troca de edição muda sessões e
  referências; indisponível bloqueada; ausência quando não se aplica; 4
  renders).
- Evidências: `checkpoints/B5/auto_pu1_header_adapted_440.png`,
  `auto_pu1_sheet_440.png`, `auto_pu1_header_historical_440.png`,
  `auto_pu2_sheet_historical_440.png`, `auto_pu1_sheet_unavailable_440.png`,
  `auto_pu1_pu2_detail_{440,320,440_ts13,320_ts13}.png`.

### 2026-12-24 — B6 Importação simulada
- `data/repositories/library_import_repositories.dart`:
  `InMemoryLibraryImportRepository` (debug) com cópia profunda campo a campo
  (`deepCopySession`): faixa, unidade, por lado, papel, RIR, alternativas,
  descanso, técnica, notas, `exerciseDbId`. `UnavailableLibraryImportRepository`
  (release) sempre devolve falha "Importação disponível em breve." e nunca
  grava. Registro no DI pelo mesmo `kDebugMode` das fixtures.
- `ImportLibraryPlan` (B1) mantém as regras: edição indisponível e ficha não
  representável no engine → `ValidationFailure`, sem gravação.
- `widgets/wlib_import_button.dart`: rótulos Adicionar / Adicionando… /
  Adicionada / Edição indisponível (cadeado) / Em breve em Meus Treinos
  (relógio, opacidade .6, toque explica por toast info). Duplicata →
  `BldrV2ConfirmDialog` ("Adicionar cópia" cria cópia independente). Trava de
  toque duplo durante diálogo e importação. `context.toast.success` sem ação
  "Ver"; erro → `context.toast.error` com a mensagem do Failure.
- Estado "Adicionada" só na Biblioteca (selo ✓ ADICIONADA no card; set em
  memória da tela). Nada aparece em Meus Treinos.
- Botão flutuante: em fichas curtas (rolagem máxima < limiar) aparece de
  imediato — senão nunca apareceria.
- Testes: `library_import_test.dart` (cópia profunda, bloqueios sem
  gravação, DI release/debug, fluxo completo com toque duplo e duplicata,
  incompatível, erro).
- Evidências: `checkpoints/B6/auto_import_ready_440.png`,
  `auto_import_added_button_440.png`, `auto_library_added_badge_440.png`,
  `auto_import_duplicate_confirm_440.png`, `auto_import_incompatible_440.png`.

### 2026-12-24 — B7 QA, paridade e fechamento
Ver `docs/workout_library/PARIDADE_FUNCIONAL.md` (matriz). Renders 320/440 e
textScaler 1,3 cobertos por B2–B5 (`auto_*_{320,440}{,_ts13}.png`), sem
overflow. Navegação: o item "Biblioteca BLDR" do FAB abre a nova tela; os
demais atalhos do FAB e a seção do hub ficaram intactos (diff restrito a
`_openBldrLibrary`). Isolamento: testes de DI release/debug para catálogo e
importação. Nenhuma escrita em Supabase/Firestore (nenhum datasource novo;
importação só em memória).

**Veredito: GO CONDICIONAL** — condicionado à validação visual de Gabriel no
iPhone físico (glass nativo, GIF real com ID validado na Frente 2, toques nas
mídias de ~34 px) e a não publicar release antes da Frente 2 (em release a
Biblioteca mostra "Em breve").

## Pendências e riscos
- 🔐 Chave RapidAPI hardcoded em `lib/services/exercise_db_rapid_service.dart`
  (~l.238). Pendência de segurança separada; valor não registrado.
- Release: com catálogo vazio, a nova tela substitui uma biblioteca
  operacional por "Em breve" → **não gerar build de release antes da
  Frente 2** (decisão do documento de aprovação §8.1).
- Os 3 arquivos `analytics` citados no handoff não existem no working tree.
