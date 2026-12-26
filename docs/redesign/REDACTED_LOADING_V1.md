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

---

## Rev 2.0 — Global Standardization (2026-12-26) — inventário e primeira conversão

Baseline: `cbf236d` (após a Frente A da BL-39), 983 testes verdes, `dart analyze lib`
0 erros / 863 issues. **Status: GO CONDICIONAL** — padrão confirmado e
inventário completo; a conversão global **não está concluída** (73 pendentes).

### Diagnóstico

As fases F0–F5 converteram as abas principais (Home, Nutrição, Treinos hub,
Esportes, Progresso, Comunidade v2, Perfil, Club, Portal, HAVOK) por seção, mas
deixaram **spinners de conteúdo em telas secundárias, sheets e telas legadas**
(Club antigo, Portal Profissional, Configurações legadas, sheets da Comunidade
e Nutrição). É daí que vem a coexistência de padrões vista pelo responsável.
Não houve regressão do sistema: o que falta é cobertura.

### Inventário (B1)

121 indicadores (`CircularProgressIndicator`, `LinearProgressIndicator`,
`CupertinoActivityIndicator`) em `lib/`. Classificação semi-automática pelo
contexto do código (condição de loading, tamanho, botão/ação, `value:`),
revisada por amostragem — a lista linha a linha abaixo deve ser confirmada em
cada passo de conversão antes de mexer.

| Módulo | Total | Convertidos | Exceções | Pendentes |
|---|---|---|---|---|
| auth | 1 | 0 | 0 | 1 |
| club/esportes/comunidade(club) | 40 | 1 | 14 | 25 |
| community | 9 | 1 | 0 | 8 |
| design_system | 4 | 0 | 3 | 1 |
| havok | 10 | 0 | 5 | 5 |
| integrations | 2 | 0 | 1 | 1 |
| nutrition | 3 | 0 | 0 | 3 |
| professional_portal | 10 | 0 | 4 | 6 |
| profile | 14 | 0 | 4 | 10 |
| progress | 5 | 1 | 1 | 3 |
| shared | 5 | 0 | 3 | 2 |
| subscription | 4 | 0 | 4 | 0 |
| widgets | 3 | 0 | 1 | 2 |
| workout_library | 1 | 0 | 1 | 0 |
| workouts | 10 | 3 | 1 | 6 |
| **Total** | **121** | **6** | **42** | **73** |

| Ocorrência | Cat. | Status |
|---|---|---|
| `design_system/bldr_components.dart:1209` | D | exceção (ação) |
| `design_system/bldr_auth_v2_components.dart:344` | D | exceção (ação) |
| `design_system/bldr_integrations_v2_components.dart:328` | A | pendente |
| `design_system/bldr_workout_v2_components.dart:743` | D | exceção (ação) |
| `club/program_detail_page.dart:62` | A | pendente |
| `club/programs_page.dart:59` | A | pendente |
| `club/presentation/bldr_club/arena_history_sheet.dart:93` | A | pendente |
| `club/presentation/bldr_club/collective_challenge_detail_screen.dart:607` | A | pendente |
| `club/presentation/bldr_club/collective_challenge_detail_screen.dart:1125` | D | exceção (ação) |
| `club/presentation/bldr_club/collective_challenge_detail_screen.dart:1729` | E | exceção (progresso real) |
| `club/presentation/bldr_club/collective_challenge_detail_screen.dart:2005` | D | exceção (ação) |
| `club/presentation/bldr_club/create_checkin_sheet.dart:381` | D | exceção (ação) |
| `club/presentation/bldr_club/club_create_workout_screen.dart:1157` | A | pendente |
| `club/presentation/bldr_club/notifications_screen.dart:259` | A | **convertido** |
| `club/presentation/bldr_club/comunidade_screen.dart:574` | C | pendente (seção/paginação — revisar) |
| `club/presentation/bldr_club/comunidade_screen.dart:690` | A | pendente |
| `club/presentation/bldr_club/plano_performance_detail_screen.dart:212` | E | exceção (progresso real) |
| `club/presentation/bldr_club/ranking_screen.dart:126` | A | pendente |
| `club/presentation/bldr_club/club_workout_photo_review_screen.dart:591` | A | pendente |
| `club/presentation/bldr_club/arena_details_screen.dart:226` | A | pendente |
| `club/presentation/bldr_club/squad_chat_screen.dart:152` | A | pendente |
| `club/presentation/bldr_club/competition_hub_screen.dart:181` | A | pendente |
| `club/presentation/bldr_club/club_cardio_session_screen.dart:403` | E | exceção (progresso real) |
| `club/presentation/bldr_club/club_cardio_session_screen.dart:451` | D | exceção (ação) |
| `club/presentation/bldr_club/esportes_screen.dart:655` | A | pendente |
| `club/presentation/bldr_club/tribunal_screen.dart:199` | D | exceção (ação) |
| `club/presentation/bldr_club/corrida/run_card_widget.dart:416` | A | pendente |
| `club/presentation/bldr_club/trackers/pool_tracker_screen.dart:333` | E | exceção (progresso real) |
| `club/presentation/bldr_club/corrida/activity_detail_screen.dart:130` | D | exceção (ação) |
| `club/presentation/bldr_club/club_workout_screen.dart:380` | A | pendente |
| `club/presentation/bldr_club/club_workout_screen.dart:641` | A | pendente |
| `club/presentation/bldr_club/club_workout_screen.dart:1072` | A | pendente |
| `club/presentation/bldr_club/club_workout_screen.dart:1304` | A | pendente |
| `club/presentation/bldr_club/club_workout_screen.dart:1495` | D | exceção (ação) |
| `club/presentation/bldr_club/club_workout_screen.dart:1574` | A | pendente |
| `club/presentation/bldr_club/club_workout_screen.dart:2255` | A | pendente |
| `club/presentation/bldr_club/club_active_workout_screen.dart:821` | A | pendente |
| `club/presentation/bldr_club/club_active_workout_screen.dart:1177` | C | pendente (mídia/imagem: placeholder próprio) |
| `club/presentation/bldr_club/club_active_workout_screen.dart:1188` | C | pendente (mídia/imagem: placeholder próprio) |
| `club/presentation/bldr_club/havok/recipe_results_screen.dart:74` | D | exceção (ação) |
| `club/presentation/bldr_club/havok/havok_sheet.dart:555` | A | pendente |
| `club/presentation/bldr_club/havok/havok_sheet.dart:610` | A | pendente |
| `club/presentation/bldr_club/havok/recipe_library_screen.dart:78` | A | pendente |
| `club/presentation/bldr_club/havok/workout_detail_screen.dart:315` | D | exceção (ação) |
| `club/presentation/bldr_club/havok/workout_detail_screen.dart:337` | D | exceção (ação) |
| `club/presentation/bldr_club/corrida/summary_share_screen.dart:149` | D | exceção (ação) |
| `club/presentation/bldr_club/havok/free_workout_screen.dart:120` | D | exceção (ação) |
| `club/presentation/bldr_club/trackers/tracker_share_screen.dart:595` | D | exceção (ação) |
| `club/presentation/bldr_club/widgets/smart_club_slider.dart:29` | A | pendente |
| `club/presentation/bldr_club/havok/havok_memory_sheet.dart:127` | A | pendente |
| `club/presentation/bldr_club/challenges_v2/challenges_hub_screen.dart:211` | A | pendente |
| `progress/presentation/progress_screen/widgets/measurements_chart_widget.dart:254` | A | **convertido** |
| `progress/presentation/progress_screen/widgets/photo_progress_widget.dart:430` | D | exceção (ação) |
| `progress/presentation/progress_screen/widgets/photo_progress_widget.dart:447` | A | pendente |
| `club/presentation/bldr_club/havok/havok_hub.dart:175` | D | exceção (ação) |
| `club/presentation/bldr_club/havok/workout_library_screen.dart:56` | A | pendente |
| `club/presentation/bldr_club/widgets/squad_member_card.dart:147` | E | exceção (progresso real) |
| `progress/presentation/progress_screen/widgets/nutrition_analytics_widget.dart:217` | A | pendente |
| `auth/presentation/wait_for_confirmation_screen.dart:107` | A | pendente |
| `progress/presentation/progress_screen/widgets/goal_tracking_widget.dart:440` | A | pendente |
| `workouts/presentation/workouts_screen/workout_details_screen.dart:176` | A | **convertido** |
| `workouts/presentation/workouts_screen/weekly_plan_screen.dart:668` | A | pendente |
| `workouts/presentation/workouts_screen/weekly_plan_screen.dart:991` | A | **convertido** |
| `workouts/presentation/workouts_screen/active_workout_screen.dart:903` | A | pendente |
| `workouts/presentation/workouts_screen/active_workout_screen.dart:1216` | C | pendente (mídia/imagem: placeholder próprio) |
| `workouts/presentation/workouts_screen/active_workout_screen.dart:1229` | C | pendente (mídia/imagem: placeholder próprio) |
| `workouts/presentation/workouts_screen/workout_photo_review_screen.dart:560` | A | pendente |
| `professional_portal/presentation/screens/professional_dashboard_screen.dart:242` | A | pendente |
| `professional_portal/presentation/screens/professional_login_screen.dart:108` | D | exceção (ação) |
| `workouts/presentation/workouts_screen/workouts_screen.dart:1103` | D | exceção (ação) |
| `professional_portal/presentation/screens/client_diet_screen.dart:143` | A | pendente |
| `professional_portal/presentation/screens/professional_register_screen.dart:181` | D | exceção (ação) |
| `workouts/presentation/workouts_screen/create_workout_screen.dart:1682` | A | pendente |
| `professional_portal/presentation/screens/client_workout_list_screen.dart:125` | A | pendente |
| `workouts/presentation/workouts_screen/widgets/current_week_card_widget.dart:317` | A | **convertido** |
| `professional_portal/presentation/screens/meal_plan_editor_screen.dart:239` | A | pendente |
| `professional_portal/presentation/screens/workout_plan_editor_screen.dart:173` | D | exceção (ação) |
| `professional_portal/presentation/screens/workout_plan_editor_screen.dart:199` | A | pendente |
| `professional_portal/presentation/screens/professional_paywall_screen.dart:141` | D/F | exceção (pagamento/OAuth/geração) |
| `professional_portal/presentation/screens/search_food_screen.dart:90` | A | pendente |
| `workout_library/presentation/plan_detail_screen.dart:398` | D | exceção (ação) |
| `subscription/presentation/checkout_screen/checkout_screen.dart:378` | D/F | exceção (pagamento/OAuth/geração) |
| `subscription/presentation/checkout_screen/checkout_screen.dart:400` | D/F | exceção (pagamento/OAuth/geração) |
| `subscription/presentation/checkout_screen/checkout_screen.dart:732` | D/F | exceção (pagamento/OAuth/geração) |
| `subscription/presentation/checkout_screen/widgets/payment_form_widget.dart:132` | D/F | exceção (pagamento/OAuth/geração) |
| `integrations/presentation/wearable_workout_confirmation_screen.dart:170` | A | pendente |
| `profile/presentation/privacy_screen.dart:117` | A | pendente |
| `profile/presentation/privacy_screen.dart:130` | A | pendente |
| `profile/presentation/hub_v2/profile_share_sheet.dart:176` | D | exceção (ação) |
| `integrations/presentation/whoop_connect_screen.dart:165` | D/F | exceção (pagamento/OAuth/geração) |
| `profile/presentation/profile_drawer/profile_screen.dart:1458` | A | pendente |
| `profile/presentation/settings/settings_screen.dart:494` | D | exceção (ação) |
| `profile/presentation/settings/settings_screen.dart:580` | C | pendente (seção/paginação — revisar) |
| `profile/presentation/settings/settings_screen.dart:625` | A | pendente |
| `profile/presentation/settings/settings_screen.dart:674` | A | pendente |
| `profile/presentation/settings_v2/integrations_screen.dart:241` | D | exceção (ação) |
| `profile/presentation/hub_v2/edit_profile_screen.dart:421` | C | pendente (seção/paginação — revisar) |
| `profile/presentation/hub_v2/edit_profile_screen.dart:475` | D | exceção (ação) |
| `profile/presentation/goals_screen.dart:293` | C | pendente (seção/paginação — revisar) |
| `profile/presentation/hub_v2/follow_list_screen.dart:179` | C | pendente (seção/paginação — revisar) |
| `community/presentation/ranking_screen.dart:261` | A | **convertido** |
| `community/presentation/hub_v2/community_comments_panel_v2.dart:408` | A | pendente |
| `community/presentation/workout_detail_sheet.dart:124` | A | pendente |
| `profile/presentation/privacy_v2/privacy_v2_screen.dart:247` | C | pendente (seção/paginação — revisar) |
| `community/presentation/hub_v2/community_create_post_sheet_v2.dart:773` | A | pendente |
| `community/presentation/hub_v2/community_create_post_sheet_v2.dart:956` | A | pendente |
| `community/presentation/hub_v2/community_squads_tab_v2.dart:98` | A | pendente |
| `community/presentation/hub_v2/community_social_profile_screen.dart:171` | A | pendente |
| `community/presentation/community_profile_search_screen.dart:128` | A | pendente |
| `community/presentation/hub_v2/community_content_sheets_v2.dart:234` | A | pendente |
| `nutrition/presentation/nutrition_screen/widgets/v2/nutrition_add_food_sheets.dart:675` | C | pendente (seção/paginação — revisar) |
| `nutrition/presentation/nutrition_screen/widgets/v2/nutrition_add_food_sheets.dart:815` | C | pendente (seção/paginação — revisar) |
| `nutrition/presentation/nutrition_screen/widgets/v2/nutrition_saved_meal_sheets.dart:360` | C | pendente (seção/paginação — revisar) |
| `shared/presentation/onboarding_completion_screen.dart:207` | D/F | exceção (pagamento/OAuth/geração) |
| `shared/presentation/onboarding_flow/widgets/navigation_buttons_widget.dart:73` | D/F | exceção (pagamento/OAuth/geração) |
| `shared/presentation/dashboard/widgets/partnership_widget.dart:99` | C | pendente (seção/paginação — revisar) |
| `shared/presentation/onboarding_flow/onboarding_flow.dart:445` | E | exceção (progresso real) |
| `shared/presentation/dashboard/widgets/achievements_widget.dart:112` | C | pendente (seção/paginação — revisar) |
| `widgets/continue_workout_card.dart:140` | E | exceção (progresso real) |
| `widgets/muscle_visualizer_widget.dart:183` | C | pendente (seção/paginação — revisar) |
| `widgets/custom_image_widget.dart:46` | C | pendente (mídia/imagem: placeholder próprio) |

Categorias: A conteúdo inicial · C seção/mídia/paginação · D ação · E progresso
real · F nativo/externo. Nenhuma ocorrência G (spinner junto com skeleton da
mesma operação) foi encontrada nas telas já convertidas.

### Convertidos nesta revisão (B2)

Todos com o **widget real + placeholder constante e inerte** (sem ID, mídia,
requisição ou navegação) dentro de `BldrRedacted`, mesmo layout do conteúdo:

| Tela | Antes | Depois |
|---|---|---|
| Minha Semana — grade | spinner 60 px | a grade de 7 dias (`_DayCard`) redacted |
| Hub — card "Minha semana" | spinner 28 px; métricas surgiam depois (salto) | faixa `BldrWeekStrip` + métricas redacted, sem salto |
| Detalhes do treino | spinner de tela | `_content` com template placeholder |
| Notificações | spinner de tela | 6 tiles reais redacted |
| Comunidade — Ranking | spinner | pódio + linhas reais redacted |
| Evolução — gráfico de medidas | spinner em caixa de 160 px | osso com a área exata do gráfico |

### Achados que dependem de decisão (não alterados)

- *(resolvido na Rev 2.1: `minVisible` = 0)* **`BldrRedacted.minVisible = 350 ms`** (F0, aprovado e validado em aparelho):
  depois que o osso aparece, segura o conteúdo até 350 ms mesmo com dado
  pronto. Conflita com a regra B3.1 nº 1/3 ("sem duração mínima artificial").
  O `revealDelay` de 150 ms é bom (carga rápida nunca mostra osso). Proposta:
  `minVisible` → 0 ou ~120 ms. Mudança global → precisa de aprovação.
- **Delays que seguram conteúdo:** `havok_hub.dart:134` (800 ms após gerar,
  antes de abrir o treino) e `onboarding_completion_screen.dart:78/81`
  (2 × 500 ms de passos). HAVOK e onboarding estão fora do escopo de
  comportamento; proposta de remoção registrada.
- **Delays justificados:** telas de compartilhar (300–800 ms esperando o
  `RepaintBoundary` pintar), `muscle_visualizer_service` e
  `exercise_db_rapid_service` (limite de taxa/backoff), `dashboard.dart:133`
  (pedido de avaliação, não é loading), `level_up_modal` (animação).

### Exceções justificadas (mantêm indicador próprio)

D (ação): CTAs de auth/login/cadastro/OTP, salvar, enviar, compartilhar,
entrar/sair de desafio, gerar com HAVOK, sincronizar integração, upload de foto.
E: barras de progresso de desafios, metas, piscina, cardio, onboarding.
D/F: checkout/RevenueCat, paywall do Portal, conexão WHOOP (OAuth),
geração do plano no onboarding.
C (mídia): GIFs de exercício (`CachedNetworkImage.placeholder`) e prefetch no
Active Workout — estado operacional, fica como está.

### Plano para fechar os pendentes (próximas passadas, por módulo)

1. Comunidade/Club v2: desafios, squads, chat, perfil social, comentários,
   sheets de conteúdo (≈ 15).
2. Perfil/Configurações: privacidade legada, seguidores (paginação), metas,
   edição (≈ 10).
3. Treinos: criar treino (lista da biblioteca), revisão de fotos, wearable (≈ 6).
4. Nutrição: listas dos sheets de busca/refeições salvas (3).
5. Club legado e Portal Profissional (≈ 30): converter ou documentar como
   legado, caso a caso.

Cada passada: confirmar a categoria, placeholder com o widget real, teste de
placeholder inerte, comparação com o mockup.

### Testes

Suíte completa: 983 verdes (sem teste novo: as telas convertidas não têm
harness de widget; o comportamento de `BldrRedacted` já é coberto em
`test/core/async/` e `test/design_system/`). `dart analyze lib`: 0 erros,
863 issues (igual ao baseline). Build iOS/Android não necessário (só Dart).

### QA físico (iPhone e Android)

1. Rede lenta (Network Link Conditioner "3G"): Minha Semana, card da semana no
   Hub, Detalhes do treino, Notificações, Ranking, gráfico de medidas → osso
   com a forma do conteúdo, nunca spinner.
2. Rede rápida: nenhum osso visível (abaixo de 150 ms).
3. Voltar a essas telas: conteúdo na hora quando há cache.
4. Reduzir movimento ligado: osso estático.
5. Fonte 1,3× e 320 px: osso e conteúdo com o mesmo tamanho, sem corte.
6. Ações (salvar, enviar, entrar em desafio) continuam com o indicador no botão.

---

## Rev 2.1 — Conclusão (2026-12-26) — BL-40

**Status: GO (implementação)** — zero spinners de conteúdo sem justificativa.
Homologação visual em aparelho pendente (BL-32/QA físico).

### C4 — Comportamento do componente

| Parâmetro | Antes | Depois | Finalidade |
|---|---|---|---|
| `minVisible` | 350 ms | **0** (opt-in por tela; nenhuma usa) | sem duração mínima artificial: o conteúdo entra no frame em que o dado chega |
| `revealDelay` | 150 ms | 150 ms (mantido) | anti-flicker: carga < 150 ms nunca mostra osso; se o dado chega nesse intervalo, o conteúdo entra **na hora** (o timer é cancelado). Layout reservado, sem salto |
| cross-fade osso → conteúdo | 300 ms (padrão do skeletonizer) | **150 ms** (`BldrRedacted.switchDuration`) | transição visual; o conteúdo já é visível no primeiro frame do fade; não é espera |
| movimento reduzido | osso estático | igual | |

Overrides locais: nenhum `minVisible`/`revealDelay` em telas antes desta revisão.
Agora: `revealDelay: Duration.zero` só em placeholders de **mídia** (GIF/imagem do
exercício, `custom_image_widget`), em que o osso deve aparecer já.

Testes (`test/core/async/bldr_redacted_test.dart`, +7): dado imediato; dado
durante o `revealDelay`; dado após o reveal e antes de 350 ms; sem duração
mínima; `minVisible` explícito ainda funciona; cancelar/religar (respostas
fora de ordem); rebuild não reinicia; dispose com timer pendente.

### C5 — Delays artificiais

| Delay | Diagnóstico | Ação |
|---|---|---|
| `havok_hub.dart` 800 ms após gerar | cosmético: o treino já está em memória (resposta da edge function) e a navegação usa esse dado | **removido** |
| `havok_hub.dart` 3 s (troca de mensagem) | não atrasa nada: só muda o texto enquanto a requisição real roda | mantido |
| `onboarding_completion_screen.dart` 2 × 500 ms | narrativa dos passos **em paralelo** à geração real (até 55 s); o resultado aparece quando `_generate` termina | mantido; **corrigido**: o passo nunca recua depois do resultado |
| Share (300–800 ms), `muscle_visualizer_service`, `exercise_db_rapid_service`, `dashboard.dart:133`, `level_up_modal`, `push_notification_service`, `feedback_screen` | renderização do `RepaintBoundary`, limite de taxa/backoff, pedido de avaliação, animação, retry de token, foco do teclado | mantidos (não são loading) |

### C2/C3 — Conversões

Sem entidades de domínio fictícias: telas com entidade complexa usam
`BldrRedactedRows` / `BldrRedactedCards`
(`lib/design_system/redacted/bldr_redacted_placeholders.dart`) — placeholders
**estruturais** (linhas com avatar/quadrado, cards na altura da tela) sempre
dentro do `BldrRedacted` oficial; não é outro sistema.

| Módulo | Convertidas (Rev 2.0 + 2.1) | Exceções | Pendentes |
|---|---|---|---|
| Home e compartilhados (conquistas, parceria, mapa muscular, imagem) | 4 | 5 (4 CTAs do DS + progresso de "continuar treino") | 0 |
| Treinos (Minha Semana, card da semana, detalhes, criar, fotos, Active Workout) | 3 + 7 | 2 | 0 |
| Nutrição (sheets de busca e refeições salvas) | 3 | 0 | 0 |
| Evolução (medidas, metas, fotos, nutrição) | 1 + 3 | 1 (upload) | 0 |
| Comunidade (ranking, busca, comentários, perfil social, squads, sheets) | 1 + 8 | 0 | 0 |
| Perfil e Configurações (legado e v2) | 5 | 8 (salvar/toggle/foto/paginação) | 0 |
| Integrações (wearable) | 1 | 2 (sync, OAuth WHOOP) | 0 |
| Club, Esportes, desafios, chat, arena, tribunal, notificações | 1 + 24 | 15 | 0 |
| HAVOK (sheet, bibliotecas, memória) | 4 | 6 (gerar/enviar/salvar) | 0 |
| Portal Profissional | 6 | 4 (login/cadastro/salvar/paywall) | 0 |
| Assinatura / checkout | 0 | 4 (gate de pagamento) | 0 |
| Auth e onboarding | 0 | 4 (CTA, geração, progresso) | 0 |

### C7 — Reconciliação final

| Item | Qtde |
|---|---|
| Total inicial (Rev 2.0) | 121 |
| Novas ocorrências | 0 |
| Conversões Rev 2.0 | 6 |
| Conversões Rev 2.1 | 64 (63 dos 73 pendentes + `tribunal_screen`, que a heurística da Rev 2.0 marcara como exceção por engano) |
| Removidos por redundância | 0 (nenhum spinner + osso na mesma operação) |
| Exceções justificadas | 51 (41 da Rev 2.0 + 10 pendentes reclassificados após revisão individual: 8 ações, 2 paginações) |
| Pendentes | **0** |
| HOLD | 0 |

Os 10 reclassificados: `wait_for_confirmation` (reenviar), `goals` (salvar),
`privacy` e `privacy_v2` (salvar), `edit_profile` (foto), `havok_sheet`
(enviando), `esportes_screen` (HAVOK gerando), `bldr_integrations_v2`
(sincronizando) = ação; `follow_list` e `comunidade_screen` = paginação.

### Exceções remanescentes (51)

| Ocorrência | Justificativa |
|---|---|
| `design_system/bldr_auth_v2_components.dart:344` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `design_system/bldr_components.dart:1209` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `design_system/bldr_workout_v2_components.dart:743` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `design_system/bldr_integrations_v2_components.dart:328` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/collective_challenge_detail_screen.dart:1127` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/collective_challenge_detail_screen.dart:1731` | E — progresso real (value) |
| `features/club/presentation/bldr_club/collective_challenge_detail_screen.dart:2007` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/create_checkin_sheet.dart:381` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/plano_performance_detail_screen.dart:212` | E — progresso real (value) |
| `features/club/presentation/bldr_club/comunidade_screen.dart:575` | C — paginação (carregar mais), mantida conforme §0 |
| `features/club/presentation/bldr_club/club_cardio_session_screen.dart:403` | E — progresso real (value) |
| `features/club/presentation/bldr_club/club_cardio_session_screen.dart:451` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/havok/havok_sheet.dart:611` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/trackers/pool_tracker_screen.dart:333` | E — progresso real (value) |
| `features/club/presentation/bldr_club/trackers/tracker_share_screen.dart:595` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/havok/workout_detail_screen.dart:315` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/havok/workout_detail_screen.dart:337` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/corrida/activity_detail_screen.dart:130` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/havok/havok_hub.dart:175` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/havok/recipe_results_screen.dart:74` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/esportes_screen.dart:655` | D — HAVOK gerando estratégia (modal de processamento) |
| `features/club/presentation/bldr_club/club_workout_screen.dart:1540` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/widgets/squad_member_card.dart:147` | E — progresso real (value) |
| `features/club/presentation/bldr_club/corrida/summary_share_screen.dart:149` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/progress/presentation/progress_screen/widgets/photo_progress_widget.dart:432` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/club/presentation/bldr_club/havok/free_workout_screen.dart:120` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/auth/presentation/wait_for_confirmation_screen.dart:107` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/professional_portal/presentation/screens/professional_register_screen.dart:181` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/professional_portal/presentation/screens/professional_login_screen.dart:108` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/subscription/presentation/checkout_screen/widgets/payment_form_widget.dart:132` | F — pagamento/assinatura (gate, nunca por cache) |
| `features/subscription/presentation/checkout_screen/checkout_screen.dart:378` | F — pagamento/assinatura (gate, nunca por cache) |
| `features/subscription/presentation/checkout_screen/checkout_screen.dart:400` | F — pagamento/assinatura (gate, nunca por cache) |
| `features/subscription/presentation/checkout_screen/checkout_screen.dart:732` | F — pagamento/assinatura (gate, nunca por cache) |
| `features/workouts/presentation/workouts_screen/workouts_screen.dart:1103` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/workout_library/presentation/plan_detail_screen.dart:398` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/professional_portal/presentation/screens/workout_plan_editor_screen.dart:175` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/professional_portal/presentation/screens/professional_paywall_screen.dart:141` | F — pagamento/assinatura (gate, nunca por cache) |
| `features/profile/presentation/settings/settings_screen.dart:588` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/hub_v2/follow_list_screen.dart:179` | C — paginação (carregar mais), mantida conforme §0 |
| `features/integrations/presentation/whoop_connect_screen.dart:165` | F — OAuth/conexão do fornecedor |
| `features/profile/presentation/privacy_screen.dart:119` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/hub_v2/edit_profile_screen.dart:421` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/hub_v2/edit_profile_screen.dart:475` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/hub_v2/profile_share_sheet.dart:176` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/settings_v2/integrations_screen.dart:241` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/goals_screen.dart:293` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `features/profile/presentation/privacy_v2/privacy_v2_screen.dart:247` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `shared/presentation/onboarding_completion_screen.dart:213` | D — geração do plano (IA) / progresso do onboarding |
| `shared/presentation/onboarding_flow/onboarding_flow.dart:445` | E — progresso real (value) |
| `shared/presentation/onboarding_flow/widgets/navigation_buttons_widget.dart:73` | D — ação do usuário (botão/salvar/enviar/compartilhar/sincronizar) |
| `widgets/continue_workout_card.dart:140` | E — progresso real (value) |

### Performance

Sem medição instrumentada (sem perfil em release nesta etapa). Medido por
teste: o conteúdo real aparece **no mesmo frame** em que `loading` vira
`false`, em qualquer momento (antes: até 350 ms de espera); HAVOK abre o treino
800 ms antes. Não declaramos ganho percentual.

### Testes e builds

Suíte 1004 verdes (+21 nesta revisão: 7 do componente, 7 dos placeholders,
7 do card da Home). `dart analyze lib`: 0 erros, 863 issues (baseline).
Build iOS (simulador): **SUCCEEDED**. APK Android debug: **gerado**.

### QA físico (complemento)

1. Rede rápida: nenhuma tela mostra osso; nada "pisca".
2. 3G: osso com a forma da tela em Club (treinos, desafios, chat, ranking,
   arena, tribunal), HAVOK (bibliotecas, memória), Portal, Perfil legado,
   Configurações, sheets de Nutrição e Comunidade, Active Workout (início e GIF).
3. O conteúdo aparece assim que chega (sem segurar o osso).
4. Gerar treino no HAVOK: abre o treino logo depois da resposta.
5. Onboarding: passos avançam e nunca voltam; resultado assim que pronto.
6. Ações continuam com indicador no botão; paginação com o indicador pequeno.
