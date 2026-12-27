# Guia da Nova Estrutura — Onde Encontrar as Coisas

> Guia prático do dia a dia. A explicação conceitual e o histórico da migração
> estão no [ARCHITECTURE.md](ARCHITECTURE.md).

## O mapa em 30 segundos

```
lib/
  main.dart                ← inicialização (Firebase, Supabase, Stripe, DI)
  core/                    ← infraestrutura compartilhada
    di/injection.dart      ← registro de TODAS as dependências (get_it)
    errors/                ← Failure e Result<T>
    async/                 ← SwrCache + SwrStateMixin (Redacted Loading)
    toast/                 ← fila global de toasts (ToastHost/Controller)
    connectivity/          ← estado online/offline
    constants/             ← constantes (ex.: onboarding)
  features/                ← o app, dividido por assunto
    <feature>/
      domain/              ← entidades + contratos + use cases (regras de negócio)
      data/                ← implementações que falam com Supabase/Firebase
      presentation/        ← TELAS e widgets da feature
  shared/presentation/     ← telas que usam várias features ao mesmo tempo
  shared/providers/        ← ChangeNotifiers globais (WorkoutSessionProvider)
  routes/app_routes.dart   ← rotas nomeadas (não mudou)
  theme/                   ← AppTheme + bldr_tokens.dart (tokens fase 1 e v2)
  design_system/           ← componentes v2 (sheets, divider oficial, inputs,
                             redacted, toasts, cards por área)
  widgets/                 ← widgets globais reutilizáveis (não mudou)
  services/                ← LEGADO: hoje são "datasources" internos dos
                             repositories. Não chamar de telas novas.
  models/                  ← LEGADO: modelos antigos (ex.: subscription_plan)
```

## "Quero mexer na tela X" — tabela de localização

| Tela | Onde está agora |
|---|---|
| Login / Cadastro / OTP / Nova senha / Confirmação de e-mail | `lib/features/auth/presentation/` (v2: `login_screen/`, `sign_up_screen/`, `v2/verify_email_screen.dart`, `v2/forgot_password_screen.dart`, `v2/pending_username_listener.dart`, `login_screen/widgets/verify_otp_screen.dart`, `create_new_password_screen.dart`; componentes em `lib/design_system/bldr_auth_v2_components.dart`; regras em `domain/auth_validators.dart`; status em `domain/entities/auth_v2_outcomes.dart`; e-mail lembrado em `data/datasources/remembered_email_store.dart`) |
| Nutrição (diário, modal de comida, busca, água) | `lib/features/nutrition/presentation/nutrition_screen/` |
| Treinos (lista, criar, treino ativo, plano semanal, banner) | `lib/features/workouts/presentation/workouts_screen/` |
| Treinos — widgets compartilhados (confirmação de exclusão com vínculos do plano, BL-39) | `lib/features/workouts/presentation/widgets/` |
| Redacted — placeholders estruturais (linhas/cards) para usar dentro do `BldrRedacted` | `lib/design_system/redacted/bldr_redacted_placeholders.dart` |
| Progresso (medidas, gráficos, relatório) | `lib/features/progress/presentation/progress_screen/` |
| Conquistas (toast, provider, galeria) | `lib/features/achievements/presentation/achievements/` |
| BLDR Club (tudo: treinos, comunidade, ranking, arenas, corrida, HAVOK…) | `lib/features/club/presentation/bldr_club/` |
| Paywall BLDR CLUB (RevenueCat) | `lib/features/subscription/presentation/paywall/club_paywall_sheet.dart` |
| Checkout legado (redireciona ao paywall com RevenueCat) | `lib/features/subscription/presentation/checkout_screen/` |
| Profile HUB v2 | `lib/features/profile/presentation/hub_v2/` |
| Configurações v2 (+ Notificações e Idioma) | `lib/features/profile/presentation/settings_v2/` |
| Plano e assinatura (158:135) | `lib/features/profile/presentation/settings_v2/plan_subscription_screen.dart` |
| Integrações (158:129) | `lib/features/profile/presentation/settings_v2/integrations_screen.dart` |
| Wearables disponíveis + tela universal de wearable (158:130/131) | `lib/features/integrations/presentation/wearables/` |
| Suporte — sheet Relatar problema (158:128) | `lib/features/profile/presentation/settings_v2/report_problem_sheet.dart` |
| Apple Health — "Ampliar acesso" (sheet por grupo, só autorização) | `lib/features/integrations/presentation/wearables/apple_health_expand_sheet.dart` |
| Metas | `lib/features/profile/presentation/goals_screen.dart` |
| Privacidade V2 | `lib/features/profile/presentation/privacy_v2/` |
| Feedback (legado; "Relatar problema" ainda abre aqui) | `lib/features/profile/presentation/feedback_screen.dart` |
| Comunidade v2 | `lib/features/community/presentation/hub_v2/` |
| Nutrição v2 (sheets) | `lib/features/nutrition/presentation/nutrition_screen/widgets/v2/` |
| Workout Library | `lib/features/workout_library/presentation/` |
| Perfil / drawer (legado) | `lib/features/profile/presentation/profile_drawer/` |
| Portal profissional | `lib/features/professional_portal/presentation/screens/` |
| **Dashboard** | `lib/shared/presentation/dashboard/` (seção de wearables: `wearables/` — `HomeWearableSection`, `HomeWearableRegistry`, `GarminHomeProvider`; ver `docs/integrations/WEARABLE_INTEGRATION_CAROUSEL.md`) |
| **Splash** | `lib/shared/presentation/splash_screen/` |
| **Onboarding** | `lib/shared/presentation/onboarding_flow/` (V2: etapas 01–09) + `onboarding_completion_screen.dart` (10–11); regras em `lib/features/onboarding/domain/onboarding_v2_rules.dart` — ver `docs/redesign/ONBOARDING_V2.md` |
| **Mini-player (treino pausado)** | `lib/shared/presentation/widgets/bldr_mini_player.dart` |
| **Estado global de treino pausado** | `lib/shared/providers/workout_session_provider.dart` |

Dashboard, splash e onboarding ficam em `shared/` porque consomem várias
features ao mesmo tempo — não pertencem a nenhuma delas.

## Anatomia de uma feature (exemplo: workouts)

```
lib/features/workouts/
  domain/
    entities/              ← WorkoutTemplate, WorkoutSession, WorkoutSet…
                             (classes puras, sem Supabase, sem Flutter)
    repositories/          ← INTERFACES: o que a feature sabe fazer
    usecases/              ← uma classe por operação (StartWorkout, CompleteSet…)
  data/
    datasources/           ← queries cruas ao Supabase
    models/                ← conversão map ↔ entidade (WorkoutModels)
    repositories/          ← implementação das interfaces do domain
  presentation/
    workouts_screen/       ← as telas
    mappers/legacy_ui_maps.dart ← conversores TEMPORÁRIOS entidade→map
                             para widgets antigos (não usar em código novo)
```

## Como uma tela busca dados (o padrão)

```dart
// 1. importe o DI e os use cases da feature
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart';

// 2. chame o use case e trate o Result
final result = await getIt<GetWorkoutTemplates>()();
result.fold(
  onSuccess: (templates) => setState(() => _templates = templates),
  onFailure: (failure) => _showError(failure.message), // mensagem já em pt-BR
);
```

Regras de ouro:
- **Nunca** `Supabase.instance` ou `XService.instance` dentro de tela.
- Usuário logado: `getIt<GetCurrentUser>()()` (feature auth).
- Erro nunca é string crua: é `Failure` com `message` pronto para exibir.

## Onde estão as regras de negócio (exemplos)

| Regra | Arquivo |
|---|---|
| XP por refeição + bônus diário (4 refeições) | `features/nutrition/domain/usecases/nutrition_usecases.dart` (`LogMeal`) |
| Fim de duelo (fechar + notificar vencedor/perdedor) | `features/club/data/repositories/challenge_repository_impl.dart` (`checkActiveDuel`) |
| Cálculo de macros (regra de 3 por 100g) | `features/nutrition/domain/entities/macro_nutrients.dart` |
| Salvar corrida (registro + XP) | `features/club/` (`saveRun` no `ClubWorkoutRepository`) |
| Checagem de versão mínima | `features/app_version/domain/app_version_repository.dart` |
| Acesso ao BLDR CLUB (canônico) | `features/subscription/domain/usecases/resolve_club_access.dart` |
| Estado do plano (Stripe legado + RevenueCat) | `features/subscription/domain/rules/plan_overview.dart` |
| Bloqueio de assinatura duplicada (BL-25) | `features/subscription/domain/usecases/subscription_usecases.dart` (`CheckClubPurchaseEligibility`) |
| Estado de cada wearable (WHOOP, Garmin, Apple Health) | `features/integrations/domain/usecases/wearable_integration_usecases.dart` |
| Leitura ampliada do Apple Health (sem consumidores) | `features/integrations/domain/usecases/apple_health_read_usecases.dart` + `ios/Runner/HealthKitService.swift` |
| Exclusão de conta (avisos por canal) | `features/profile/domain/rules/account_deletion_rules.dart` |

## Imports

Tudo dentro de `lib/` usa **imports absolutos**:
`import 'package:bldr_fitness/features/.../arquivo.dart';`
Não use mais imports relativos (`../../...`) — evita quebrar quando um arquivo muda de pasta.

## E a pasta `lib/services/`?

É **legado em extinção**. Os services que sobraram (workout, club_workouts,
progress, achievement, payment, user, auth…) são usados **somente por dentro
dos repositories** (estratégia "strangler"). Para o seu dia a dia:

- Precisa de um dado? Procure o **use case** na feature. Se não existir,
  adicione método no repository da feature — não chame o service da tela.
- `NotificationService` / `PushNotificationService` são infraestrutura de
  dispositivo e continuam como serviços (via `getIt`).

## Padrões obrigatórios das telas novas

- **Carregamento:** `SwrStateMixin` + `BldrRedacted` (sem spinner de tela
  inteira para leitura) — `docs/redesign/REDACTED_LOADING_V1.md`.
- **Visual v2:** tokens em `theme/bldr_tokens.dart`, componentes em
  `design_system/`, ícones Tabler, `BldrV2Sheet`/`BldrV2ConfirmDialog`,
  `BldrOfficialDivider`, `BldrInputDecoration.bare` para campos com moldura
  externa.
- **Textos:** `.arb` em pt/en/it.

## iOS nativo

- `ios/Runner/HealthKitService.swift` + `AppDelegate.swift` (canal
  `bldr/healthkit`); textos de permissão em `ios/Runner/Info.plist` e
  `ios/Runner/{pt-BR,en,it}.lproj/InfoPlist.strings`.
- App do relógio: `ios/Watch Watch App/`. Abrir sempre
  `ios/Runner.xcworkspace`; não compilar com `-sdk iphonesimulator`.

## Edge Functions (Supabase)

`supabase/functions/<nome>/index.ts`; código compartilhado em
`supabase/functions/_shared/` (cron com segredo, FCM, Garmin, exclusão de
conta, preferências de notificação). Deploy uma por vez — ver `CLAUDE.md`.

HAVOK: `gerar-resposta-havok` (`index.ts` + `havok_v2.ts` + `context_policy.ts`, contexto temporal/precedência — QA 01; `memory_policy.ts`, formação de memórias — BL-43; `response_repair.ts`, correções seguras pré-V2; `analytics/garmin_internal.ts` + `analytics/garmin_answer.ts`, Garmin interno; `analytics/smoke_regression_test.ts`, regressões do smoke test). App: `havok_garmin_insight_card.dart`. App: `havok_memory_labels.dart`, `design_system/bldr_markdown.dart`. Sugestões no app: `havok/havok_suggestions.dart`. Analytics V3
(espelho TS do BAE, flag `HAVOK_ANALYTICS_V3`, OFF) em
`gerar-resposta-havok/analytics/`. As fixtures compartilhadas com o Dart
ficam em `test/fixtures/analytics_equivalence/`. Ver
`docs/redesign/ADR_HAVOK_ANALYTICS_V3.md`.

Garmin: `garmin-auth` (JWT: start/status/disconnect), `garmin-oauth-callback`
(redirect HTTPS da Garmin, sem JWT, state de uso único → 302 para
`bldr://garmin/callback`), `garmin-activities` (PUSH; auth em `_shared/garmin_webhook_auth.ts`: IP + `garmin-client-id`). Conclusão do OAuth
única em `_shared/garmin_connect.ts`. Rev 2.5: consentimento de IA em
`public.wearable_ai_consents` (048); card da Home em
`lib/shared/presentation/dashboard/wearables/garmin_home_card_section.dart`;
BAE Garmin em `lib/features/analytics/domain/services/garmin_analytics_engine.dart`
(espelho TS `gerar-resposta-havok/analytics/garmin.ts`, com o AI Compliance
Gate); fixture `test/fixtures/analytics_equivalence/garmin.json`.

Deep links `bldr://` (hosts e Activity Android): Deep Link Registry em
`ARCHITECTURE.md`. Manifest: `android/app/src/main/AndroidManifest.xml`.

## Para criar uma feature nova

1. Crie `lib/features/<nome>/{domain,data,presentation}`.
2. Entidades e interface do repository no `domain/`.
3. Datasource + implementação no `data/`.
4. Registre tudo em `lib/core/di/injection.dart`.
5. Telas em `presentation/`, consumindo só use cases.
6. Testes em `test/features/<nome>/` com repository fake (exemplos prontos em
   `test/features/auth/` e `test/features/nutrition/`).

## Dívidas conhecidas (não estranhe ao encontrar)

- `mappers/legacy_ui_maps.dart` em algumas features: conversores temporários
  entidade→map para widgets ainda não tipados.
- `ArenaRepository` (Club) trafega maps crus e as telas o consomem direto,
  sem use cases — tipagem pendente.
- `bldr_club_screen.dart` mantém um canal realtime do Supabase (XP ao vivo).
- Portal profissional ainda não tem camada `domain/` (adiado a pedido).
- Telas legadas convivem com as v2 (ex.: `settings/` × `settings_v2/`,
  `privacy_screen.dart` × `privacy_v2/`); a navegação atual usa as v2.
- `club_paywall_sheet.dart` ainda lê `SupabaseService` direto para
  pré-preencher o formulário Stripe legado.

Backlog oficial: [docs/redesign/BACKLOG_FUNCIONAL.md](docs/redesign/BACKLOG_FUNCIONAL.md).

Detalhes e status por fase: [ARCHITECTURE.md](ARCHITECTURE.md).

## Esportes V2 (27/12/2026)

- Feature `lib/features/sports/` (domain/data/presentation). Hub:
  `presentation/sports_hub_screen.dart`, aberto só pela aba Esportes do
  Workout HUB (`SportsEntry` para pedidos vindos de rota/push).
- Trackers V2 continuam em `features/club/presentation/bldr_club/trackers/`
  (Round Timer, Match), com componentes em
  `design_system/bldr_sports_tracker_components.dart`.
- Detalhes, permissões e desvios: `docs/redesign/ESPORTES_V2.md`.

## Splash & Loading V2 (27/12/2026)

- `AppLoader` (`lib/main.dart`) mostra `BldrAnimatedSplash` enquanto o
  bootstrap roda; `SplashScreen` resolve o destino com o skeleton da Home.
  Ver `docs/redesign/SPLASH_V2.md`.

## HAVOK v2 (27/12/2026)

- Chat: `features/club/presentation/bldr_club/havok/havok_sheet.dart` com
  `design_system/bldr_havok_v2_components.dart` (tokens
  `BldrHavokChatColorsV2`). Estados Pensando/Digitando e sinais reais em
  `havok_thinking_signals.dart`; resposta finalizada, cards de resumo 50/50 e "Continuar conversa" nos
  componentes v2 (`HavokV2InsightGrid`, `HavokV2ContinueButton`); Memória em `havok_memory_sheet.dart`
  (`showHavokMemorySheet`); painel com borda só no topo:
  `BldrV2TopEdgePanel` (`bldr_v2_sheet.dart`).
- Domínio: `club/domain/entities/havok_v2.dart` (quota, receita, refeições,
  foto), `club/domain/usecases/havok_v2_usecases.dart` (`LogHavokRecipe`,
  `ResolveHavokExercises`), `club/domain/repositories/havok_exercise_catalog.dart`.
- Servidor: `gerar-resposta-havok/quota.ts` e `artifacts_v2.ts`; migration
  053. Ver `docs/redesign/HAVOK_V2.md`.
