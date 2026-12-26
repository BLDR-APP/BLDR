# Profile & Settings V2: log de implementação (Rodada 1)

| Fase | Commit | Resumo |
|---|---|---|
| P0 | `31a582d` | Auditoria técnica complementar (somente leitura): `TECHNICAL_AUDIT.md` |
| P1/P2 | `b93219e` | HUB, melhor streak, seguidores, Profile Card, Editar Perfil com bio; migration 040 |
| P3/P4 | `61ecfe6` | Configurações v2, Integrações, Notificações (geral + 6), Idioma; migration 041; filtros nas Edge Functions |
| P6 | `cf67bdf` | Metas v2 com sheets; subtitle no `BldrV2Sheet` |
| Docs | (este commit) | Spec, log, paridade, guia de infraestrutura, registro B13 |

Todos os commits são locais. **Nenhum push** (§15.1 manda não fazer push e
§17 autoriza: aguardando decisão do responsável).

## Validação

| Verificação | Baseline | Final |
|---|---|---|
| `dart analyze lib` | 889 issues, 0 erros | 883 issues, 0 erros (−6 da Metas antiga) |
| `TZ=UTC flutter test test/features test/core` | 678 | 752 (+74 do Profile V2), todos passando |

Screenshots automáticos (widget test, prefixo `auto_`) em `checkpoints/P1`,
`P2`, `P3`, `P4` e `P6`, em 440/320 e com textScaler 1,3. Ainda não há
`simulator_` nem `device_`.

## Notas técnicas

- `StreakRules.summarize` usa aritmética de calendário (segura com horário de
  verão). `GetCurrentStreak`, já existente, subtrai `Duration(days: 1)`, o que
  pode errar na virada do horário de verão. É pré-existente e não foi alterado.
- `bldr-club-notifier` passou a respeitar `notifications_enabled` (antes não
  respeitava). É uma mudança de comportamento intencional, que só vale após o
  deploy.
- O `deno check` das Edge Functions acusa 5 erros `TS18046` (`err` unknown) que
  já existiam nos originais. Nenhum erro novo.
- Arquivos do responsável não incluídos em nenhum commit: `pubspec.yaml` e
  `ios/Runner.xcodeproj/project.pbxproj`.


## Estabilização da Rodada 1 (handoff rev. 2.0) — 25/12/2026

Detalhes e classificação dos problemas: `STABILIZATION_R1.md`. Infra:
`INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` rev. 2.

| Commit | Conteúdo | Push |
|---|---|---|
| `da4eb8f` (R1) | 5 commits da Rodada 1 | enviados a `origin/main` no início da etapa |
| `31de6f3` | 040 rev. 2, 041 rev. 2, `_shared` (cron_auth, fcm, preferências, reminder_cron, streak), 4 Edge Functions, 17 testes Deno | enviado junto com o próximo |
| `499e75a` | Divider oficial, paginação de seguidores, Descanso por usuário, sync no login, testes de streak/DST | sim |
| `b881383` | Privacidade V2 (183:121), switch `soft`, regra do Divider no CLAUDE.md/DESIGN_SYSTEM | sim |
| (este) | Documentação da estabilização | sim |

Validação final: `dart analyze lib` 883 issues / 0 erros (igual ao
baseline); `TZ=UTC flutter test test/features test/core` 775 aprovados
(baseline 752); `streak_rules_dst_test` também em `TZ=America/New_York`;
`deno check` das 4 funções + `_shared` sem erros (os 5 TS18046 antigos foram
resolvidos); `deno test` 17/17.

Screenshots de widget test (prefixo `auto_`, não são validação em aparelho):
`docs/profile/checkpoints/STAB/auto_privacy_{440,320,440_ts13,320_ts13}.png`.

Pendências de QA físico: Privacidade V2, paginação de seguidores, Divider
oficial nas telas da R1, sheets v2 (`BldrV2Sheet`), notificações reais após o
deploy.

## Ajustes finais (rev. 1.2) — 25/12/2026

- Migration 042 `public_identity` (identidade pública, busca, filtro do feed).
- `PublicIdentityDatasource` + troca de 8 leituras (Comunidade e CLUB).
- `GetCurrentStreak`: aritmética de calendário; 2 testes de regressão DST.
- `config.toml`: `verify_jwt = false` nos dois Crons (igual à produção).
- Supabase CLI verificada (v3.2.0, vínculo `vhxwujoymxkxyiognual`); guia de
  infra §9 com ordem de implantação. Nada aplicado remotamente.
- Validação: analyzer 883 / 0 erros; Flutter 784 (775 + 9); Deno 17.

## Rev. 1.2 + adendo — implantação e Rodada 2 (25/12/2026)

Implantação (Supabase CLI, projeto `vhxwujoymxkxyiognual` confirmado):
1. Migrations aplicadas uma a uma com `supabase db query --remote -f`: 040,
   041, 042, 043. Verificação: objetos presentes; anon sem acesso; policy
   "Permitir Leitura CRM" intacta.
2. Secrets novos (só nomes): `CRON_SECRET`, `CRON_AUTH_TRANSITION`,
   `BLDR_CLUB_WEBHOOK_SECRET`, `GARMIN_WEBHOOK_TOKEN`. Gerados localmente com
   `openssl rand`, gravados no Vault (`cron_secret`,
   `BLDR_CLUB_WEBHOOK_SECRET`, `GARMIN_WEBHOOK_TOKEN`) e nas Edge Functions
   via `--env-file` temporário apagado em seguida. Nenhum secret existente
   alterado. (A CLI não decifra o Vault: `permission denied` — por isso a
   geração local.)
3. Webhook `send-bldr-push` recriado (mesma URL, evento, timeout) com o
   Bearer novo; definição anterior guardada fora do repo até a validação.
4. Deploy individual: `enviar-lembrete`, `enviar-hidratacao`,
   `bldr-club-notifier`, `send-push`, `garmin-auth`, `garmin-activities`,
   `delete-user-account`. `verify_jwt` conferido.
5. Crons 1 e 2: só o header `x-cron-secret` (lido do Vault em tempo de
   execução) foi acrescentado; horários e timeout inalterados.
6. Validação sem disparo: header errado → 401 (crons); sem auth → 401
   (notifier, send-push, garmin-*, delete); secret correto + payload vazio →
   400 no notifier (autenticou sem enviar).

Diferenças em relação ao plano: secrets gerados localmente (não no Vault);
`delete-user-account` publicada com a exigência de reautenticação desligada
(flag) para não travar builds antigos; `config.toml` alinhado à produção
(`verify_jwt = false`) também em `delete-user-account` e `garmin-activities`.

Rodada 2: P5 (Garmin completo até o limite das credenciais; Integrações com
estado real; Apple Health documentado + mudanças nativas pedidas); P7
(reautenticação, aviso de assinatura, backend da exclusão); P8 (suítes,
checklists, backlog canônico `docs/redesign/BACKLOG_FUNCIONAL.md`).

## P5/P7 rev. 1.1 — Figma e navegação (25/12/2026)

Sem operação remota. Frames lidos pelo MCP do Figma: 158:129, 158:130,
158:131, 158:135 (contexto + screenshot) e 158:128, 158:133, 158:134,
158:136 (screenshot, auditoria). Assets baixados do Figma: logo do plano
(`assets/images/v2/plan_club_logo.jpg`) e 7 ícones de provedor
(`assets/images/v2/icons/wearable_*.svg`). Strings novas `pv2_int_*`,
`pv2_wear_*` e `pv2_planv2_*` em pt/en/it, só acrescentadas (sem reformatar
os .arb). Testes: `test/features/profile/plan_integrations_v2_test.dart` (47
testes: regras, navegação, estados, layout 320/440 × 1,0/1,3). Screenshots:
`docs/profile/checkpoints/P5P7_v11/`.

## Design System — campos de entrada com camada única (25/12/2026)

Causa: `inputDecorationTheme` global com `filled`/`enabledBorder`/
`focusedBorder`; `border: InputBorder.none` não os anula. Solução:
`BldrInputDecoration.bare` aplicado em 21 campos (18 arquivos); foco do
Metas passou para a moldura externa (158:133). `AppTheme` ganhou
`darkInputDecorationTheme()` (mesmos valores, só extraído) e o harness dos
testes passou a usá-lo. Teste: `test/features/profile/input_single_layer_test.dart`
(8 testes; a versão anterior falha em 6). Screenshots antes/depois:
`docs/profile/checkpoints/INPUTS_before/` e `INPUTS_after/`. Sem operação
remota, sem mudança de regra de negócio.

## Rev. 1.1 — RevenueCat, Stripe legado e Apple Health (25/12/2026)

- Auditoria RevenueCat `270d0cd`→`HEAD`: só leitura adicionada em
  `_mapCustomerInfo`; acesso idêntico. Sem regressão.
- Stripe: aquisição já inalcançável no app com RevenueCat; servidor mantido
  (BL-28, HOLD). BL-25: `CheckClubPurchaseEligibility` no paywall.
- HealthKit: +37 tipos de leitura sob demanda (`AppleHealthReader`, 5 use
  cases, métodos Swift novos). Escrita, permissões antigas e consumidores
  intocados. Info.plist/InfoPlist.strings pendentes (responsável).
- Testes: +24 (877 no total). Sem operação remota.

## Native Completion & Final Stabilization (25/12/2026)

- **Antes:** textos do HealthKit citavam só FC (leitura) e "treinos e
  calorias" (escrita, impreciso); sem EN/IT; build completo dado como
  bloqueado pelo AppIcon do Watch.
- **Agora:** `Info.plist` com textos fiéis aos usos atuais + `CFBundleLocalizations`;
  `InfoPlist.strings` pt-BR/EN/IT no target Runner (`project.pbxproj`: variant
  group, Resources, knownRegions; alteração local do responsável
  `objectVersion` preservada fora do commit). Entitlements intocados.
- **Watch AppIcon:** erro exato "The stickers icon set, app icon set, or icon
  stack named "AppIcon" did not have any applicable content" em
  `CompileAssetCatalogVariant thinned`. Causa: o comando usava `-sdk
  iphonesimulator`, que força o SDK em todos os targets; o `actool` do Watch
  rodou com `--platform iphonesimulator`. Asset (`1024.png` 1024×1024,
  universal/watchOS, desde `d1de589` de 27/08/2026) e target corretos;
  nenhuma alteração neles.
- **Build:** `xcodebuild … -destination 'generic/platform=iOS Simulator'`
  → BUILD SUCCEEDED; `HealthKitService.swift` e `AppDelegate.swift`
  compilados (arm64 e x86_64) sem erros; único aviso no `AppDelegate.swift:23`
  é preexistente. Bundle com `pt-BR/en/it.lproj` e o app do Watch.
- Pagamentos: nenhuma alteração. Testes 877 ✅; analyzer 0 erros.
- Incidente corrigido na hora: um script esvaziou o `project.pbxproj` local;
  restaurado de HEAD + `objectVersion = 54` (hash idêntico ao original,
  `d217bec`) antes de qualquer commit.

## Suporte — Feedback no Admin novo (25/12/2026)

Sheet v2 Relatar problema (158:128) nas três opções de Suporte; `send-feedback`
v17 grava em `public.feedback` do Admin novo com secrets próprios
(`ADMIN_FEEDBACK_*`), sessão validada no servidor e anexo no bucket privado
do Admin. Detalhes: `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md`.
Pendente: teste ponta a ponta autenticado e exibição na Central (BL-02).
