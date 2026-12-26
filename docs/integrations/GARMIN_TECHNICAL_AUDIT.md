# BLDR — Garmin Integration | Official Compliance & End-to-End Audit (Rev 1.1)

Read-only. Data: 2026-12-26. Baseline confirmado: `main` em `c2529e2`
(alterações locais preexistentes só em `pubspec.yaml` e `project.pbxproj`,
preservadas). Nenhum código de produção, dado, secret, schema ou deploy
alterado.

Documentos detalhados:
[Home](GARMIN_HOME_INTEGRATION_AUDIT.md) ·
[OAuth](GARMIN_OAUTH_AUDIT.md) ·
[Pipeline](GARMIN_DATA_PIPELINE_AUDIT.md) ·
[Marca](GARMIN_BRANDING_AUDIT.md) ·
[Segurança/privacidade](GARMIN_SECURITY_PRIVACY_AUDIT.md) ·
[Matriz](GARMIN_OFFICIAL_COMPLIANCE_MATRIX.md) ·
[Plano](GARMIN_REMEDIATION_PLAN.md) ·
[QA](GARMIN_QA_CHECKLIST.md) · [Setup](GARMIN_SETUP_GUIDE.md)

## Parte I — Resumo executivo

- **Estado:** OAuth funciona e está bem construído (PKCE S256, troca no
  servidor, state de uso único, tokens fora do app). Em produção há 1 conexão
  com tokens válidos, `garmin_user_id` e 4 permissões. **Nenhum dado Garmin
  chegou** (0 PUSH, 0 atividades) e nada Garmin é exibido ao usuário.
- **Causa raiz da Home:** o carrossel só conhece o WHOOP
  (`whoop_dashboard_widget.dart` l. 51–127); `BldrGarminCard` nunca foi ligado
  (só no showcase). Configurações usa outra fonte (`GetWearableIntegrations`),
  que inclui a Garmin.
- **Principais riscos:** (1) sem refresh de token — após 24 h a desconexão e a
  exclusão de conta "funcionam" localmente mas **não revogam na Garmin**
  (401 tratado como sucesso); (2) o webhook descarta o conteúdo dos resumos
  (normalização desligada, sem guarda do bruto, sem backfill no Starter);
  (3) atualizações de resumo sem substituição; (4) atribuição "Garmin
  [modelo]" impossível hoje (`deviceName` não salvo); (5) card da Home
  desenhado com métricas de Health API que o BLDR não recebe.
- **Parecer:** OAuth **GO CONDICIONAL**; integração **HOLD** para produção
  até P1-1…P1-6.

## Parte II — Documentação oficial

Registro D01–D09 e matriz R01–R33 em
[GARMIN_OFFICIAL_COMPLIANCE_MATRIX.md](GARMIN_OFFICIAL_COMPLIANCE_MATRIX.md).
Todos os PDFs do portal estavam acessíveis; D08/D09 vieram dos arquivos do
responsável. **Não consultados:** API License Agreement e o portal/API tools
(configuração real). Requisitos dependentes = NOT VERIFIED. Fatos relevantes:
tier Starter = push-only, sem histórico, ≤ 1.000 usuários; OAuth 1 aposentado
em 31/12/2026 (BLDR não usa).

## Parte III — Arquitetura e fluxos

**Atual**

```
OAuth     app ─start(JWT)─▶ garmin-auth ─▶ garmin_oauth_states
          app ─▶ Garmin oauth2Confirm ─▶ garmin-oauth-callback (HTTPS)
              ─▶ token ─▶ /user/id,/permissions (wellness-api*) ─▶ garmin_tokens
              ─302▶ bldr://garmin/callback ─▶ app (confere state)
Refresh   (inexistente)
Webhook   Garmin PUSH ─▶ garmin-activities?token ─▶ wearable_webhook_events (metadados)
              ├ deregistrations ─▶ apaga tokens
              ├ userPermissionsChange ─▶ atualiza permissões
              └ activities ─▶ [NORMALIZE off] descarta conteúdo
Config    WearableManagementScreen ─▶ GetWearableIntegrations ─▶ garmin-auth status
Home      WhoopDashboardWidget ─▶ só WHOOP
Desconex. garmin-auth disconnect ─▶ DELETE registration (401/404 = ok) ─▶ apaga tokens
```

**Proposta:** refresh atômico antes de toda chamada; DELETE com retry após
refresh; PUSH responde 200 e processa em segundo plano, guardando o bruto e
substituindo atualizações; `last_push_at`; Home e Configurações com a mesma
fonte; card por conexão. Detalhes nos documentos de cada área.

## Parte IV — Achados

**P0:** nenhum.

**P1 — operação**
1. Card Garmin ausente na Home (causa raiz comprovada acima).
2. Refresh de token não implementado (R06–R08).
3. Desconexão/exclusão de conta não revogam na Garmin após 24 h (R11).
4. 0 PUSH recebidos — configuração do portal não verificável (R17).
5. Conteúdo dos resumos descartado; Starter sem backfill (R21).
6. Atualizações de resumo sem substituição (R20).

**P2 — conformidade/experiência**
- Endpoints `/user/*` fora do path documentado (R09).
- 200 só após processar (R18); 401 do webhook invisível (R19).
- `deviceName`/offset não persistidos → atribuição (R22, R29).
- Conexão como "Garmin" e ícone não comprovado (R28).
- Rodapé "atualizados hoje" fixo; métricas de Health no card.
- Token do webhook na query, sem allowlist de IP; tokens em texto puro.
- Permissões concedidas e não usadas (minimização); contrato não lido.

**P3 — futuro:** Health API completa, Training API, Courses API, Activity
Files, Enterprise (histórico/PING-PULL).

## Parte V — Roteiro

[GARMIN_REMEDIATION_PLAN.md](GARMIN_REMEDIATION_PLAN.md): portal → refresh →
desconexão → Home → bruto/200 → substituição → P2. Autorizações: deploy de
funções (2, 3, 5–7, 10), migration (5, 8, 11), secret
`GARMIN_NORMALIZE_ACTIVITIES` (12), Figma (4), portal (1, 13), jurídico (14).

## Parte VI — QA e prontidão

- Executado: leitura integral de D01–D09; inspeção do código; 3 consultas
  read-only em produção (estado da conexão, eventos, atividades, RLS/grants,
  função de status); lista de nomes de secrets e de funções publicadas
  (`garmin-auth` v5, `garmin-oauth-callback` v3, `garmin-activities` v4);
  `deno test _shared/garmin_test.ts` **18/18**. Comparação do Tag com o
  asset oficial (idêntico).
- Não executado: portal, logs das Edge Functions, PUSH real, refresh,
  revogação, QA físico (checklist em [GARMIN_QA_CHECKLIST.md](GARMIN_QA_CHECKLIST.md)).

| Camada | Implementado | Configurado | Testado isolado | Testado em produção | Homologado | Aprovado Garmin |
|---|---|---|---|---|---|---|
| OAuth/conexão | ✔ | ✔ | ✔ | ✔ (1 conexão) | ✘ | ✘ (Starter não verificado) |
| Refresh | ✘ | — | parcial (funções puras) | ✘ | ✘ | ✘ |
| Desconexão | parcial | ✔ | ✔ | ✘ | ✘ | ✘ |
| Webhook | parcial | ? | ✔ | ✘ (0 eventos) | ✘ | ✘ |
| Normalização | ✔ (off) | ✘ | ✔ | ✘ | ✘ | ✘ |
| UI Config | ✔ | — | ✔ | ✔ | ✘ | ✘ |
| UI Home | ✘ | — | — | — | ✘ | ✘ |

## Parte VII — Decisão

| Área | Decisão |
|---|---|
| OAuth | **GO CONDICIONAL** (migrar path `/user/*`) |
| Token lifecycle | **HOLD** (sem refresh) |
| Health API | **HOLD** (não implementada; P3) |
| Activity API | **HOLD** (nenhum dado recebido; normalização off) |
| Webhooks | **HOLD** (portal não verificado; 200 tardio; bruto descartado) |
| Data persistence | **HOLD** |
| Normalization | **GO CONDICIONAL** (campos conferem com D03; ligar após PUSH real) |
| Home integration | **HOLD** (card ausente) |
| Profile integration | **GO CONDICIONAL** (estado real; nome "Garmin Connect™") |
| Branding | **GO CONDICIONAL** (Tag correto; falta atribuição de modelo e nome) |
| Security | **GO CONDICIONAL** (sem P0; P1 de revogação) |
| Privacy | **GO CONDICIONAL** (política cobre; contrato não lido; IA bloqueada) |
| Production readiness | **HOLD** |

## G7.4 — 20 perguntas

| # | Resposta | Evidência | Limitação | Status | Próxima ação |
|---|---|---|---|---|---|
| 1 | Autorização e troca: sim. Ciclo completo: não (sem refresh; path `/user/*` não documentado) | R01–R11 | — | PARTIALLY | Plano 2, 3, 7 |
| 2 | Sim. Redirect HTTPS `garmin-oauth-callback`; `bldr://garmin/callback` é só o retorno ao app | `garmin_connect.ts`, guia §2 | portal não visto | COMPLIANT | — |
| 3 | Sim: só servidor, RLS sem policies, sem grants ao cliente | consulta read-only | sem criptografia de coluna | COMPLIANT | P2 opcional |
| 4 | Não: funções existem, ninguém chama | grep sem chamadas | — | NOT IMPLEMENTED | Plano 2 |
| 5 | Baixo: nada no app/logs; webhook token na query | código + secrets (só nomes) | logs da plataforma não lidos | P2 | Plano 10 |
| 6 | Existe linha em `garmin_tokens` (status `connected`, `ACTIVITY_EXPORT`) | `garmin-auth status`, consulta | — | — | — |
| 7 | A Home não consulta a Garmin | `whoop_dashboard_widget.dart` | — | — | Plano 4 |
| 8 | Duas fontes de verdade; o widget da Home é só WHOOP e o card Garmin nunca foi registrado | idem + uso de `BldrGarminCard` só no showcase | — | Comprovada | Plano 4 |
| 9 | Existe; **não** registrado | idem | — | NOT IMPLEMENTED na Home | Plano 4 |
| 10 | Hoje não depende de nada (não existe); o design atual pressupõe métricas Health | `bldr_garmin_card.dart` | mockup 57:383 | — | aprovar estado sem dados |
| 11 | Não: permissão concedida; sem consumo; habilitação no portal não verificada | matriz G3.6 | portal | NOT IMPLEMENTED | P3 |
| 12 | Implementada parcialmente; não operacional (0 dados; normalização off) | consulta | portal | NOT VERIFIED | Plano 1, 5, 12 |
| 13 | Formato e token compatíveis; 200 tardio; atualizações e bruto não conformes | R18–R21 | portal | PARTIALLY | Plano 5, 6 |
| 14 | Não: 0 eventos Garmin desde sempre | consulta | 401 não registra | — | Plano 1 |
| 15 | Não | idem | — | HOLD | Plano 5, 6, 12 |
| 16 | Atividades: mitigado com WHOOP (sobreposição), não com Apple Watch nem registro manual; métricas: sem consumo, sem política | `findOverlap` | — | PARTIALLY | antes de consumir |
| 17 | Parcial: Tag oficial intacto; falta "Garmin [modelo]" e "Garmin Connect™" | D09, asset | — | PARTIALLY | Plano 8, 9 |
| 18 | Política cobre Garmin e restringe IA; contrato não lido; permissões além do uso | política, D06/D09 | contrato | NOT VERIFIED | Plano 13, 14 |
| 19 | P1-1…P1-6 (Plano 1–6) + atribuição (8, 9) | este relatório | — | — | autorização |
| 20 | Não. Apta para homologação de **conexão**; não para dados nem produção | Parte VI | — | HOLD | Plano em ordem |


## Rev 2.1 — status (2026-12-26)

Remediação local feita; publicação em HOLD. Status atualizado de cada item/requisito, plano de publicação e rollback: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md).
