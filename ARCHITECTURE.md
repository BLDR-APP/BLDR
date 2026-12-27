# Arquitetura BLDR — Guia de Migração para Clean Architecture

> Status: **Migração concluída (Fases 0–8), exceto o Portal Profissional**
> (adiado a pedido — falta extrair `domain/` dele). Estrutura final: features em
> `lib/features/`, telas cross-feature em `lib/shared/presentation/`,
> `lib/presentation/` extinto. Dívidas registradas na tabela e nas notas.
>
> Dívidas conhecidas da Fase 3:
> - `features/nutrition/presentation/mappers/legacy_ui_maps.dart` é TRANSITÓRIO:
>   converte entidades para os maps que os widgets internos de nutrição ainda
>   renderizam. Remover quando MealTimelineWidget, DailyNutritionOverviewWidget e o
>   modal forem tipados.
> - `firebase_nutrition_search_widget.dart` ainda consulta o Firestore diretamente
>   (stream em tempo real + capitalização própria da query, diferente da busca do
>   catálogo, que usa CAIXA ALTA). Unificar exige decidir o padrão de capitalização
>   da base `alimentos`.
> - `firebase_nutrition_service.dart` legado foi REMOVIDO na Fase 3.
>
> Nota: o `lib/services/auth_service.dart` legado ainda existe porque os services e
> telas de features não migradas (dashboard, progress, club, profile) dependem dele.
> Será removido quando essas features migrarem. As telas do fluxo de auth já não o
> importam; código novo deve usar os use cases de `features/auth/`.
> O app permanece funcional durante toda a migração: código legado e código novo convivem.

## Estrutura alvo (por feature)

```
lib/
  core/
    di/injection.dart      → registro de dependências (get_it)
    errors/failure.dart    → falhas padronizadas
    errors/result.dart     → Result<T> (sucesso/falha sem exceção)
    async/                 → SwrCache/SwrStateMixin (Redacted Loading)
    toast/                 → fila global de toasts
    constants/             → constantes compartilhadas
  design_system/           → componentes visuais v2 (ver §Rebranding v2)
  theme/                   → AppTheme + bldr_tokens.dart
  features/
    <feature>/
      domain/
        entities/          → classes tipadas, sem dependência de Supabase/Firebase
        repositories/      → interfaces (contratos) dos repositories
        usecases/          → um caso de uso por operação de negócio
      data/
        datasources/       → acesso cru a Supabase/Firestore/APIs externas
        models/            → DTOs com fromJson/toJson, estendem as entities
        repositories/      → implementações das interfaces do domain
      presentation/
        screens/
        widgets/
        controllers/       → ChangeNotifier/Provider; nada de lógica de dados
  models/                  → (legado) migrar para features/<x>/domain/entities
  services/                → (legado) migrar para features/<x>/data
  presentation/            → (legado) migrar para features/<x>/presentation (Fase 8)
  shared/presentation/     → telas cross-feature que NÃO pertencem a uma única
                             feature (dashboard, splash, onboarding)
```

> **Nota sobre a ordem:** as telas são migradas em duas etapas. Primeiro a
> *dependência* (a tela passa a falar com use cases em vez de services) — feito
> fase a fase. Depois o *movimento físico* do arquivo para a pasta da feature —
> concentrado na Fase 8, para não misturar renames com rewire nos diffs e porque
> algumas telas só têm destino claro depois que suas features migram.

## Regras (valem a partir de agora)

1. **Código novo não chama `XService.instance`.** Resolva via `getIt<T>()` ou receba a
   dependência pelo construtor.
2. **UI não conhece Supabase/Firestore.** Telas e widgets só falam com use cases /
   controllers. Imports de `supabase_flutter` ou `cloud_firestore` só em `data/`.
3. **Dados atravessam camadas tipados.** `Map<String, dynamic>` só existe dentro de
   `data/` (parse na borda). Domain e presentation usam entities.
4. **Erros viram `Failure`.** Datasources capturam exceções e repositories retornam
   `Result<T>` (`lib/core/errors/`). Nada de `throw Exception('...$error')` atravessando
   camadas.
5. **Direção de dependência:** `presentation → domain ← data`. O domain não importa nada
   de fora (nem Flutter, idealmente).
6. **Cada feature migrada ganha testes** de unidade nos use cases (repository mockado).

## Fluxo de uma chamada (exemplo alvo — Workouts)

```
WorkoutsScreen
  → WorkoutsController (ChangeNotifier, via Provider)
    → GetWorkoutTemplates (use case, via getIt)
      → WorkoutRepository (interface do domain)
        → WorkoutRepositoryImpl (data)
          → SupabaseWorkoutDatasource  → Supabase
          → ExerciseDbDatasource       → ExerciseDB API
```

## Ordem de migração

| Fase | Escopo | Status |
|------|--------|--------|
| 0 | Limpeza (arquivos " 2"), chave Stripe p/ config | ✅ |
| 1 | DI (get_it), Failure/Result, este documento | ✅ |
| 2 | Auth (piloto): login, cadastro, OTP, senha | ✅ |
| 3 | Nutrition (catálogo/diário no Firestore + XP no Supabase) | ✅ |
| 4a | Workouts: domain + data (repositories delegam ao WorkoutService — strangler) | ✅ |
| 4b | Workouts: rewire das 5 telas/widgets (workouts, weekly plan, create, active, banner/dashboard card) | ✅ |
| 4c | Dissolver WorkoutService em datasources (pendente: 5 widgets de dashboard/progress o usam — migram na Fase 5) | ⬜ |
| 5 | Progress (medidas + água) + Achievements — strangler sobre Progress/AchievementService; telas de progress/dashboard/achievements rewiradas | ✅ |
| 6a | BLDR Club: domain/data (strangler; reutiliza entidades de Workouts) + telas triviais (hub, cardio, progresso) | ✅ |
| 6b | BLDR Club: telas grandes (workout/create, ativo/banner, comunidade, detalhe de desafio, ranking, esportes) | ✅ |
| 6c | Cauda do Club: corrida GPS, HAVOK, notificações, perfil público, arenas/squads/tribunal. `ArenaRepository`/`HavokRepository` transitórios (linhas cruas, telas consomem o contrato direto — tipar depois). Resta só o canal realtime de XP no hub | ✅ |
| 7 | Subscription (Stripe/Apple via `SubscriptionRepository`) + versão do app; notificações classificadas como infra (ficam como services via DI). Portal profissional adiado a pedido | ✅ (exceto portal) |
| 8 | Telas movidas para `features/<x>/presentation/` e `shared/presentation/` (dashboard, splash, onboarding); todos os imports internos convertidos para `package:`. `lib/presentation/` não existe mais | ✅ |

## Notas específicas do projeto

- **Nutrição usa dois backends**: catálogo de alimentos no **Firestore** (`alimentosDB`,
  via `FirebaseNutritionService`) e diário/refeições do usuário no **Supabase**. A
  migração da Fase 3 esconde isso atrás de `FoodRepository` + `NutritionDiaryRepository`.
- **Exercícios têm duas origens**: biblioteca interna (Supabase `exercises`) e ExerciseDB
  (RapidAPI). O enriquecimento feito hoje dentro do `WorkoutService` vira responsabilidade
  do repository na Fase 4.
- `lib/features/professional_portal/` e `lib/features/club/` já seguem parcialmente o
  layout de features — usar como referência de destino, completando o `domain/`.
- Configuração client-safe via `--dart-define-from-file` (lida por
  `String.fromEnvironment` no `main.dart`); os JSONs locais `dart_defines.*.json`
  são ignorados e não são assets.

## Mini-player global — treino pausado (2026-08-20)

`BldrMiniPlayer` é um `Positioned` pill inserido no Stack de `BldrScreen`
(em `lib/design_system/bldr_components.dart`), acima da navbar (`bottom: 140`).
O estado é gerenciado por `WorkoutSessionProvider` (ChangeNotifier registrado
no `MultiProvider` do `main.dart`).

```
active_workout_screen / club_active_workout_screen
  → _finishWorkout(): sessionProvider.setPausedWorkout(null)

active_workout_card_widget (Dashboard)
  → após load: sessionProvider.setPausedWorkout(firstPaused)

BldrMiniPlayer (Consumer<WorkoutSessionProvider>)
  → isVisible == true → exibe pill com nome e progresso
  → tap "Retomar": provider.hide() → push rota → .then(() => provider.show())
```

Fontes dos dados: `GetPausedWorkouts` use case → `PausedWorkoutSummary`
(entidade com `id, name, source, startedAt, totalExercises, completedExercises`).
Novos arquivos:
- `lib/shared/providers/workout_session_provider.dart`
- `lib/shared/presentation/widgets/bldr_mini_player.dart`

## Apple Watch — arquitetura atual (2026-08-09)

```
iPhone (Flutter)                       Watch (SwiftUI)
────────────────────                   ──────────────────────────────
WatchService                           WatchViewModel (WCSession)
  sendWorkoutState() ─────────────────▶ processarDados() → WorkoutTabView
  sendRunState()     ─────────────────▶ processarDados() → RunTabView (.connected)
  watchActions stream◀─────────────── sendMessage(concluir_serie / finalizar_treino / acao_corrida)

Corrida autônoma (Watch sem iPhone):
  AutonomousRunManager                 RunTabView (.autonomous)
    HKWorkoutSession (wake lock + FC)    AutonomousRunView
    HKLiveWorkoutBuilder (HR stream)     Text(startDate, .timer) ← @Published startDate
    CLLocationManager (GPS)
    Timer (elapsed)
    UserDefaults(group.com.bldr.fitness) ← saveRunDataLocally()

Sincronização pós-corrida:
  WatchViewModel.syncPendingRuns()  ─── session.transferFile() ──▶ AppDelegate (WCSessionDelegate)
  WatchService._listenForRunMessages()  messageStream { type: run_synced, key }
  AppDelegate "com.bldr.fitness/appgroup" MethodChannel
    getAppGroupValue(key) → JSON string
    removeAppGroupValue(key)
  WatchService._processRunFromAppGroup() → SaveRunActivity use case

LiveActivity (iPhone → Lock Screen / Dynamic Island):
  RunLiveActivityService.start/update/pause/resume/end()
    live_activities plugin → ActivityKit → BLDRWorkoutActivity.swift
      activityType == "run" → BLDRRunActivity.swift views
      activityType != "run" → BLDRWorkoutActivity.swift views
```

**Entitlements Watch:** `com.apple.developer.healthkit` + App Group `group.com.bldr.fitness`.
**Info.plist Watch:** gerado via `GENERATE_INFOPLIST_FILE = YES`; usage descriptions em `INFOPLIST_KEY_*` no `project.pbxproj`.
**watchOS SDK:** `WATCHOS_DEPLOYMENT_TARGET = 26.0` (Xcode 26). `HKWorkoutSession` e `HKLiveWorkoutBuilder` exigem watchOS 26+ no Xcode 26 SDK — deployment alinhado. Hápticos migrados de `WKInterfaceDevice.current().play()` para `.sensoryFeedback()` (SwiftUI, watchOS 10+). `WCSessionDelegate` marcado com `@preconcurrency` (Swift 6 + `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`).

## Regra de timezone — timestamps salvos no Supabase (2026-08-21)

Todo `DateTime` serializado para o banco **deve usar `.toUtc().toIso8601String()`**.
`DateTime.now().toIso8601String()` sem `.toUtc()` salva a hora local sem offset;
o Supabase interpreta colunas `timestamptz` sem offset como UTC, causando defasagem
do fuso (ex.: BRT = -3h → `completed_at` 3h antes do `started_at`).

Arquivos corrigidos em 2026-08-21: `workout_service.dart`, `club_workouts_service.dart`,
`payment_service.dart`, `supabase_club_datasource.dart`, `havok_repository_impl.dart`,
`club_repositories_impl.dart`, `photo_progress_widget.dart`, `create_arena_screen.dart`.

Registros históricos com `completed_at < started_at` foram corrigidos via migration
(`completed_at + INTERVAL '3 hours'` em `user_workouts` e `club_user_workouts`).

## Rebranding v2 e Profile & Settings V2 (até 2026-12-25)

Camada visual nova sem mudar a arquitetura: telas v2 compõem tokens
(`lib/theme/bldr_tokens.dart`, seções v2 por área) e componentes de
`lib/design_system/`. Regras permanentes (detalhes no `CLAUDE.md` e no
`docs/redesign/DESIGN_SYSTEM.md`):

- **Carregamento:** Redacted Loading — `SwrCache`/`SwrStateMixin`
  (`lib/core/async/`) + `BldrRedacted`. Estados operacionais (assinatura,
  treino ativo, HAVOK) sempre revalidados (`SwrTtl.realtime`).
- **Toasts:** fila global (`lib/core/toast/`) montada no `builder` do
  `MaterialApp`; conquistas e conectividade entram na mesma fila.
- **Divider oficial** (`BldrOfficialDivider`) e **campos com camada única**
  (`BldrInputDecoration.bare`). Causa do "campo dentro de campo": o
  `inputDecorationTheme` global define `enabledBorder`/`focusedBorder`/
  `filled`, que vencem `border: InputBorder.none`. O tema não foi alterado;
  `AppTheme.darkInputDecorationTheme()` é usado também pelos testes.
- **Telas legadas convivem** com as v2 (`settings/` × `settings_v2/`,
  `privacy_screen` × `privacy_v2/`); a navegação atual aponta para as v2.

## Wearables — tela universal (decisão oficial)

```
WearableManagementScreen(provider)            ← única tela (Figma 158:131)
  → GetWearableIntegrations (use case)
      → WhoopRepository · GarminRepository · AppleHealthAccess
  → WearableIntegration (domínio: estado, dados, auth OAuth/HealthKit)
  → WearableIdentity (nome, ícone, descrição por provedor)
```

Provedor novo = entrada no enum + mapper + identidade; a tela não muda.
Garmin: OAuth2 PKCE (`garmin-auth`) e recepção por PUSH
(`garmin-activities`, migration 043). OAuth: redirect HTTPS
`garmin-oauth-callback` (sem JWT; state de uso único) → 302 fixo para
`bldr://garmin/callback?result=…`; troca única em `_shared/garmin_connect.ts`.
Rev 2.1 (local, não publicado): tokens em `_shared/garmin_tokens.ts`
(`ensureFreshToken` com UPDATE condicionado a `updated_at`; `disconnectGarmin`
classificado — 401 nunca conta como revogação); PUSH durável em
`_shared/garmin_ingest.ts` (grava em `bldr_club.garmin_push_events` → 200 →
processa em `EdgeRuntime.waitUntil`, retomada sem cron; migration 046 em
proposta). Home: `HomeWearableSection` + `HomeWearableRegistry` (WHOOP
primeiro, extras na ordem do registro, "Conectar" por último; card Garmin
atrás de `garminHomeCardEnabled = false`). Ver
`docs/integrations/WEARABLE_INTEGRATION_CAROUSEL.md` e
`docs/integrations/GARMIN_REMEDIATION_LOG.md`. Dívidas: publicação (046 +
3 funções + portal), `delete-user-account` ainda no `deleteRegistration`
legado, branding D09 pendente de aprovação.
Rev 2.2: renovação sob **lease** (`refresh_lease_id/until`; só o detentor
chama a Garmin); claim atômico `garmin_claim_push_events` (SKIP LOCKED,
lease 5 min, backoff, `dead`); `?mode=drain` com `x-cron-secret` para
recuperar sem novo PUSH (agendamento em HOLD); guard `disconnected`; teste
SQL isolado (PGlite) em `supabase/tests/garmin_046_migration_test.ts`.
Dívida: commits `feb70b9`/`7d0d7c7` não compilam o app (histórico mantido). Publicado em 2026-12-26: migration 046 (`supabase/migrations/20261226000046_garmin_durable_push.sql`), garmin-auth v6, garmin-oauth-callback v4, garmin-activities v5; endpoints do portal ainda não cadastrados. Rev 2.3 (publicada em 2026-12-26): PUSH autenticado por IP de origem (`cf-connecting-ip`) + `garmin-client-id` (`_shared/garmin_webhook_auth.ts`); nenhuma credencial na URL, porque a Garmin descarta a query string. Rev 2.4: eventos `simulated` (Data Generator) nunca normalizados; cron pg_cron drain/stuck/purge (migration 047); exclusão de conta revoga Garmin via `disconnectGarmin`. Rev 2.5 (2026-12-26): normalização ativa (simulação off); estresse/passos em `dailies`; migration 048 `wearable_ai_consents` (consentimento de IA por provedor/finalidade, RLS do dono); card Garmin da Home com dados reais (`GarminHomeCardSection`, flag de build `GARMIN_HOME_CARD`); `GarminAnalyticsEngine` (BAE determinístico, sem IA) espelhado em `gerar-resposta-havok/analytics/garmin.ts`; Garmin entra no HAVOK como `HealthProvider` do registro existente atrás do AI Compliance Gate (`garminAiGate`, fail-closed; flags `HAVOK_GARMIN_AI`, `GARMIN_AI_CONTRACT_AUTHORIZED`, `GARMIN_AI_ALLOWED_PROVIDERS`, `GARMIN_AI_POLICY_VERSION`); turno com Garmin não grava memória. Decisão contratual em `docs/integrations/GARMIN_FINAL_RELEASE.md` §2. Rev 2.5.1: `havok_messages.garmin_derived` (049) tira respostas derivadas de Garmin do contexto após revogação e do resumo da thread.
**Auditoria oficial (2026-12-26, `docs/integrations/GARMIN_TECHNICAL_AUDIT.md`):** dívidas — sem refresh de token (DELETE registration falha silenciosamente após 24 h), PUSH sem guarda do bruto nem substituição de resumos atualizados, `/user/*` fora do path `partner-gateway` documentado, e a pilha de wearables da Home lê só o WHOOP (Configurações usa `GetWearableIntegrations`: duas fontes de verdade). Polar, COROS e Fitbit "Em breve".

## Apple Health — leitura ampliada (Rev. 1.1)

```
AppleHealthExpandSheet (só autorização) → use cases apple_health_read_usecases.dart
  → AppleHealthReader (domain) → AppleHealthReaderImpl (data)
    → HealthKitService (Dart) → MethodChannel bldr/healthkit
      → AppDelegate.swift → HealthKitService.swift (extensão só leitura)
```

Mesma integração dos métodos antigos (FC ao vivo, kcal do dia, treinos,
gravação de calorias), que ficaram intocados. Único consumidor (25/12/2026):
"Ampliar acesso" na tela do Apple Health (adaptação mínima sem frame),
que só pede autorização dos grupos Sono e recuperação, Composição corporal
e Atividade; nada é lido nem guardado. 40 tipos de leitura
(3 antigos + 37 novos), pedidos por subconjunto e só leitura. Proibido,
sem autorização: ligar a consumidores, coletar automaticamente, persistir,
sincronizar ou compartilhar. Textos de permissão em `Info.plist` + `{pt-BR,en,it}.lproj/InfoPlist.strings`
(target Runner). Catálogo: `docs/profile/APPLE_HEALTH_DATA_CATALOG.md`.

**Build iOS:** compilar pelo Xcode ou `xcodebuild … -destination
'generic/platform=iOS Simulator'` **sem** `-sdk iphonesimulator` — o SDK
forçado vale também para o target do Watch e o asset catalog dele falha
("AppIcon did not have any applicable content"). Resolvido em 25/12/2026
sem tocar nos assets.

## Assinaturas — RevenueCat oficial, Stripe legado

```
ClubPaywallSheet
  → CheckClubPurchaseEligibility (BL-25, antes de qualquer compra)
      → GetPlanOverview → resolvePlanOverview(legado Stripe, RevenueCat,
                                              ResolveClubAccess)
  → RevenueCatService.purchasePackage   (flag REVENUECAT_BILLING_ENABLED)
PlanSubscriptionScreen → GetPlanOverview · RestoreClubPurchases
```

- `ResolveClubAccess` é a fonte canônica do acesso; `PlanOverview` nunca a
  contradiz.
- Com RevenueCat ligado (release), o app não oferece Stripe; o Stripe
  permanece para gerenciamento dos assinantes legados (`stripe-webhook`).
  Corte no servidor para builds antigos: HOLD (BL-28).
- Restaurar compras nunca passa pela proteção contra duplicidade.
- Detalhes: `docs/integrations/REVENUECAT_STRIPE_TRANSITION.md`.

## Edge Functions — segurança

- Crons autenticam por `x-cron-secret` (`_shared/cron_auth.ts`); a transição
  sem header foi encerrada (sem header → 401).
- Exclusão de conta (`delete-user-account`) com reautenticação pelo
  provedor; flag `ACCOUNT_DELETE_REQUIRE_REAUTH` pendente (BL-18).
- B13 (service_role exposta): rotação planejada para o build de lançamento
  (BL-01, `docs/profile/B13_DEPENDENCY_REGISTER.md`).

## Deep Link Registry — scheme `bldr` (2026-12-25)

Android separa deep links do app (MainActivity, filtros por host) dos
retornos OAuth (CallbackActivity do flutter_web_auth_2 4.1.0, path exato).
Sem filtro genérico `bldr`: um host novo precisa entrar aqui e no manifest.
iOS: `CFBundleURLSchemes = bldr` (sem filtro por host).

| Host / path | Finalidade | Origem | Android |
|---|---|---|---|
| `login-callback` | Retorno do OAuth do Supabase Auth (login social) | `supabase_auth_datasource.dart`, `auth_service.dart` | MainActivity |
| `email-confirmation` | Confirmação de e-mail do Supabase Auth | telas de cadastro/login | MainActivity |
| `invite/<code>` | Convite de squad/arena (compartilhado em texto) | `arena_details_screen.dart`, `squad_settings_screen.dart` | MainActivity (sem rota no app: só abre o app) |
| `workout/start/<id>`, `workout/confirm` | Widget iOS e Live Activity | `BLDRWidgets.swift`, `live_activity_service.dart`, `main.dart` | MainActivity |
| `whoop/callback` | OAuth WHOOP | `whoop-auth`, `whoop_connect_screen.dart` | CallbackActivity |
| `garmin/callback` | Retorno do `garmin-oauth-callback` | `_shared/garmin_connect.ts` | CallbackActivity |

Notificações push não usam deep link (roteiam por `data.type`).
`strava-auth` (local, não publicado) usa `bldr://auth`/`bldr://` — fora do
registro. Não auditados (sem acesso): URLs de redirecionamento do Supabase
Auth no Dashboard, templates de e-mail, BLDR Admin, campanhas e
configurações remotas.

## Dívidas novas (2026-12-25)

- **BL-39 (2026-12-26) — treino do dia com linha órfã:** excluir um template anula `template_id` (FK `ON DELETE SET NULL`) e mantém o nome. Agora é um estado reconhecido: `TodayWorkoutResolver.isUnavailable` (regra única) → `TodayWorkoutState.unavailable` na Home, card equivalente no Hub, tag na Minha Semana; o widget iOS só usa treino com ID. Exclusão avisa os dias vinculados (`GetTemplatePlanUsage`). Falha do `GetWeekPlan` é erro, não plano vazio. Ver `docs/workouts/TODAYS_WORKOUT_CONSISTENCY_AUDIT.md` Rev 2.0.
- **Rev 2.1 (2026-12-26):** exclusão de template = 1 DELETE (exercícios por `ON DELETE CASCADE`, atômico). `club_template_id` é text sem FK (proposta não aplicada em `docs/workouts/proposals/`). `BldrRedacted`: `minVisible` 0 (sem duração mínima), `revealDelay` 150 ms (anti-flicker, não atrasa dado), cross-fade 150 ms; placeholders estruturais em `design_system/redacted/bldr_redacted_placeholders.dart` (sempre dentro do `BldrRedacted`). Inventário de loading em `docs/redesign/REDACTED_LOADING_V1.md` Rev 2.1.

- `club_paywall_sheet.dart` ainda lê `SupabaseService` direto para
  pré-preencher o formulário Stripe legado.
- Testes rodam com `TZ=UTC` (B20 ainda aberto).

Backlog oficial: `docs/redesign/BACKLOG_FUNCIONAL.md`.

## Suporte — Feedback no Admin novo (25/12/2026)

Sheet v2 Relatar problema (158:128) nas três opções de Suporte; `send-feedback`
v17 grava em `public.feedback` do Admin novo com secrets próprios
(`ADMIN_FEEDBACK_*`), sessão validada no servidor e anexo no bucket privado
do Admin. Detalhes: `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md`.
Pendente: teste ponta a ponta autenticado e exibição na Central (BL-02).

## Authentication V2 (25/12/2026)

- Telas 18:13–18:18 do Figma `Gvw6WpZygS8RrocoqjFMyR` sobre o MESMO
  contrato de auth (SDK, payload `full_name`, redirects, listener social,
  destino onboarding/dashboard via `AuthNavigator`).
- Cadastro confirmado por OTP nativo (`VerifySignupOtp`, `verifyOTP signup`);
  link legado `bldr://email-confirmation` mantido para builds antigos
  (template com código + link — BL-29).
- Nova senha só com `RecoveryGrant` + sessão de recuperação.
- BL-19: `apple-revoke-token` revoga o SIWA com o `authorization_code` da
  reautenticação (só em memória), best-effort antes de `delete-user-account`.
- Dívidas: BL-29 (template), BL-30 (registro do aceite), BL-31 (política
  de senha), BL-32 (QA físico). Docs: `docs/authentication/`.
- Final Remediation (25/12/2026, `FINAL_REMEDIATION.md`):
  - Username opcional = metadado `requested_username`, aplicado por
    `PendingUsernameListener` (raiz do app) via RPC
    `claim_requested_username` (migration 044, não aplicada) ou fallback
    RLS + UNIQUE; nunca sobrescreve. Perfil nasce no onboarding (produção
    não tem trigger em `auth.users`).
  - E-mail lembrado: `RememberedEmailStore` (data), salvo no login, limpo no
    logout explícito/exclusão.
  - `DeleteAccount` orquestra revogação Apple (status
    `AppleRevocationStatus`) + exclusão; código Apple ligado ao UID;
    servidor valida o `sub` do `id_token`. C3.4 em BL-38.
  - OTP de cadastro: `OtpType.email`.
  - BL-37: trigger `user_profiles_lock_role` (migration 045, aplicada em
    26/12/2026) ignora `role` vindo de anon/authenticated; `service_role`
    e postgres seguem alterando.
  - RPC `claim_requested_username` (migration 044) aplicada em 26/12/2026.
  - Testes SQL isolados: `supabase/tests/` (PGlite).

- **HAVOK Analytics V3 (Fase 12, 2026-12-26):** o BAE em Dart continua como
  referência. A Edge Function usa um espelho TS
  (`gerar-resposta-havok/analytics/`) com equivalência verificada pelas
  fixtures comuns (`test/fixtures/analytics_equivalence/`, testes Dart e
  Deno). Está atrás de `HAVOK_ANALYTICS_V3` (OFF): com a flag desligada, o
  comportamento é idêntico. Dívida: duas implementações a manter em
  sincronia (procedimento no ADR); `workoutAnalytics()` legado continua no
  `index.ts` até a V3 virar padrão. ADR:
  `docs/redesign/ADR_HAVOK_ANALYTICS_V3.md`.
- **HAVOK memória (BL-43) e rollout V3 (2026-12-26):** `memory_policy.ts`
  valida no servidor as propostas de memória (evidência da mensagem atual,
  dedupe, sensível, prazo) sobre a mesma `havok_memories`; V3 com modos
  OFF/INTERNAL/GLOBAL. Ver `docs/redesign/HAVOK_MEMORY.md`.
- **QA v66 (2026-12-27):** progressão só com identidade confiável
  (`exerciseIdentity`); status Garmin pelo cliente de serviço.
- **BAE smoke test (2026-12-26):** `ToolResult.history` carrega datas,
  origem FREE/CLUB, última sessão e progressão sem tocar `metrics`
  (equivalente ao Dart). Período vem da mensagem.
- **Garmin → BAE → HAVOK interno (2026-12-26):** composição determinística
  no servidor (`garmin_internal.ts`), exibida em `HavokGarminInsightCard`.
  Perguntas Garmin são respondidas pelo BAE sem o modelo (`garmin_answer.ts`,
  gravadas `garmin_derived`). O modelo nunca recebe dados Garmin.
  Consentimento interno separado (migration 050 aplicada).
- **HAVOK refinamento final (2026-12-26):** `response_repair.ts` evita que
  campos acessórios derrubem a resposta (422 agora logado com `requestId`);
  `BldrMarkdownText` próprio (sem dependência/WebView, sem HTML).
- **HAVOK QA 01 (2026-12-26):** `gerar-resposta-havok/context_policy.ts`
  adiciona contexto temporal local, plano de hoje, cobertura de treinos e a
  política de precedência/capacidades a todo turno (legado e V3), sem novo
  motor analítico. `verify_jwt`: produção `false` (validação própria via
  `auth.getUser`), `config.toml` ainda `true` — alinhar em mudança separada.
- **Esportes V2 (2026-12-27):** nova feature `sports` com tabelas
  `bldr_club.{match_sessions, round_sessions, sport_schedule,
  route_favorites}` (RLS própria, migrations 051/052). Entrada única pela aba
  Esportes do Workout HUB; a rota `esportesScreen` virou redirecionamento (o
  gating CLUB fica no WorkoutsScreen). Mapas em `flutter_map` + CARTO (sem
  Mapbox). Dívida: mostradores grandes limitados ao degrau 32. Ver
  `docs/redesign/ESPORTES_V2.md`.
- **Splash V2 (2026-12-27):** vídeo de abertura substituído pela splash
  animada do Figma (`BldrAnimatedSplash`, ~960 ms, GPU) com splash nativa
  #080808 no mesmo quadro inicial. Bootstrap em paralelo; espera vira
  skeleton da Home (`BldrHomeSkeleton`). Ver `docs/redesign/SPLASH_V2.md`.
- **HAVOK v2 (2026-12-27):** limite grátis (3/dia) decidido no servidor
  (429), por contador próprio `bldr_club.havok_daily_quota` escrito só pelo
  `service_role`. `havok_messages` não serve de contador: o dono pode apagar.
  Assinante: `user_subscriptions` (Stripe + espelho RevenueCat) e
  confirmação no RevenueCat antes de bloquear; falhas liberam. Receita do
  chat vai ao diário via `LogMeal` (alimento em memória com macros por
  100 g). Exercícios do HAVOK sem match no catálogo não geram mais 422: o
  app busca na ExerciseDB por `search_en` e cai para `free_name`. Ver
  `docs/redesign/HAVOK_V2.md`.

## Onboarding V2 (27/12/2026)

- Telas não acessam mais o Supabase no onboarding: a conclusão passa por
  `CompleteOnboarding` → `OnboardingRepository.completeOnboarding`, que
  grava também `target_weight_kg`.
- Regras (unidades, peso alvo, prazo, exclusividade de foco muscular e
  lesões, fórmula nutricional) são puras em
  `features/onboarding/domain/onboarding_v2_rules.dart`.
- Contrato do `onboarding_data` só ganhou chaves aditivas
  (`preferred_units`, `target_weight`, `muscle_focus_all`).
- `ClubPaywallSheet` ganhou `continueFreeLabel` (opcional; demais chamadas
  inalteradas). Dívida: trocar pelo Paywall V2 quando chegar à `main`.

## HAVOK — polimento pós-QA (27/12/2026)

- Estados Pensando/Digitando no `HavokSheet` (`HavokReplyPhase`); "Parar"
  descarta a resposta só na tela (o servidor já gravou e contou).
- Sinais do card "Cruzando seu contexto" saem do mesmo contexto enviado à
  edge function (`havok_thinking_signals.dart`) — nada inventado.
- `BldrV2TopEdgePanel`: painel com borda dourada só na curva superior.
