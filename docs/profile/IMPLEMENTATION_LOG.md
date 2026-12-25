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
