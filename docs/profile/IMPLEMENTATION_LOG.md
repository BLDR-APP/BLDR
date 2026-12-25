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
