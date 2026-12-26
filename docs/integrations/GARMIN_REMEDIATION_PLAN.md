# Garmin — Plano de correção (G7.5)

**Não implementado.** Cada item precisa de autorização própria. Ordem
sugerida; deploy de Edge Function uma por vez, com o `verify_jwt` do
`config.toml`.

| # | Prior. | Correção | Arquivos | Backend / migration | Externo | Testes | Aceite |
|---|---|---|---|---|---|---|---|
| 1 | P1 | **Checar o portal** (endpoints Enabled, URL com token, domínio revisado) — causa provável dos 0 PUSH | — | — | Portal (responsável) | PUSH de teste | ≥ 1 evento Garmin gravado |
| 2 | P1 | **Refresh de token** (`ensureFreshToken`, rotação atômica, `reauth_required`) | `_shared/garmin.ts`, novo helper, `garmin-auth`, `delete-user-account` | Deploy de 2 funções; sem migration | — | Deno: rotação, corrida, refresh inválido | token renovado antes de vencer; nunca perde o refresh |
| 3 | P1 | **Desconexão honesta**: 401 → refresh → repetir; só 404 (após path novo) = já removido; senão erro | `_shared/garmin.ts`, `garmin-auth`, `delete-user-account` | Deploy | — | Deno com fetch falso | Garmin Connect deixa de listar o BLDR em todos os casos |
| 4 | P1 | **Card Garmin na Home** por conexão (não por métricas), mesma fonte de Configurações | `whoop_dashboard_widget.dart` (ou widget de pilha genérico), `bldr_garmin_card.dart`, `.arb` | — | Figma: aprovar card "aguardando sincronização" (57:383 tem métricas de Health) | widget tests da pilha; revisita; 320/440 | conectado ⇒ card na Home após cold start/resume |
| 5 | P1 | **Guardar o payload bruto** e responder 200 antes de processar | `garmin-activities`, `_shared/garmin_push.ts` | **Migration** (coluna jsonb ou tabela nova, RLS sem policies, retenção) | — | Deno + PGlite | nenhum resumo perdido; resposta < 1 s |
| 6 | P1 | **Substituir resumos atualizados** (chave lógica tipo+usuário+início) | `garmin-activities`, push helper | junto da 5 | — | Deno | atualização substitui; sem duplicata |
| 7 | P2 | Migrar `/user/*` para `partner-gateway/rest` | `_shared/garmin.ts` | Deploy | — | Deno | id/permissões/DELETE no path documentado |
| 8 | P2 | Persistir `deviceName` e offset; atribuição "Garmin [modelo]" | push helper, entidades, card | migration (colunas em `wearable_activities` ou bruto) | — | unit + widget | atribuição em todas as telas |
| 9 | P2 | Conexão como "Garmin Connect™" + ícone oficial do D09 | `wearable_presentation.dart`, assets, `.arb` | — | — | widget | B1 conforme |
| 10 | P2 | Allowlist de IP do PUSH; registrar 401 sem dados; limite de corpo | `garmin-activities` | Deploy | — | Deno | 401 visível no log; IP fora → 403 |
| 11 | P2 | `last_push_at` por usuário → estados "aguardando" / "desatualizado" | `garmin-activities`, `garmin-auth status`, entidades | migration (coluna) | — | unit | estado real na Home/Config |
| 12 | P2 | Ligar `GARMIN_NORMALIZE_ACTIVITIES` após validar payload real | — | secret (autorização) | — | guia §7 | atividade pending correta |
| 13 | P2 | Minimização: desabilitar no portal Health/Training/Courses se não usados, ou explicar na conexão | — | — | Portal | — | permissões = uso |
| 14 | P2 | Ler o API License Agreement (IA, retenção, sublicença) antes de HAVOK/BAE | docs | — | jurídico | — | decisão registrada |
| 15 | P3 | Health API (dailies, sono, Body Battery, HRV) com política de precedência entre provedores | novo pipeline | migrations | Portal | amplo | métricas reais no card |
| 16 | P3 | Training API (envio de treinos/plano semanal) · Courses API · Activity Files | — | — | — | — | futuro |

Compatibilidade: nenhuma mudança quebra versões antigas do app (o contrato de
`garmin-auth status` só ganha campos). Rollback: redeploy da versão anterior
de cada função; migrations aditivas com `drop` documentado.


## Rev 2.1 — status (2026-12-26)

Remediação local feita; publicação em HOLD. Status atualizado de cada item/requisito, plano de publicação e rollback: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md).


## Rev 2.2 — Pre-Deployment Gate (2026-12-26)

Itens 2, 3, 5 e 6 revisados. Lease de renovação: só um processo usa cada refresh token. Claim atômico com backoff e `dead`. Modo dreno. Precedência por ordem de entrega. Atividade editada pode reduzir duração. Rollback da 046 sem perda de dados. Novos itens em HOLD: cron do dreno e purge, proposta de `delete-user-account` (S6) e exclusão de dados Garmin na desconexão (decisão de produto). Detalhes, parecer GO/HOLD por etapa e sequência de publicação: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md) §Rev 2.2.
