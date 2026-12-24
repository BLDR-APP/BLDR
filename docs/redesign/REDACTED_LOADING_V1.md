# BLDR Redacted Loading System v1.0

> Status: **definitivo** (2026-12-24). F0–F5 concluídas; F0/F1 validadas
> em aparelho (11 critérios de QA). Tokens aprovados em definitivo:
> osso `#1C1C1C`, brilho `#2A2A2A`, shimmer 1.600 ms. **Padrão obrigatório
> para telas e features novas** (ver §0 e `CLAUDE.md`).

## 0. Guia de uso (obrigatório para código novo)

**Quando usar redacted**: conteúdo de leitura cuja forma é conhecida e que
chega da rede/banco (cards, listas, números, perfis).

**Quando NÃO usar** (mantém indicador próprio): ação explícita do usuário
(salvar, enviar, gerar, upload, pagamento), estado operacional/tempo real
(Active Workout, timers, rastreamento esportivo, HAVOK pensando/streaming),
gates de decisão (paywall, autenticação), paginação ("carregar mais") e
botões com progresso.

**Receita** (seção de tela):
1. `State` com `SwrStateMixin`; flag `_loading` por **seção** (nunca tela
   inteira).
2. Carregar com `swrLoad` (use case que devolve `Result<T>`) ou
   `swrLoadValue` (loader legado), chave `'<feature>/<seção>[/<param>]'` e
   `SwrTtl` adequado: `realtime` 30 s · `short` 2 min · `medium` 10 min ·
   `long` 1 h.
3. Envolver a seção em `BldrRedacted(loading: _loading, child: …)` usando o
   **próprio widget real** com placeholder constante de forma (nunca exibido
   como dado; nunca dispara requisição, analytics ou navegação).
4. Escrita → `swrCache.markStalePrefix('<feature>/')` (ou `invalidate`) e
   revalidar; refresh → `markStalePrefix` + remontar/forçar.
5. Erro sem dado → estado de erro da tela; erro com dado em tela → toast
   (`context.toast.error`), conteúdo mantido.
6. Estado operacional (treino de hoje/ativo, assinatura, paywall): snapshot
   com TTL `realtime` e **sempre revalidar**; nunca decidir pelo cache.
7. Scroll principal de aba com `PageStorageKey('tab_<nome>_scroll')`.
8. Teste: revisita sem skeleton/sem fetch, placeholder inerte e mesmo
   tamanho redacted × dado (modelos em `test/core/async/` e
   `test/features/nutrition/nutrition_redacted_test.dart`).

Não fazer: spinner de tela inteira para leitura, ouro nos ossos, cache
persistente em disco (fora da v1.0), chave sem prefixo de feature, chamar
`Supabase`/services direto em widget novo (regra 1 do projeto).

## 1. Diagnóstico do carregamento atual

| Ponto | Situação hoje |
|---|---|
| Indicadores | **127** `CircularProgressIndicator`/`LinearProgressIndicator` em `lib/` (club 52, workouts 11, portal 10, progress 9, profile 9, community 9, shared 7, auth 5, subscription 4, nutrition 4…). Sem componente central: cada tela escolhe cor/tamanho. |
| Estado | `setState` + flags locais (`_isLoading`, `_hasError`) em ~87 arquivos; `provider` só em conquistas; use cases via `getIt`. Não há Bloc/Riverpod. |
| Granularidade | **Tela inteira**. Home: um spinner até perfil + acesso ao Club chegarem (timeout 8 s); widgets da Home (atividade ativa, heatmap, metas, saudação, métricas, parceiros) têm cada um sua flag e spinner. Nutrição: spinner de tela inteira até token Firebase → metas → acesso → 3 consultas em paralelo. |
| Cache | **Nenhum cache de dados em memória** nos repositories (só `cached_network_image`, catálogo de alimentos e caches pontuais em services legados). Firestore usa a persistência offline padrão do SDK (sem `Settings` explícito); Supabase não tem cache. |
| Navegação | `TabBarView` do dashboard **sem keep-alive** (0 usos de `AutomaticKeepAliveClientMixin`): trocar de aba descarta o estado e a aba recarrega do zero → spinner de novo a cada visita. |
| Estados | loading/empty/error/refreshing se misturam: Home mostra SnackBar cru com a exceção em erro; Nutrição usa `_hasError` sem dado anterior; `RefreshIndicator` e carga inicial usam a mesma flag em várias telas. |
| Tempo real | Active Workout, rastreamento esportivo (Live Activity), HAVOK (streaming de resposta) têm estados operacionais próprios — **não** são "carregando dados". |

**Conclusão:** o problema principal não é visual, é a falta de (a) dado em
memória entre visitas e (b) estado por seção. Só trocar spinner por skeleton
faria o skeleton piscar a cada troca de aba.

## 2. Solução escolhida: híbrida

| Opção | Prós | Contras |
|---|---|---|
| Própria (bones desenhados à mão) | Controle total | **Duplica cada layout** (um widget real + um skeleton), diverge com o tempo — viola "evitar duplicação de layouts" |
| `skeletonizer` puro | Gera os bones **a partir do widget real** (mesmas dimensões, raios e espaçamento; zero layout duplicado); shimmer/pulse prontos; `Skeleton.ignore/keep/replace/leaf` para exceções; MIT, sem dependências transitivas; v3.0.0 | Visual padrão genérico; não resolve cache nem estados |
| **Híbrida (escolhida)** | `skeletonizer` como motor de "redaction" + camada BLDR fina por cima: tokens v2, efeito, acessibilidade, estados e SWR | 1 dependência nova (pequena, madura) |

Justificativa: é a única opção que preserva medidas sem manter layouts
duplicados; o que é identidade (cores, shimmer, movimento reduzido) e
arquitetura (cache, estados) fica sob nosso controle, então trocar o motor
no futuro afeta só `lib/design_system/redacted/`.

## 3. Arquitetura

### 3.1 Visual — `lib/design_system/redacted/`
- `BldrRedactedTheme` (tokens v2 em `bldr_tokens.dart`, seção própria):
  osso `#141414`, brilho `#1E1E1E` (~6% de contraste sobre `#050505`),
  shimmer 1600 ms, ângulo leve, `textBorderRadius` seguindo o raio do
  componente. Sem dourado (dourado = ação/seleção).
- `BldrRedacted(loading:, child:)` — envolve `Skeletonizer` com o tema;
  **movimento reduzido** (`MediaQuery.disableAnimations`) → osso estático
  sem shimmer; `Semantics(label: "Carregando…")` único por seção, filhos
  excluídos do leitor de tela; transição para o conteúdo real por
  cross-fade de 200 ms **no mesmo layout** (sem shift).
- `BldrRedactedSection<T>` — seção independente: recebe um
  `BldrAsyncState<T>` e o builder do conteúdo real; com dados → conteúdo;
  sem dados e carregando → o mesmo builder com **dados fictícios de
  forma** (`placeholder: T`) dentro de `BldrRedacted`; vazio → estado vazio
  da tela; erro sem dados → estado de erro com "Tentar novamente"; erro com
  dados → mantém dados + toast de erro.
- Exceções: imagens de rede/avatares viram ossos via `Skeleton.replace`;
  ícones Tabler e marcas (selo WHOOP) com `Skeleton.keep` quando fizer
  sentido.

### 3.2 Estado — `lib/core/async/`
```
BldrAsyncState<T> { T? data; bool loading; bool refreshing; Failure? error; DateTime? fetchedAt }
  ├─ initialLoading  = data == null && loading        → skeleton
  ├─ refreshing      = data != null && loading        → conteúdo + indicador discreto (pull-to-refresh)
  ├─ empty           = data vazio && !loading          → estado vazio
  └─ error           = error != null                   → com/sem dados
```
- `SwrCache` (registrado no `injection.dart`): mapa em memória
  `chave → (valor, fetchedAt)`, TTL por chave, invalidação explícita após
  escrita (ex.: registrar refeição invalida `nutrition/day/<data>`).
- `SwrLoader<T>` (presentation, sem tocar `domain/`): `load(key, fetch)`
  emite o cache imediatamente (se houver) e revalida em segundo plano;
  telas que já têm dado **nunca** voltam ao skeleton.
- Use cases e repositories **não mudam de assinatura**. O cache fica entre
  a tela e o use case. Persistência em disco: fora da v1.0 (o Firestore já
  tem a dele); avaliar depois por tela.

### 3.3 O que continua com indicador próprio
Upload/exportação/foto (progresso real), botões em ação ("Salvando…"),
pull-to-refresh, streaming do HAVOK (digitação), Active Workout (timer,
descanso), rastreamento esportivo e Live Activity, pagamentos/Stripe,
login. Regra: **skeleton só para "ainda não tenho o dado para mostrar"**.

## 4. Plano de implementação

| Fase | Conteúdo | Testes |
|---|---|---|
| F0 | Dependência `skeletonizer ^3.0.0`; tokens; `BldrRedacted`, `BldrRedactedSection`; `BldrAsyncState`, `SwrCache`, `SwrLoader`; DI | unit: SWR (cache→revalida, TTL, invalidação, erro com/sem dado, sem skeleton na 2ª visita); widget: skeleton/conteúdo/vazio/erro, movimento reduzido, semântica |
| F1 piloto | **Home**: saudação, nível/XP, chips, wearable, treino de hoje, grid — cada seção com seu estado; remove o spinner de tela inteira e o SnackBar cru | renders 320/440/320@1.3 skeleton × conteúdo, sem shift (mesmo tamanho medido) |
| F1 piloto | **Nutrição**: resumo/anéis, refeições, água, IQD como seções; trocar de data usa cache por dia; registrar/editar invalida | idem + troca de aba sem skeleton |
| — | **Pausa para sua validação no aparelho** | |
| F2 | Treinos, Esportes (listas, não o rastreamento), Progresso | |
| F3 | Comunidade (feed), Perfil, Conquistas, telas secundárias | |
| F4 | Club/portal profissional restantes; tratamento específico de HAVOK (histórico/memória com skeleton, resposta em streaming intacta) e Active Workout (só a carga inicial do plano) | |
| F5 | Doc final "BLDR Redacted Loading System v1.0" (padrão para novas features + checklist) | |

Cada fase: `dart analyze lib`, `TZ=UTC flutter test test/features test/core`,
renders; um commit por fase, sem push.

## 5. Riscos e limitações
- Widgets que fazem I/O no `build` ou dependem de `AnimationController`
  precisam de `Skeleton.ignore` ou placeholder próprio.
- Componentes com cores fixas/gradientes (anéis WHOOP) viram ossos chapados
  — aceitável; selo WHOOP fica fora do skeleton (guidelines).
- Cache só em memória: abrir o app frio ainda mostra skeleton na 1ª carga.
- Keep-alive das abas não é necessário com o SWR (o estado volta do cache),
  mas pode ser ligado depois se medirmos ganho.

## 6. Requisitos adicionais (aprovação 2026-12-24)

| Requisito | Como é atendido |
|---|---|
| Isolamento por usuário/sessão | `SwrCache` tem escopo = id do usuário logado; toda chave é prefixada pelo escopo. Sem usuário → escopo `anon`. |
| Limpeza no logout / troca de conta | `SwrCache.bindAuth(authStateChanges)` no DI: mudou o id (inclusive para `null`) → `clear()`. |
| Deduplicação | Requisições simultâneas da mesma chave compartilham o mesmo `Future` em voo. |
| TTL por tipo | `SwrTtl.realtime` 30 s · `short` 2 min · `medium` 10 min · `long` 1 h; passado por chamada. Dentro do TTL não revalida; fora, mostra o cache e revalida. |
| Race conditions / respostas obsoletas | Cada `clear()` incrementa uma geração; resposta de geração antiga é descartada. No lado da tela, `SwrRequest` guarda o id da última requisição por seção: resposta de uma chave anterior (ex.: outra data na Nutrição) é ignorada. |
| Invalidação após escrita | `invalidate(key)` / `invalidatePrefix(prefix)`; as telas chamam após registrar/editar/excluir (ex.: refeição invalida `nutrition/day/<data>` e `home/nutrition`). |
| Limite de memória | LRU com no máximo 200 entradas (configurável). |
| Anti-flicker | Skeleton só aparece se o carregamento passar de 150 ms (antes disso, o layout fica reservado e invisível); depois de aparecer, fica no mínimo 350 ms; troca com cross-fade de 200 ms no mesmo tamanho. |
| Estado visual das abas / scroll | Avaliado: o `TabBarView` recria as abas; com o SWR o conteúdo volta instantâneo do cache, mas a **posição de scroll se perde**. Proposta (fora da F0/F1, pois mexe na navegação): `PageStorageKey` no scrollable principal de cada aba — guarda o offset sem keep-alive. Registrado para decisão. |
| Dados fictícios inertes | Placeholders são valores constantes locais (nada de use case, analytics ou navegação); `Skeletonizer.ignorePointers` (padrão) bloqueia toques; widgets que fazem I/O próprio nunca são montados como placeholder. Testado. |
| Compatibilidade da dependência | `skeletonizer 3.0.0` exige Dart ≥ 3.7 e Flutter ≥ 3.32; o projeto roda Flutter 3.44.9 (Dart 3.12). Resolvido pelo pub sem conflitos; única dependência é o próprio Flutter. |
| Dourado | Ossos neutros; dourado continua só onde o rebranding prevê (ação, seleção, marca). |
| Fluxos operacionais | Active Workout, HAVOK, rastreamento esportivo, pagamentos, autenticação e integrações **não são tocados** na F0/F1. |

## 7. Decisões
| # | Pergunta |
|---|---|
| R1 | ✅ Híbrida com `skeletonizer ^3.0.0`. |
| R2 | ✅ Cache só em memória na v1.0. |
| R3 | ✅ Ossos neutros, shimmer 1600 ms. |
| R4 | ✅ Scroll das abas preservado com `PageStorageKey` (concluído na F2). |

## 8. Execução

### F0 — Fundação (concluída 2026-12-24)
- `skeletonizer: ^3.0.0` (resolvido sem conflito no Flutter 3.44.9).
- `lib/core/async/swr_cache.dart` — `SwrCache` (escopo por usuário,
  `bindAuth`, deduplicação, geração contra respostas obsoletas, TTL
  `SwrTtl`, LRU 200, invalidação por chave/prefixo). Registrado no
  `injection.dart` ligado ao `AuthRepository.authStateChanges`.
- `lib/core/async/swr_state_mixin.dart` — `SwrStateMixin.swrLoad()` para
  telas com `setState`: aplica o cache na hora, revalida se vencido, ignora
  resposta que não é a última da seção, separa erro com/sem dado.
- `lib/design_system/redacted/bldr_redacted.dart` — `BldrRedacted`
  (Skeletonizer com tokens v2, `ignoreContainers` para manter os cards,
  anti-flicker 150/350 ms, movimento reduzido estático, semântica única).
- Tokens `BldrColorsV2.redactedBone` `#1C1C1C` / `redactedHighlight`
  `#2A2A2A`.
- Testes: `test/core/async/swr_cache_test.dart` (8) e
  `bldr_redacted_test.dart` (4). `dart analyze lib` sem novos problemas
  (893 = base); `flutter test test/features test/core`: 602 ✅.

### F1 — Piloto Home + Nutrição (concluída 2026-12-24)

**Home** (`dashboard.dart` + widgets da aba 0)
- Saiu o spinner de tela inteira: perfil e acesso ao Club carregam em
  segundo plano (SWR, chaves `home/profile` — compartilhada com a saudação —
  e `home/club_access`). Erro sem dado → toast `home_load_error` (antes:
  SnackBar com a exceção crua).
- Seções independentes com `BldrRedacted` + `SwrStateMixin`: saudação
  (nome redacted, saudação local mantida com `Skeleton.keep`), Nível/XP,
  chips (mês/streak), tiles de meta, calorias e macros (uma requisição
  deduplicada para as duas), 7 dias. Placeholders constantes de forma
  ("PUSH A", "1.250 kcal", nível 3…), nunca exibidos como dado.
- **Treino de hoje** (estado operacional): o spinner virou o próprio card v2
  redacted com CTA inerte; snapshot em memória (TTL `realtime`) mostra o
  último estado na hora e **sempre revalida** — em andamento/concluído não
  ficam presos no cache.
- **WHOOP**: sem skeleton (selo/wordmark pelas guidelines); snapshot em
  memória evita o card sumir ao voltar à Home. Sincronização e throttle
  intactos.
- Pull-to-refresh: `markStalePrefix('home/')` + remonta as seções → elas
  mostram o cache e revalidam (sem voltar ao skeleton). Voltar à aba Home
  faz o mesmo (cobre treino concluído em outra tela sem tocar no Active
  Workout).

**Nutrição** (`nutrition_screen.dart`, `NutritionHubView`)
- Saiu o spinner de tela inteira. Seções: anéis (dia + metas), IQD, água
  (água + metas), refeições — cada uma com `loading*` próprio e
  `BldrRedacted`. Cabeçalho/data e FAB ficam sempre visíveis.
- Chaves: `nutrition/goals` (long), `nutrition/club` (medium),
  `nutrition/day|iqd|water/<data>` (short/medium/short),
  `firebase/session` (long, uma sessão por usuário). Trocar de data usa o
  cache daquele dia.
- Escritas (adicionar/editar/remover/desfazer/copiar/água) e
  pull-to-refresh: `markStalePrefix('nutrition/')` e `'home/nutrition/'`,
  aguardam a revalidação (metas de proteína/água continuam lendo os números
  novos). Erro com dado em tela → toast `nutri2_refresh_error`; sem dado →
  tela de erro existente.

**Testes**
- `test/core/async/swr_cache_test.dart` (9), `bldr_redacted_test.dart` (4),
  `swr_state_mixin_test.dart` (2: revisita sem skeleton/sem fetch; resposta
  obsoleta ignorada), `test/features/nutrition/nutrition_redacted_test.dart`
  (2: mesmo tamanho redacted × dado; "+" da água inerte).
- `dart analyze lib`: 893 (base, sem novos). `flutter test test/features
  test/core`: **607 ✅**.
- Renders da Nutrição em 440, 320 e 320@1.3 (redacted × dado): sem
  overflow, mesmo layout nos dois estados.

**Limitações conhecidas**
- Widgets da Home buscam dados direto em `Supabase`/services legados no
  `initState` (dívida anterior) → não renderizáveis em teste; validar no
  aparelho.
- Primeira abertura a frio ainda mostra redacted (cache só em memória, R2).
- WHOOP na primeira carga continua sem placeholder (comportamento anterior).
- Posição de scroll das abas ainda se perde (R4, pendente).
- F0/F1 validadas em aparelho (11 critérios de QA) em 2026-12-24; tokens visuais aprovados em definitivo.

### R4 — Scroll preservado entre abas (aprovada e concluída)
`PageStorageKey` no scroll principal de cada aba: `tab_home_scroll`,
`tab_workouts_scroll`, `tab_nutrition_scroll`, `tab_profile_scroll` e
`tab_community_feed|following`. O `PageStorage` do `TabBarView` guarda o
offset quando a aba é descartada e o restaura ao voltar. Teste:
`test/core/async/tab_scroll_storage_test.dart`.

### F2 — Treinos, Esportes e Progresso
- **Treinos (hub)**: spinner de tela inteira → o próprio hub em
  `BldrRedacted`. Snapshot do hub (`workouts/hub`, TTL realtime) aplicado
  no `initState`: revisita mostra na hora e **sempre revalida** (treino do
  dia, treino ativo e concluído são operacionais). Erro com dado em tela →
  toast; sem dado → `CustomErrorWidget` existente. Sem mudança em Active
  Workout, plano semanal ou prefetch do ExerciseDB.
- **Esportes**: `sports/profile` (medium) via `swrLoadValue`; o
  `TrackerStorage.saveActiveSports` continua rodando dentro do loader (o
  rastreamento esportivo lê dele). Placeholder de forma inerte. Gerar/
  remover protocolo marca `sports/` como vencido. SnackBar com exceção crua
  → toast `common_load_error`. Modal "gerando protocolo" mantido
  (operação explícita, não é carregamento de tela).
- **Progresso**: removido o atraso fixo de 300 ms com spinner de tela
  inteira. Visão geral (`progress/overview/<período>`) e Treinos
  (`progress/workouts/<período>`) com SWR + redacted; trocar de período usa
  o cache do período. Pull-to-refresh marca `progress/` vencido e remonta
  as abas. Metas, medidas, fotos (upload), conquistas e nutrição analítica
  ficam na F3 (telas secundárias).
- Validação: analyze 889 (abaixo da base 893, sem novos); testes 608 ✅.
- Estados: loading = redacted só na 1ª carga; refreshing = conteúdo +
  RefreshIndicator; empty = estados vazios existentes (inalterados); error =
  telas/toasts existentes.

### F3 — Comunidade, Perfil, Conquistas e telas secundárias
- **Comunidade**: spinner da 1ª carga → 3 posts-placeholder com o próprio
  `CommunityPostTileV2` em `BldrRedacted` (sem toque; o tile não faz
  requisição no build). Primeira página do feed em cache
  (`community/feed_first_page`, short): revisita mostra na hora e a
  revalidação **substitui** a 1ª página (paginação seguinte só anexa).
  Realtime, reações, comentários e "novos posts" intactos. "Seguindo"
  continua sem cache (lista pequena, depende de follows recém-alterados).
- **Perfil**: snapshot `(perfil, assinatura, acesso Club)` em
  `profile/screen` (realtime), aplicado só se a tela ainda não tem perfil;
  **sempre revalida** (pagamentos/assinatura). 1ª carga a frio mantém o
  spinner existente (sem placeholder de `UserProfile`; decisão para não
  simular dados de assinatura). Erro com dado → toast, sem tela de erro.
- **Conquistas** (galeria em Progresso): `progress/achievements`
  (medium) + redacted. O overlay de desbloqueio não mudou.
- **Mantidos de propósito (não são carregamento de tela)**: upload de foto
  de progresso, registro de medida, modais de geração, botões com
  progresso. Metas, medidas e nutrição analítica mantêm o indicador local
  da própria seção (sem flicker de tela; candidatos a v1.1).
- Validação: analyze 889 (sem novos); testes 608 ✅.

### F4 — Club, Portal Profissional, HAVOK e Active Workout
- **Club (treinos)**: já carregava por seção (sem spinner de tela). Agora
  "Criados por mim" (`club/my_workouts`, medium), Biblioteca
  (`club/library`, long) e Programas (`club/programs`, long) aplicam o
  último valor no `initState` e **sempre revalidam** (os loaders existentes
  regravam o cache; criar/editar/excluir já chamava o loader). Treinos
  pausados e semana atual não usam cache (estado operacional).
- **Portal Profissional**: com assinatura **ativa** conhecida, a lista de
  clientes aparece na hora (`pro/dashboard`, realtime) e o status é sempre
  revalidado; status inativo invalida o snapshot e mostra o paywall.
  **O paywall nunca é decidido pelo cache.** Sem snapshot, mantém o
  indicador existente (não dá para saber se é paywall ou lista).
- **HAVOK — sem redacted (decisão)**: "pensando"/streaming e o indicador da
  sheet representam trabalho do agente em andamento, não layout por chegar;
  skeleton simularia uma resposta. Mascote e animações intactos.
- **Active Workout — sem redacted (decisão)**: timers, séries, prefetch de
  GIFs e salvamento são operacionais/tempo real. Nenhuma alteração; o único
  vínculo é indireto (Home/Treinos sempre revalidam o treino de hoje).
- Validação: analyze 889 (sem novos); testes 608 ✅.

### F5 — Documentação definitiva
- §0 (guia obrigatório) adicionado; status definitivo; R4 ✅.
- `CLAUDE.md`: nova seção "Carregamento (Redacted Loading v1.0)" tornando o
  padrão obrigatório para features novas.

## 9. Cobertura final por módulo
| Módulo | Redacted | Cache SWR | Observação |
|---|---|---|---|
| Home | ✅ seções | ✅ `home/*` | WHOOP só snapshot (guidelines) |
| Nutrição | ✅ 4 seções | ✅ `nutrition/*` | escritas marcam vencido |
| Treinos (hub) | ✅ 1ª carga | ✅ snapshot realtime | sempre revalida |
| Esportes | ✅ | ✅ `sports/profile` | trackers intactos |
| Progresso | ✅ visão geral, treinos, conquistas | ✅ `progress/*` | metas/medidas/fotos: v1.1 |
| Comunidade | ✅ feed | ✅ 1ª página | realtime intacto |
| Perfil | — (spinner a frio) | ✅ snapshot realtime | assinatura sempre revalida |
| Club (treinos) | — (já por seção) | ✅ `club/*` | pausados/semana sem cache |
| Portal Profissional | — | ✅ só se ativo | paywall nunca via cache |
| HAVOK | ❌ por decisão | — | operacional |
| Active Workout | ❌ por decisão | — | operacional |

## 10. Limitações e próximos passos (v1.1)
- Cache só em memória: abertura a frio mostra redacted (R2).
- Widgets legados da Home/Progresso ainda chamam services no `initState`
  (dívida anterior) → sem teste de widget; validados em aparelho.
- Candidatos: metas/medidas/nutrição analítica em Progresso, Perfil com
  placeholder a frio, telas do Club de desafios/programas, persistência
  opcional (R2 v2).
