# Profile & Settings V2 — Auditoria técnica (P0)

Read-only. Data: 2026-12-25. Base: `6938d87` (main). Baseline:
`dart analyze lib` 889 issues / 0 erros; `TZ=UTC flutter test test/features test/core` 678 ok.

> Dev = PROD: `SUPABASE_URL` idêntica em `dart_defines.dev.json` e
> `dart_defines.release.json`. Qualquer mudança no Supabase é de produção, e
> por isso todo SQL e toda Edge Function deste front fica **versionado e
> aguardando aplicação manual**.

## 1. Matriz de funcionalidades

| Item | Origem hoje | Estado | Observação |
|---|---|---|---|
| Foto, nome, username, e-mail, telefone | `UserService.instance` em `profile_screen.dart:178`; upload em `Images/{uid}/profile.ext` (:488-560) | Operacional | Violação CLAUDE.md pré-existente (serviço na tela) |
| XP, nível, ranking | `Supabase.instance` direto em `profile_screen.dart:222-252` | Operacional | Violação pré-existente |
| Conquistas | `Supabase.instance` em `profile_screen.dart:269-273` | Operacional | Violação pré-existente |
| Treinos / tempo | `GetConsolidatedWorkoutHistory` | Operacional | — |
| Streak atual | `GetCurrentStreak` (`workout_usecases.dart`) | Operacional | Dias com treino concluído (pessoal + Club, até 200 cada), no fuso do usuário (`UserTimezoneRepository`, padrão UTC), contando de hoje para trás; para no primeiro dia sem treino. Se hoje ainda não teve treino, o valor é 0 |
| Melhor streak | — | **Não existe** | Dá para calcular com o mesmo conjunto de dias. Limite: histórico de até 200+200 treinos; acima disso o valor é "pelo menos N" |
| Evolução de peso | `GetMeasurements` / `GetMeasurementProgress` | Operacional | — |
| Seguidores / seguindo (contagem) | RPC `follow_counts` (`20261118000034`), exclui bloqueios nos dois sentidos | Operacional se a RPC estiver aplicada | Usada pela Comunidade v2 |
| Listas de seguidores / seguindo | — | **Não existe** | Precisa de RPC nova com a mesma regra de bloqueio (`follow_list`) |
| Perfil público | `CommunitySocialProfileScreen(userId)`, rota `/bldr-club/perfil-publico` | Operacional | — |
| Deep link de perfil | `main.dart:298-330` só trata `bldr://workout/*` | **Não existe** | Sem Associated Domains nem página web. Um link `bldr://` não abre para quem não tem o app → **não gerar Profile Link** (§2) |
| Bio | Migration `20261118000035` (bio ≤ 160, NOT VALID), `fetchSocialProfile` já lê `bio` | **Aplicação em prod não confirmada** | `UserProfile` não tem bio. Validação abaixo |
| Privacidade | `privacy_screen.dart` via `GetPrivacySettings`/`SavePrivacySettings` | Operacional, Clean | Só visual a migrar |
| Bloqueio | `community_blocks` (RLS própria) + `blockUser` | Operacional | — |
| Editar perfil | `edit_profile_dialog_widget.dart` (nome, e-mail, telefone, username com disponibilidade) | Operacional | Diálogo fase 1 |
| Metas | `goals_screen.dart` (`GetUserGoals`, ritmo Leve/Moderado/Agressivo, tolerância `macroKcal <= cal + 50`) | Operacional | — |
| Idioma | `language_selector_sheet.dart` | Operacional | Sheet fase 1 |
| Feedback | `feedback_screen.dart` → `send-feedback` → tabela `feedback` do **Supabase de Gestão (BLDR Admin)**; prints no bucket `feedback-screenshots` | Operacional | `tipo` aceita `bug`, `sugestao`, `reclamacao`, `outro` → "Enviar feedback" = `outro`, **sem mudar o backend** |
| Central de ajuda | e-mail `suporte@bldrapp.com.br` | Operacional | — |
| Sair | `AuthService.instance.signOut()` na tela | Operacional | Violação pré-existente |
| Excluir conta | `AuthService.instance.deleteUserAccount()` → `delete-user-account` | Operacional, com lacunas | §6 |
| Onboarding | rota `onboardingFlow` | Operacional | — |
| Notificações | toggle único `notifications_enabled` + `fcm_token` | Operacional | §3 |

## 2. Profile Share

- **Profile Card:** viável só no cliente (render → PNG → `share_plus`), com dados
  que o próprio usuário já vê. Respeita privacidade: usa nome de exibição/foto
  conforme `PrivacySettings`.
- **Profile Link:** não há destino que funcione para quem recebe o link
  (sem universal links, sem página web, handler `bldr://` só de treino).
  Criar isso exige `com.apple.developer.associated-domains` (entitlement, não
  autorizado neste front) e hospedagem do `apple-app-site-association`.
  **Classificação: Pendente de infraestrutura externa.** O share de texto atual
  fica mantido.

## 3. Notificações — inventário

| Emissor | Tipo | Filtro hoje | Categoria proposta |
|---|---|---|---|
| `NotificationService.scheduleRestNotification` (local, canal `rest_timer_channel`) | Local, agendada | Nenhum | Descanso |
| `PushNotificationService` (FCM foreground → local `bldr_push_channel`) | FCM | `notifications_enabled` no servidor | conforme `data.category` |
| `send-push` (BLDR Admin / Gestão; auth `GESTAO_WEBHOOK_SECRET`; modos all/user/segment) | FCM | `notifications_enabled = true` em all/segment; **não em `user`** | definida pelo Admin (`category` no payload) |
| `enviar-lembrete` (cron externo; "Hora de Treinar!") | FCM | `notifications_enabled` | Treino |
| `enviar-hidratacao` (cron externo) | FCM | `notifications_enabled` | Hidratação |
| `bldr-club-notifier` (webhook de `bldr_club.notifications`; auth `BLDR_CLUB_WEBHOOK_SECRET`) | FCM | **nenhum** (só token) | pelo `type`: social → Comunidade; ranking/streak/levelUp → Progresso; demais → Comunidade |
| `whoop-webhook`, arena cron, wearable confirmation, community notifications (inserts em `bldr_club.notifications`) | via notifier | — | idem |
| HAVOK | sem push hoje | — | HAVOK (reservada) |
| Live Activity (treino ativo) | Operacional | — | **Transacional**, fora das preferências |

- `enviar-lembrete` e `enviar-hidratacao` **não validam chamador** (sem
  Authorization). Qualquer um com a URL pode disparar envio em massa. Risco
  individual, registrado no B13 register.
- Crons: só `arena_deadline_cron` está no repo. Os que chamam
  `enviar-lembrete`/`enviar-hidratacao` foram criados fora do repo (painel).
- Transacional/segurança (não filtráveis): Live Activity, confirmação de
  série, e-mails de auth e mensagens de segurança da conta.

### Proposta (implementada localmente, P4)

Tabela `public.notification_preferences (user_id pk, workout, rest, progress,
community, hydration, havok bool default true, updated_at)`, com RLS por dono.
O mestre continua sendo `user_profiles.notifications_enabled`: desligá-lo
suspende os opcionais sem apagar as categorias. Função
`public.notification_allowed(uid, category)` (security definer, só
service_role) usada pelos emissores. No cliente, Descanso é filtrado localmente
antes de agendar.

## 4. Apple Health

### 4.1 Histórico (git)

`git log -p -S` em `HealthKitService.swift`, `health_kit_service.dart`,
`Info.plist` e `Runner.entitlements`:

| Commit | Data | Mudança |
|---|---|---|
| `52282a8` | initial | `HKWorkoutSession` no app do Watch |
| `d1de589` | 2026-08-27 | Canal `bldr/healthkit`: leitura `heartRate`, `activeEnergyBurned`; escrita `activeEnergyBurned`; `NSHealthShare`/`NSHealthUpdate` adicionadas |
| `48176c8` | 2026-08-31 | **+ leitura `workoutType`** (`fetchRecentWorkouts`) |
| `bfd5147`, `e29ef35` | — | Info.plist sem mudança de Health |

**Diagnóstico:** nenhuma permissão HealthKit foi removida no rebranding. O
pacote `health` nunca esteve no `pubspec`. O app sempre pediu só três tipos.
Se algum dado "sumiu", a causa não está nas permissões. Os candidatos são
consumidor ou UI, por exemplo a linha Apple Health dos Ajustes.

### 4.2 Matriz de permissões

| Tipo | Identificador HK | Suporte | Plataforma | Ler | Escrever | Antes | Agora | Proposto | Finalidade | Consumidores | Persistência | Deps | Privacidade | Classe |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Frequência cardíaca | `HKQuantityTypeIdentifierHeartRate` | canal nativo | iOS | ✔ | — | ✔ | ✔ | ✔ | FC ao vivo no treino | `active_workout_screen`, `club_active_workout_screen` | não persiste | — | sensível | REQUIRED |
| Energia ativa | `HKQuantityTypeIdentifierActiveEnergyBurned` | nativo | iOS | ✔ | ✔ | ✔ | ✔ | ✔ | kcal do dia / gravar kcal do treino | `nutrition_progress_widget`, treino | write no Saúde | — | média | REQUIRED |
| Treinos | `HKWorkoutType` | nativo | iOS | ✔ | — | ✔ (48176c8) | ✔ | ✔ | Importar atividade ao post | `canonical_health_reader_impl`, `community_feed_repository_impl` | posts | — | média | REQUIRED |
| Treinos (escrita) | `HKWorkoutType` | nativo (Watch) | watchOS | — | ✔ watch | ✔ | ✔ | ✔ | Sessão do Watch | app Watch | Saúde | — | média | RELEVANT |
| Passos | `StepCount` | não implementado | iOS | — | — | — | — | — | — | — | — | — | baixa | FUTURE |
| Sono, HRV, FC de repouso | `SleepAnalysis`, `HeartRateVariabilitySDNN`, `RestingHeartRate` | não implementado | iOS | — | — | — | — | Rodada 2 (Recovery) | dedup com WHOOP | — | — | P5 | sensível | FUTURE |
| Peso / composição | `BodyMass` | não implementado | iOS | — | — | — | — | avaliar | Medidas | — | — | P5 | sensível | FUTURE |
| Android Health Connect | — | sem pacote | Android | — | — | — | — | — | — | — | — | — | — | UNSUPPORTED |

- `NSHealthShareUsageDescription`/`NSHealthUpdateUsageDescription` existem
  só em pt-BR, no `Info.plist`. Não há `InfoPlist.strings` en/it. **Lacuna de
  localização.** Corrigir exige editar Info.plist e strings, o que não está
  autorizado aqui; fica para a Rodada 2.
- O entitlement `com.apple.developer.healthkit` e o `background-delivery`
  estão presentes. `background-delivery` não tem consumidor (não existe
  `enableBackgroundDelivery`): permissão a mais, avaliar remoção na Rodada 2.
- Dedup: treinos do Saúde e da WHOOP/Garmin vão para posts por caminhos
  diferentes (`detectRecentWearableActivity`). Não há chave comum de dedup.
  Fica para a P5.
- Violação pré-existente: `settings_screen` e `club_active_workout_screen`
  instanciam `HealthKitService()` direto.

## 5. Matriz comercial (RevenueCat / Stripe)

| Ponto | Implementação | Situação |
|---|---|---|
| iOS aquisição | RevenueCat (`revenue_cat_sdk_gateway.dart`): `configure(appUserID)`, `logIn`, `getOfferings`, `purchase`, `restorePurchases` | Operacional se `REVENUECAT_BILLING_ENABLED` |
| `app_user_id` | = UID do Supabase (`configure(..appUserID = appUserId)` / `logIn(uid)`) | OK |
| `logOut` | **Não chama** `Purchases.logOut()` (`revenue_cat_service.dart:35`). Só limpa o contexto local | Risco de compartilhar cliente entre contas no mesmo aparelho. Mitigado pelo `logIn` no próximo login |
| Android aquisição | Stripe (`club_paywall_sheet.dart:303-334`, `create-subscription*`) | DEPRECATED ACQUISITION após P7 |
| Android RevenueCat | chave `REVENUECAT_ANDROID_PUBLIC_SDK_KEY` suportada no config. Operação depende de produtos na Play | **Não confirmado** (decisão P7) |
| Webhook RC | `revenuecat-webhook` (Authorization + assinatura, RPC de entitlement) | Atualiza acesso no Supabase |
| Webhook Stripe | `stripe-webhook` (`constructEventAsync`; `user_subscriptions`) | LEGACY REQUIRED |
| `verify-apple-receipt`, `apple-revenuecat-migration` | migração Apple legada → RC | LEGACY REQUIRED durante o cutover |
| `validate-coupon` | cupom Stripe | DEPRECATED ACQUISITION |
| Resolução de acesso | `ResolveClubAccess`: RC ativo concede acesso; legado Apple/Stripe preservado até prova de inativo | OK |
| Assinatura dupla | Stripe ativo + compra RC são possíveis (o paywall não bloqueia) | **Risco** → P7 |
| Restore | iOS RC `restorePurchases` | OK |

## 6. Exclusão de conta

`delete-user-account`: cancela a assinatura Stripe ativa (:35-60), apaga o
customer e chama `auth.admin.deleteUser` (:69). Lacunas:

1. Sem reautenticação: nem senha, nem Apple, nem Google.
2. Sem revogação do token Apple (`/auth/revoke`). É exigência da App Store
   para contas criadas com Sign in with Apple.
3. Sem tratamento RevenueCat. A assinatura da loja continua ativa: o usuário
   precisa cancelar na App Store, e o app não avisa.
4. Cascatas dependem das FKs `on delete cascade` de cada tabela. Não
   auditadas uma a uma; Storage (`Images/{uid}`) não é apagado.

→ **P7** (Rodada 2). Na Rodada 1 só o visual do diálogo muda; o fluxo fica
preservado.

## 7. Integrações

| | Conexão | Sync | Desconexão | Estado |
|---|---|---|---|---|
| WHOOP | OAuth `FlutterWebAuth2` (scheme `bldr`) → `whoop-auth`; `ConnectWhoop` | `whoop-sync`, `whoop-webhook`, `whoop-refresh`, `whoop-workouts` | `DisconnectWhoop` | Operacional |
| Garmin | `garmin-auth`, `garmin-activities`; `bldr_garmin_card.dart` | parcial | — | Parcial (P5) |
| Apple Health | canal nativo (§4) | sob demanda | — (iOS não revoga pelo app) | Operacional |
| Strava | `strava-auth` | — | — | Sem UI |

## 8. Infraestrutura e B13

- `send-push` usa `FIREBASE_*`; os outros usam `FCM_*`. São dois conjuntos de
  secrets para o mesmo projeto.
- Proposta B13 em `docs/redesign/pendente/20261117000032_b13_tribunal_notification_vault.sql`
  (**não aplicar**). A Vault já é usada em `20260829000016`.
- Ver `B13_DEPENDENCY_REGISTER.md` e `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md`.

## 9. Plano de aplicação manual (resumo)

1. `20261225000040_follow_list.sql`: listas de seguidores (P1).
2. Conferir/aplicar `20261118000035` (bio) com a query de validação (P2).
3. `20261225000041_notification_preferences.sql`: tabela, RLS, função (P4).
4. Deploy de `bldr-club-notifier`, `send-push`, `enviar-lembrete` e
   `enviar-hidratacao` com filtro de categoria (P4).

A ordem, as validações e o rollback estão no guia de deploy.


## Complemento (estabilização rev. 2.0)

Revalidação, privacidade, streak, Profile Link, matriz Apple Health e
RevenueCat/Stripe: `STABILIZATION_R1.md`.


## Rev. 1.1 — RevenueCat pré/pós-rebranding

Sem mudança de regra operacional; detalhes em `docs/integrations/REVENUECAT_STRIPE_TRANSITION.md` §1.

## Suporte — Feedback no Admin novo (25/12/2026)

Sheet v2 Relatar problema (158:128) nas três opções de Suporte; `send-feedback`
v17 grava em `public.feedback` do Admin novo com secrets próprios
(`ADMIN_FEEDBACK_*`), sessão validada no servidor e anexo no bucket privado
do Admin. Detalhes: `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md`.
Pendente: teste ponta a ponta autenticado e exibição na Central (BL-02).
