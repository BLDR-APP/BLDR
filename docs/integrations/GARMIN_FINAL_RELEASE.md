# Garmin — Final Release (Rev 2.4, 26/12/2026)

Documento único de fechamento: status por frente, portal, conformidade,
HAVOK/BAE, Partner Verification e QA manual. Sem valores de credenciais.

## 1. Status por frente

| Frente | Status | Evidência / condição |
|---|---|---|
| Autenticação (OAuth, refresh, webhooks, client-id) | **GO** | Rev 2.2/2.3; `GARMIN_REQUIRE_CLIENT_ID=true`; PUSH reais com `client_id_matches: true` |
| Endpoints Activities, Dailies, Sleeps, Stress Details | **GO** | Data Generator 26/12: 6 + 2 + 2 + 2 eventos `processed`, 0 erros |
| Endpoints Manually Updated Activities, Deregistrations, User Permissions Change | **CONDITIONAL GO** | Código e testes prontos (precedência por entrega, `deleteTokens`, `updatePermissions`); falta cadastro/teste no portal (§2) |
| Isolamento de eventos simulados | **CONDITIONAL GO** | Código + migration 047 prontos (`simulated`, `GARMIN_SIMULATION_MODE`); aguardando aplicação em produção |
| Reprocessamento, dead letter, limpeza (cron) | **CONDITIONAL GO** | Migration 047 (3 jobs) pronta; aguardando aplicação |
| Exclusão de conta (`delete-user-account`) | **CONDITIONAL GO** | Revogação via `disconnectGarmin` + cascata; aguardando deploy |
| Normalização (`GARMIN_NORMALIZE_*`) | **CONDITIONAL GO** | Implementada e testada; NÃO ativada: sem contrato/licença disponível que autorize processamento e retenção (§3) |
| Card Garmin na Home | **CONDITIONAL GO** | Implementado (`garminHomeCardEnabled=false`); depende da normalização e da aprovação de branding |
| HAVOK × BAE | **CONDITIONAL GO (bloqueado por desenho)** | Nenhum caminho Garmin → IA (§4); ativação exige cláusula contratual |
| Partner Verification | **NO-GO (externo)** | Verificação só existe no onboarding Enterprise (Start Guide §2.1); app Starter é "unverified" |

## 2. Portal Garmin — o que falta (proprietário)

URL de todos os endpoints (sem segredo):
`https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-activities`

1. Cadastrar com a URL acima, Enabled, sem On Hold: **Manually Updated
   Activities**, **Deregistrations**, **User Permissions Change**.
2. Data Generator para Manually Updated Activities. Esperado: evento
   `processed` / `simulated` (modo simulação ligado).
3. Deregistrations e User Permissions Change: **não** usar o Data Generator
   com a conta real se o modo simulação estiver desligado — aplicaria a
   desconexão/permissões reais. Com `GARMIN_SIMULATION_MODE=true` o evento é
   guardado como `simulated` e não altera nada.
4. Validação real (conta de teste, não a principal): desconectar pelo Garmin
   Connect → evento `deregistrations` → tokens apagados, card "desconectado".

## 3. Conformidade (documentação oficial disponível; sem contrato assinado no repositório)

| Requisito | Situação | Referência |
|---|---|---|
| Server-to-server, sem chamadas do dispositivo | Atendido | Start Guide §2; Edge Functions |
| 200 antes de processar, 30 s, reenvio | Atendido | Health/Activity API §4; recepção durável |
| Faixas de IP / autenticação do PUSH | Atendido | §4, §8.3; Rev 2.3 |
| Deregistration ao desconectar / excluir conta | Atendido (código) / deploy pendente | OAuth2 PKCE §6; `disconnectGarmin` |
| Minimização (sem GPS/activityDetails) | Atendido | `minimizedPayload` |
| Credenciais confidenciais, não compartilhadas | Atendido | Start Guide §2.1 |
| Branding ("Garmin Connect™", atribuição, logos) | Pendente de aprovação visual | Brand Guidelines; `GARMIN_HOME_VISUAL_SPEC.md` |
| Site público + política de privacidade publicada | Pendente de confirmação (fora do código) | Start Guide §2.1 |
| Uso permitido, retenção, IA, compartilhamento | **Dependente de contrato** | API Agreement (não disponível no repo) |
| Training/Courses/Women's Health | Não aplicável (fora do escopo) | — |
| Histórico / PING-PULL | Não aplicável (Starter = push-only) | Start Guide §2.1 |

Fila operacional: `purge_after` 30 dias (terminados) e dead 90 dias é
limpeza técnica da fila, **não** política de retenção de dados de saúde.
Retenção de `garmin_health_summaries`/atividades normalizadas: indefinida até
o contrato.

## 4. HAVOK × BAE

- `gerar-resposta-havok` lê `wearable_activities` **filtrando
  `provider = 'whoop'`**: atividades Garmin normalizadas não chegam à IA.
- `garmin_health_summaries` não é lida por HAVOK, `AiToolRouter`,
  `HavokContextEngine` nem BAE.
- Ativar exigiria: provider no `AiToolRouter` existente (sem segundo router),
  filtro por consentimento, e cláusula contratual explícita sobre IA e
  terceiros (o modelo é provedor externo). Não implementado de propósito.

## 5. Partner Verification

- Starter Access: até 1.000 usuários, marcado "unverified"; Garmin revisa a
  implementação conforme o app cresce. A verificação formal é parte do
  onboarding **Enterprise** (pedido comercial ao Garmin).
- Pacote pronto para submissão: este documento, `GARMIN_REMEDIATION_LOG.md`
  (evidências por revisão), `GARMIN_OFFICIAL_COMPLIANCE_MATRIX.md`,
  `GARMIN_QA_CHECKLIST.md`, screenshots do fluxo (QA §6).
- Antes de submeter: site público, política de privacidade com seção Garmin,
  aprovação de branding do card, contrato lido.

## 6. QA manual (dispositivo físico, conta real de teste)

1. iOS e Android: Perfil → Wearables → Garmin → Conectar → autorizar no
   Garmin → volta ao app (deep link/HTTPS) com "Conectado".
2. Revogar uma permissão no Garmin Connect → status reflete permissões.
3. Desconectar no app → Garmin Connect mostra o app removido; status "Não conectado".
4. Reconectar. Matar o app durante o OAuth e reabrir → estado consistente.
5. Modo avião durante status → último estado conhecido + nova tentativa.
6. Excluir conta de teste conectada → sem linhas em garmin_tokens/push_events
   do usuário; Garmin Connect sem o app.
7. Screenshots de cada tela para o pacote de verificação.
