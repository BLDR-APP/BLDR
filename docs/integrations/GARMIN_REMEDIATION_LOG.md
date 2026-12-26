# Garmin — Registro da remediação (Rev 2.1)

> 26/12/2026, branch `main`. Implementação local apenas.
> **Nada foi publicado:** sem deploy, sem migration aplicada, sem secret alterado, sem mudança no portal e sem toque em dados reais.
> Ciclo avaliado: Authorization → Token Lifecycle → Data Delivery → Durable Reception → Normalization → Persistence → UI → Disconnect.

## Visão por frente

| Frente | O que foi feito (local) | Decisão |
|---|---|---|
| R0 Baseline | Docs D01–D09 relidos. Goldens da Home gerados com o widget anterior (`8b77ec8`). Instruções do portal na seção "Portal" abaixo. | GO |
| R1 OAuth / tokens | `ensureFreshToken` (concorrência otimista, rotação, `reauth_required`, no máximo 1 nova tentativa). `disconnectGarmin` classificado, onde 401 nunca é revogação. Endpoints `partner-gateway/rest`. | GO CONDICIONAL (deploy do `garmin-auth`) |
| R1.4 Exclusão de conta | Só proposta, sem alterar `delete-user-account` (seção "R1.4" abaixo). | HOLD (autorização) |
| R2 Recepção durável | Grava e só então responde 200. Processamento em `waitUntil` a partir do banco, com retomada e até 5 tentativas. Idempotência por hash de conteúdo e precedência oficial dos resumos. Allowlist de IP opcional, limite de corpo, logs sem dados pessoais. | HOLD (migration 046 e deploy) |
| R3 Mapeamento | `GARMIN_METRICS_MAPPING.md`. Normalizadores de saúde (dailies, sleeps, stressDetails) e extras de atividade (`deviceName`, offset). Normalização segue **desligada**. | GO CONDICIONAL (payload real antes de ligar) |
| R4 Carrossel | `HomeWearableSection` com registro de fornecedores. Goldens idênticos. Card Garmin implementado e **desligado** (`garminHomeCardEnabled = false`). | GO (arquitetura) / HOLD (visual Garmin) |
| R4 Branding | Proposta em `GARMIN_HOME_VISUAL_SPEC.md`, sem aplicar. | HOLD (aprovação) |
| R5 Validação | `flutter test` 1030/1030, `dart analyze lib` 863 issues e 0 erros (igual à baseline), Deno 111/111, iOS Simulator BUILD SUCCEEDED, APK debug ok. | GO |
| Contrato | API License Agreement não lido: IA, retenção e sublicença. | HOLD (jurídico) |
| Portal | Endpoints PUSH sem nenhuma entrega até hoje (0 eventos). | HOLD (configuração externa) |

## R1 — Ciclo de vida do token

- **Quando renova:** só quando o BLDR vai falar com a Garmin (desconexão) e, de forma oportunista, no PUSH de quem tem o refresh token a menos de 14 dias de vencer. Não há refresh ao abrir telas nem cron.
- **Concorrência:** o UPDATE é condicionado ao `updated_at` lido. Quem perde a corrida relê e adota o token do vencedor. Uma resposta fora de ordem nunca sobrescreve uma gravação mais nova.
- **Classificação:**
  - rede, 429 ou 5xx → `transient`, com 1 nova tentativa;
  - 400 ou 401 do token endpoint → `reauth` (status `reauth_required`), mas só se outra execução não tiver acabado de renovar;
  - sem refresh token guardado → `reauth`.
- **Rotação:** o refresh token novo é gravado junto com o access token. Se a resposta não trouxer refresh, o atual é mantido.
- **Tokens nunca vão ao Flutter.** `status` devolve apenas conexão, permissões e `last_data_at`.

## R1.3 — Desconexão (`garmin-auth` action `disconnect`)

| Resultado | Quando | Tokens BLDR | Resposta |
|---|---|---|---|
| `revoked` | DELETE 2xx | apagados | 200 |
| `already_removed` | DELETE 404 | apagados | 200 |
| `local_only` | credenciais inválidas: refresh recusado, ou 401 mesmo após renovar | apagados | 200 (revogação **não** confirmada) |
| `retry` | rede, 429 ou 5xx | **mantidos** | 502 |
| `not_connected` | sem tokens | — | 200 |

- Um 401 com token "válido" dispara 1 renovação forçada e 1 nova tentativa.
- `force_local: true` (pedido explícito depois de um `retry`) apaga localmente, para que a desconexão nunca fique bloqueada indefinidamente.
- Falha parcial: com `local_only`, a Garmin pode continuar enviando PUSH. Esses PUSH caem em `unknown_user`: são registrados sem conteúdo e nunca atribuídos a ninguém.
- O app já trata 502 como erro. O botão "desconectar mesmo assim" (`force_local`) depende de aprovação visual.

## R1.4 — `delete-user-account` (proposta, NÃO aplicada)

Hoje a exclusão usa o `deleteRegistration` legado (booleano, preservado com `@deprecated`), que conta 401 como removido e não renova o token. Proposta:

1. Trocar a chamada por `disconnectGarmin(deps, uid, { forceLocal: true })`. A exclusão nunca é bloqueada.
2. Gravar `steps.garmin = outcome`, que fica auditável (`revoked`, `already_removed` ou `local_only`).

Isso exige autorização, porque é uma função crítica.

## R2 — Recepção durável

1. Validações na ordem: método, token (tempo constante), IP (com `GARMIN_ENFORCE_IP_ALLOWLIST=true`), corpo (até 10 MB) e JSON.
2. `receivePush`:
   - resolve os `garmin_user_id` em uma única consulta;
   - minimiza o conteúdo (lista de campos por tipo);
   - aplica regras específicas:
     - usuário desconhecido → linha `ignored/unknown_user` sem conteúdo;
     - fora do escopo (Women's Health, GPS, epochs…) → `ignored/out_of_scope` sem conteúdo;
   - faz um único INSERT em lote, com `ON CONFLICT DO NOTHING` em (tipo, chave lógica, hash do conteúdo).
3. Se a gravação falhar → **500**, e a Garmin reenvia de hora em hora por 7 dias. Se der certo → **200** com contagens.
4. `processPending` roda em `EdgeRuntime.waitUntil`. Ele lê `received`/`error` do banco (lotes de 50, até 5 tentativas) e aplica cada linha:
   - controle: deregistration apaga os tokens; permissions atualiza a lista;
   - atividade: upsert `pending`;
   - saúde: precedência por duração.

   Se a instância morrer, o próximo PUSH retoma as pendências.
5. **Retenção:** `purge_after` de 30 dias e `garmin_purge_push_events()`. O agendamento do purge ainda é uma proposta (pg_cron diário), sujeita a autorização.
6. **Observabilidade:** um log por entrega com `{processed, errors, byOutcome}`, sem userId, payload ou token. Os erros guardam só um código curto (`last_error`).

## Migrations propostas

- `docs/integrations/proposals/GARMIN_046_durable_push.sql`, que cria:
  - `bldr_club.garmin_push_events`: RLS sem policy, só service_role;
  - `public.garmin_health_summaries`: RLS com leitura do próprio usuário;
  - 6 colunas opcionais em `wearable_activities`.

  O arquivo traz consultas de verificação e o rollback.

## Edge Functions que precisam de deploy

- `garmin-auth`: refresh, desconexão classificada e `last_data_at`. É compatível sem a migration, porque `last_data_at` cai para null.
- `garmin-activities`: **exige a migration 046 antes.**
- `garmin-oauth-callback`: muda só o caminho de `/user/id` e `/user/permissions` no `_shared`.
- `delete-user-account`: sem mudança de código, mas recompila com o `_shared` novo e mantém o mesmo comportamento booleano. Deploy só junto com a R1.4, se ela for autorizada.

## Plano de publicação (ordem segura)

1. **Portal, antes de tudo:** no API Configuration Tool, colocar os endpoints em **On Hold**. Os PUSH ficam retidos e não se perdem.
2. Aplicar a 046: `supabase db query --remote=vhxwujoymxkxyiognual --yes -f docs/integrations/proposals/GARMIN_046_durable_push.sql`. Depois, rodar as verificações com `--read-only`.
3. Deploy, uma função por vez:
   - `supabase functions deploy garmin-auth --project-ref vhxwujoymxkxyiognual`;
   - em seguida `garmin-oauth-callback`;
   - por último `garmin-activities`.
4. **Portal:** no API Configuration Tool, para cada tipo em escopo (Activities, Manually Updated Activities, Dailies, Sleeps, Stress Details, Deregistrations, User Permissions Change), cadastrar a URL da função `garmin-activities` com o parâmetro `token` igual ao secret `GARMIN_WEBHOOK_TOKEN`. O valor é digitado direto no portal e nunca vai para doc ou chat. Deixar **Enabled** e desabilitar os tipos fora do escopo (Women's Health, Epochs, Activity Details/Files, Training, Courses). Se o domínio for novo, aguardar a revisão de segurança (24–48 h).
5. Tirar do On Hold. Usar a conta Garmin real só para sincronizar uma atividade (sem desconectar) e conferir, com `--read-only`:
   - linhas em `garmin_push_events` com status `processed`;
   - outcome `stored_raw`.
6. **Só depois de validar o payload real** e com autorização: ligar `GARMIN_NORMALIZE_ACTIVITIES` e `GARMIN_NORMALIZE_HEALTH`, e então `garminHomeCardEnabled` (após aprovação no Figma, num build novo).

**GO de produção** exige: 046 aplicada, as 3 funções publicadas, PUSH real `processed`, desconexão testada numa conta de teste (nunca na real) e o contrato lido.

## Rollback

| Passo | Rollback |
|---|---|
| Funções | Redeploy da versão anterior pelo commit `6c89a8d`: garmin-auth v5, garmin-oauth-callback v3, garmin-activities v4. |
| 046 | Rollback no fim do SQL, com os endpoints em On Hold antes. |
| Normalização | Remover os secrets `GARMIN_NORMALIZE_*`. |
| Card Home | `garminHomeCardEnabled = false`. |
| Portal | On Hold. A Garmin guarda os eventos e reenvia. |

## Matriz oficial (R01–R33) depois da Rev 2.1

| Req. | Antes | Agora (local) | Pendência |
|---|---|---|---|
| R01–R05, R10, R14–R16 | COMPLIANT | COMPLIANT | — |
| R06 Margem de 600 s | NOT IMPLEMENTED | COMPLIANT (código) | deploy |
| R07 Refresh e rotação | NOT IMPLEMENTED | COMPLIANT (código) | deploy |
| R08 Bearer não vencido | PARTIALLY | COMPLIANT (código) | deploy |
| R09 partner-gateway | NON-COMPLIANT | COMPLIANT (código) | deploy |
| R11 DELETE registration | NON-COMPLIANT | COMPLIANT em `garmin-auth`; PARTIALLY em `delete-user-account` | deploy e R1.4 |
| R12 deregistrations | COMPLIANT / NOT VERIFIED | COMPLIANT (código e teste) | PUSH real |
| R13 permissions | COMPLIANT | COMPLIANT (código e teste) | PUSH real |
| R17 Endpoints Enabled | NOT VERIFIED | NOT VERIFIED | portal |
| R18 200 antes de processar | PARTIALLY | COMPLIANT (código) | 046 e deploy |
| R19 Reenvio | PARTIALLY | COMPLIANT (código): 500 em falha de gravação, 200 idempotente | 046 e deploy |
| R20 Resumos atualizados | NON-COMPLIANT | COMPLIANT (código e teste) | 046 e deploy |
| R21 Armazenar em tempo hábil | NON-COMPLIANT | COMPLIANT (código): conteúdo minimizado guardado mesmo com normalização desligada | 046 e deploy |
| R22 Offset | PARTIALLY | COMPLIANT (código) | 046 |
| R23 Campos de atividade | COMPLIANT (off) | COMPLIANT (off) | payload real |
| R24 Atividade + daily | N/A | N/A (sem soma; política proposta) | produto |
| R25 Activity Files | NOT IMPLEMENTED | NOT IMPLEMENTED (fora do escopo) | P3 |
| R26 Women's Health | N/A | N/A (descartado na recepção) | — |
| R27 Training/Courses | N/A | N/A | futuro |
| R28 "Garmin Connect™" | NON-COMPLIANT | NON-COMPLIANT (proposta pronta) | aprovação visual |
| R29 "Garmin [modelo]" | NON-COMPLIANT (latente) | PARTIALLY: `deviceName` persistido (046); UI pendente | aprovação visual |
| R30 Secundário/export | N/A (latente) | N/A | — |
| R31 IA/combined | N/A | N/A: HAVOK continua só WHOOP | contrato |
| R32 Tag | PARTIALLY | PARTIALLY: card desligado; regra na spec | aprovação visual |
| R33 Contrato | NOT VERIFIED | NOT VERIFIED | jurídico |

## Itens do plano (1–16)

| # | Status |
|---|---|
| 1 Portal | HOLD (externo): passos acima |
| 2 Refresh | Feito (local) |
| 3 Desconexão honesta | Feito (local) |
| 4 Card Home por conexão | Feito e desligado (HOLD visual) |
| 5 Payload e 200 antes | Feito (local); depende da 046 |
| 6 Substituir resumos | Feito (local) |
| 7 partner-gateway | Feito (local) |
| 8 `deviceName` e offset | Feito no backend (046); atribuição na UI em HOLD visual |
| 9 "Garmin Connect™" e ícone | HOLD visual (proposta na spec) |
| 10 Allowlist de IP e limite de corpo | Feito (allowlist opcional e desligada até confirmar o IP real atrás do proxy) |
| 11 `last_push_at` | Feito como `last_data_at` no `status` (derivado da 046) |
| 12 Ligar normalização | HOLD (payload real e autorização) |
| 13 Minimização | Feito no código (campos e tipos); portal em HOLD |
| 14 Contrato | HOLD (jurídico) |
| 15 Health API | Recepção e normalizadores feitos (off); consumo em HOLD |
| 16 Training, Courses, Files | Fora do escopo (proibido nesta revisão) |

## Testes

- **Deno, 111 no total.**
  - `garmin_test.ts`: 18 testes.
  - `garmin_tokens_test.ts`: 19 testes. Token válido ou expirado; refresh ok, concorrente, rejeitado e transitório; rotação; desconexão com token expirado; falha temporária; 401 sem revogação; endpoints; contrato legado.
  - `garmin_ingest_test.ts`: 16 testes, os 12 cenários do R2.6 com fixtures sintéticas.
  - `supabase/tests`: inalterado.
- **Flutter, 1030 no total.**
  - Goldens da seção: 8 casos, idênticos aos da baseline.
  - `home_wearable_section_test.dart`: 13 testes.
  - `garmin_home_state_test.dart`: 5 testes.
- **QA físico pendente:** só depois da publicação (`GARMIN_QA_CHECKLIST.md` §Rev 2.1).

## Decisões tomadas sem orientação explícita

1. **WHOOP fora do registro.** Continua embutido na seção para garantir lógica e pixels idênticos, em vez de virar um `HomeWearableProvider`.
2. **Ordem dos cards:** WHOOP, depois os extras na ordem do registro, depois "Conectar". Não há ordenação por dado recente, para que o card da frente não mude sozinho.
3. **Hash do conteúdo completo como idempotência.** A documentação não diz se o `summaryId` muda numa atualização. A chave lógica (início) mais o hash cobrem os dois casos.
4. **Retenção de 30 dias** para os eventos brutos e um limite de 48 h para o estado `stale`.
5. **Refresh oportunista no PUSH** (refresh token com menos de 14 dias), em vez de cron.
6. **`local_only` em credencial inválida:** apaga localmente sem fingir revogação, porque não há como agir na Garmin.
7. **Allowlist de IP opcional e desligada:** o IP real atrás do proxy do Supabase precisa ser confirmado antes de ligar.
8. **`deleteRegistration` legado mantido** com o mesmo contrato, para não alterar `delete-user-account`.
