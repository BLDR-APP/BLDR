# Garmin — Registro de documentos e matriz de conformidade (G0/G7.1)

Auditoria read-only, 2026-12-26, baseline `c2529e2`.

## G0.1 — Registro de documentos

| Id | Documento | Versão / data | Origem | Acesso | Aplicável |
|---|---|---|---|---|---|
| D01 | OAuth2.0 PKCE Specification | sem versão no corpo (6 p.) | portal, `OAuth2PKCE 2.0.pdf` | ✔ | Sim (núcleo) |
| D02 | Health API | 2.1 · 30/10/2026 (50 p.) | portal | ✔ | Sim (permissão concedida; não consumida) |
| D03 | Activity API | 2.1 (28 p.) | portal | ✔ | Sim (núcleo) |
| D04 | Courses API | 2.0 (9 p.) | portal | ✔ | Futuro (P3) |
| D05 | Women's Health API | 2.0 (14 p.) | portal | ✔ | Fora do escopo |
| D06 | Garmin Connect Developer Program Start Guide | 2.0 · 15/10/2026 (6 p.) | portal | ✔ | Sim (tier Starter) |
| D07 | OAuth 1 to OAuth 2 Migration | v4 (2 p.); OAuth 1 aposentado em 31/12/2026 | portal | ✔ | Não aplicável (BLDR já é OAuth 2) |
| D08 | Training API V2 | 2.0 (22 p.) + Appendix A/B (xlsx) | arquivo do responsável | ✔ | Futuro (P3) |
| D09 | Garmin Developer API Brand Guidelines + assets | V 6.30.2025 | arquivo do responsável | ✔ | Sim |
| — | API License Agreement | — | não fornecido | ✘ | Requisitos contratuais **NOT VERIFIED** |
| — | Portal (API Configuration Tool, app, review) | — | sem acesso | ✘ | Configuração externa **NOT VERIFIED** |

Os documentos foram baixados para leitura local (fora do repositório). Eles
são marcados CONFIDENTIAL pela Garmin: não foram versionados no Git.

## G7.1 — Matriz

| Id | Doc | Seção | Requisito | Obrig. | Implementação BLDR | Status | Risco | Proposta |
|---|---|---|---|---|---|---|---|---|
| R01 | D01 | §1 | Authorize GET `connect.garmin.com/oauth2Confirm`, `response_type=code`, `client_id`, `code_challenge`, `S256` | O | `_shared/garmin.ts` l. 5, 52–62 | COMPLIANT | — | — |
| R02 | D01 | §1 | verifier 43–128 chars aleatórios | O | l. 39–41 (86 chars, CSPRNG) | COMPLIANT | — | — |
| R03 | D01 | §1 | `state` anti-spoof | R | `garmin_connect.ts` l. 43–49 (uso único, 10 min, por usuário) | COMPLIANT | — | — |
| R04 | D01 | §2 | Troca do code só no backend, com secret | O | `garmin-oauth-callback` | COMPLIANT | — | — |
| R05 | D01 | §2 | `redirect_uri` igual ao da etapa 1 | O | mesmo `GARMIN_REDIRECT_URI` | COMPLIANT | — | — |
| R06 | D01 | §2 | Renovar com margem ≥ 600 s | R | `needsRefresh` existe, não é chamado | NOT IMPLEMENTED | Alto | GARMIN_OAUTH_AUDIT §Proposta 1 |
| R07 | D01 | §3 | Refresh no backend; guardar o refresh novo a cada renovação; refresh vence em 3 meses | O | `refreshTokens` sem uso | NOT IMPLEMENTED | Alto | idem |
| R08 | D01 | §4 | Bearer com token não vencido | O | GETs só logo após a troca | PARTIALLY | Médio | `ensureFreshToken` |
| R09 | D01 | §4–§8 | Endpoints `apis.garmin.com/partner-gateway/rest/user/…` | O | usa `wellness-api/rest/user/…` (`garmin.ts` l. 8) | PARTIALLY | Médio (quebra futura) | migrar path |
| R10 | D01 | §5 | Identificar o usuário pelo User ID | O | `garmin_user_id` + índice único | COMPLIANT | — | — |
| R11 | D01 | §6 | DELETE registration ao Desconectar / Excluir conta | O | chamado, mas 401/404 = sucesso e sem refresh | NON-COMPLIANT | Alto | refresh + 401 ≠ sucesso |
| R12 | D01 | §7 | Tratar notificação `deregistrations` | O | `garmin-activities` l. 68–73 | COMPLIANT (código) / NOT VERIFIED (portal) | Médio | habilitar no portal |
| R13 | D01 | §8–§9 | Permissões por usuário + `userPermissionsChange` | R | busca na conexão; trata a notificação | COMPLIANT (código) / NOT VERIFIED (portal) | Baixo | — |
| R14 | D06 | §2.1–2.2 | Secret nunca em cliente; credenciais confidenciais | O | só no Supabase | COMPLIANT | — | — |
| R15 | D06 | §2.1 | Starter: push-only, sem histórico, ≤ 1.000 usuários | O | arquitetura push; sem PULL/backfill | COMPLIANT | — | monitorar limite |
| R16 | D06 | §2.1 | Site público + política de privacidade publicada | O | `bldrapp.com.br/privacidade` cita Garmin | COMPLIANT | — | — |
| R17 | D06/D02/D03 | §2.3/§3 | Endpoint HTTPS por tipo, Enabled no API Configuration Tool | O | URL documentada no guia; 0 PUSH recebidos | NOT VERIFIED | Alto | checklist do portal |
| R18 | D02/D03 | §4 | Responder 200 antes de processar (30 s) | O | processa e depois responde | PARTIALLY | Médio | `waitUntil` |
| R19 | D02/D03 | §4 | Reenvio 1×/h por 7 dias se ≠ 200 | — | 401 em token errado → reenvio inútil; não registra | PARTIALLY | Médio | logar 401 sem dados |
| R20 | D02 | §5.1 | Substituir resumos atualizados | O | sem regra de substituição | NON-COMPLIANT | Alto (Health) | upsert por chave lógica |
| R21 | D06 | §2.1 | Receber e armazenar os dados em tempo hábil | O | conteúdo descartado com normalização off | NON-COMPLIANT | Alto | guardar bruto |
| R22 | D02/D03 | §5.2 | UTC + offset do dispositivo | R | UTC ok; offset descartado | PARTIALLY | Baixo | persistir offset |
| R23 | D03 | §6.1 | Campos da activity summary | O | normalizador usa os nomes documentados | COMPLIANT (off) | — | validar com payload real e ligar |
| R24 | D03 | §6.1 | Não somar atividade + daily | R | Health não consumida | NOT APPLICABLE | — | política antes de consumir |
| R25 | D03 | §6.4 | Activity Files via callbackURL (limite 50/min) | R | não implementado | NOT IMPLEMENTED | Baixo | P3 |
| R26 | D05 | — | Women's Health | — | não habilitado | NOT APPLICABLE | — | manter |
| R27 | D04/D08 | — | Courses / Training | — | não implementado | NOT APPLICABLE (futuro) | — | P3 |
| R28 | D09 | Auth. apps | Nome completo "Garmin Connect™" + tile na conexão | O | "Garmin" + SVG não comprovado | NON-COMPLIANT | Médio | asset oficial |
| R29 | D09 | Primary displays | "Garmin [modelo]" junto do dado | O | card sem modelo; `deviceName` não salvo | NON-COMPLIANT (latente) | Alto (revisão Garmin) | persistir `deviceName` |
| R30 | D09 | Secondary/Export/Social | atribuição em detalhes, exportações e imagens | O | sem dados hoje | NOT APPLICABLE (latente) | — | antes de expor dados |
| R31 | D09 | Combined/AI | atribuição em uso por analytics/IA | O | HAVOK só WHOOP | NOT APPLICABLE | — | bloquear até contrato + atribuição |
| R32 | D09 | Tag | Tag inalterado, só com dado Garmin | O | asset oficial intacto; card sem dados o usaria | PARTIALLY | Baixo | texto quando sem dados |
| R33 | Contrato | — | IA, retenção, uso secundário | ? | — | NOT VERIFIED | ? | obter o contrato |


## Rev 2.1 — status (2026-12-26)

Remediação local feita; publicação em HOLD. Status atualizado de cada item/requisito, plano de publicação e rollback: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md).


## Rev 2.2 — Pre-Deployment Gate (2026-12-26)

R07 reforçado: só o refresh token mais recente é usado; a concorrência é protegida por lease, com teste. R18/R19: claim atômico, retomada de execuções interrompidas, backoff e dead-letter. R20: empate de duração resolvido pela ordem de entrega (§5.1, "latest takes precedence"). R17 continua NOT VERIFIED: o proprietário confirmou 0 endpoints e URLs vazias no portal. Detalhes, parecer GO/HOLD por etapa e sequência de publicação: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md) §Rev 2.2.
