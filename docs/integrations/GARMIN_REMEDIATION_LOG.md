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

- `supabase/migrations/20261226000046_garmin_durable_push.sql`, que cria:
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
2. Aplicar a 046: `supabase db query --remote=vhxwujoymxkxyiognual --yes -f supabase/migrations/20261226000046_garmin_durable_push.sql`. Depois, rodar as verificações com `--read-only`.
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

---

# Rev 2.2 — Pre-Deployment Gate & Final Stabilization (26/12/2026)

> Ponto de partida: `be49ec2`. Correções só locais. Continua sem deploy, migration, secret, portal ou dado real.

## S0 — Baseline e integridade do Git

- HEAD = `origin/main` = `be49ec2` no início. A ponta compilava e passava nos testes: 1030 Flutter, 111 Deno, 863 issues com 0 erros, 8 goldens, builds ok.
- **Inconsistência registrada:** os commits intermediários `feb70b9` e `7d0d7c7` **não compilam o app**. A remoção do `whoop_dashboard_widget.dart`, que já estava preparada, entrou no `feb70b9`, mas o `dashboard.dart` só foi ajustado no `194972b`. O histórico **não** foi reescrito (sem force push).
- Impacto: um `git bisect` ou checkout nesses dois commits quebra o build. As Edge Functions desses commits estão íntegras. Não use esses dois commits como alvo de rollback do app; use `8b77ec8` ou `194972b`+.

## S1 — Ciclo de vida do token (revisado)

**Problema encontrado.** A concorrência otimista da Rev 2.1 protegia só a **gravação**: duas funções podiam enviar o **mesmo** refresh token à Garmin. O D01 §3 diz que cada renovação devolve um refresh novo e que se deve usar "o último recebido". A segunda chamada recebia `invalid_grant` e marcava `reauth_required` **antes** de a primeira gravar. Depois, a gravação da primeira falhava pela condição. Resultado: tokens novos perdidos e usuário obrigado a reconectar.

**Correção, a menor segura** (`_shared/garmin_tokens.ts`, colunas `refresh_lease_id` e `refresh_lease_until` na 046):

1. Só quem ganha o **lease** (UPDATE condicional, 30 s) chama a Garmin. O lease protege a **operação externa**, não só a gravação.
2. A gravação e o `reauth` dependem do `lease_id`, não do `updated_at`. Uma mudança de permissões no meio não derruba a renovação.
3. Quem perde o lease espera o vencedor (até cerca de 5 s) e usa o token dele. Se ele não aparecer, devolve `transient`, **nunca** `reauth`.
4. `invalid_grant` (400/401) só é tratado como recusa definitiva por quem detém o lease.
5. **Repetição só em 429/503** (pedido certamente não processado). Rede, timeout ou 500 são ambíguos, porque a rotação pode ter ocorrido: não repete com o mesmo refresh e devolve `transient`.
6. Timeout de 10 s no token endpoint, menor que o lease.

Testes reais de concorrência: 3 renovações paralelas resultam em **1** chamada à Garmin, 3 sucessos e nenhum `reauth`. Cobertos também: lease ativo de outro processo, lease vencido reassumido, permissões alteradas durante a renovação e reutilização sequencial.

| Pergunta (S1) | Resposta |
|---|---|
| 1. Rotação | Refresh novo gravado a cada renovação. Se a resposta não trouxer refresh, o atual é mantido. |
| 2–4. Concorrência | O lease protege a chamada externa. Testado com chamadas paralelas. |
| 5. `invalid_grant` | `reauth_required`, só com o lease. A desconexão vira `local_only`. |
| 6. Expiração e falhas | Margem de 600 s. Transitório devolve `transient` sem marcar reauth. |
| 7. Inativas | Refresh vence em 3 meses. Renovação oportunista quando o refresh tem 14 dias ou menos de vida, no PUSH **e** no `status` (ao abrir Configurações). Sem cron. Sem PUSH e sem abrir o app por mais de 3 meses: a desconexão vira `local_only` (risco residual R-1). |
| 8. Desconectar após expirar | Renova (com lease) e faz o DELETE. Testado. |
| 9. Conexões existentes | Colunas nullable (`lease null` = livre). A conexão real atual segue sem ação. **Dependência:** `garmin-auth` e `garmin-activities` novas exigem a 046 aplicada antes. |

**Risco residual R-1 (ambiguidade).** Se a Garmin rotacionar e a resposta se perder (rede ou timeout), o refresh guardado fica velho. A próxima renovação recebe `invalid_grant` e o usuário precisa reconectar. Isso é inerente ao protocolo e não tem correção do lado do BLDR.

## S2 — Recepção durável (revisada)

Sequência implementada: **Receive → Authenticate** (token em tempo constante e IP opcional) **→ Validate** (tamanho e JSON) **→ Persist** (INSERT em lote) **→ ACK 200 → Process** (`waitUntil`) **→ Normalize** (desligado).

- **Persistência antes do 200:** se a gravação falhar, responde 500 e a Garmin reenvia de hora em hora por 7 dias. A gravação é uma consulta de usuários mais um INSERT em lote, de dezenas de ms, bem abaixo do prazo de 30 s.
- **Background:** `EdgeRuntime.waitUntil` (o mecanismo do Supabase Edge Runtime). Sem ele (local), aguarda antes de responder.
- **Claim atômico** (`garmin_claim_push_events`, `FOR UPDATE SKIP LOCKED`): dois processadores nunca pegam a mesma linha. Testado em SQL isolado e em Deno.
- **Interrompido** (instância morreu em `processing`): o lease de 5 min vence e a linha volta a ser elegível. As tentativas contam no claim, então uma linha que derruba a instância não entra em loop.
- **Retry:** backoff exponencial de 2, 4, 8, 16 min, com teto de 6 h, e no máximo 5 tentativas. Depois disso a linha vira **`dead`**: fica guardada, aparece nas contagens e não é purgada por 90 dias. `garmin_mark_stuck_dead` cobre linhas presas.
- **Inválido permanente:** `ignored/invalid` (sem retry).
- **Desconectado após a recepção:** `ignored/disconnected`, sem recriar dados.
- **Idempotência:** (tipo, chave lógica, hash do conteúdo). Os efeitos são condicionais (veja S5).

**Pergunta obrigatória.** *Se o processamento falhar após o 200 e nenhum novo PUSH chegar, como o evento é recuperado?*

- **Hoje (código local):** pelo **modo dreno** `POST garmin-activities?mode=drain` com o header `x-cron-secret` (secret `CRON_SECRET` já existente, sem modo de transição). Ele executa o mesmo `processPending` (claim, lease, backoff). Sem uma chamada ao dreno, a linha **fica no banco** como `received`/`error`/`processing` e não se perde, mas **não é processada** até o próximo PUSH de qualquer usuário ou uma chamada manual ao dreno.
- **Proposta (HOLD — autorização específica):** um job pg_cron a cada 10 min que chama o dreno via `pg_net`, com o `CRON_SECRET` lido do Vault. Também diário: `garmin_mark_stuck_dead()` e `garmin_purge_push_events()`. O SQL do agendamento fica para depois da autorização (cria job em produção).
- Até o cron ser aprovado, o critério de publicação inclui um alarme: monitorar `select status, count(*) … where status in ('received','error','processing') and received_at < now() - interval '1 hour'` e acionar o dreno manualmente.

## S3 — Parecer sobre a migration 046 (revisada)

| Item | Parecer |
|---|---|
| RLS | `garmin_push_events`: RLS ativo e **FORCE**, sem policy (só service_role). `garmin_health_summaries`: SELECT do próprio usuário. Testado. |
| Grants | `revoke all` de public, anon e authenticated. Funções `security definer` com `search_path` fixo e execução só por service_role. Testado (anon e authenticated negados). |
| Isolamento | Testado: o usuário A não vê os resumos de B; anon não vê nada. |
| Índices | Elegíveis (`next_attempt_at`), `processing` (`claimed_at`), usuário e purge. |
| Constraints | Status fechado, `attempts ≥ 0`, unicidade de idempotência e **payload exige usuário** (testado). |
| Integridade referencial | `user_id → auth.users ON DELETE CASCADE` (testado). |
| Compatibilidade | Só tabelas novas e colunas nullable. As funções antigas (v5/v3/v4) continuam funcionando com a 046 aplicada. |
| Atividades existentes | Nenhuma linha alterada (testado: contagem e status preservados). |
| Locks | `lock_timeout 5s`. `ADD COLUMN` nullable sem default só mexe no catálogo (ms). |
| Retenção | Veja S4. |
| Idempotência | Reaplicação testada, inclusive depois do rollback. |
| Rollback | **Reescrito:** renomeia as tabelas (`*_rollback_046`) e não apaga dados. As colunas ficam. Testado. |
| Dados após publicação | Preservados no rollback. Exclusão definitiva só com autorização. |

**Teste:** `supabase/tests/garmin_046_migration_test.ts`, 8 casos em **Postgres isolado (PGlite, em memória)**, com stubs de auth e papéis. Nenhuma consulta foi feita em produção nesta revisão.

**Parecer:** GO técnico para aplicação, **quando autorizada**, na ordem da S9.

## S4 — Retenção, privacidade e minimização

- **Justificativa dos 30 dias** (proposta, **não** aprovada como definitiva): cobre o backoff (até cerca de 6 h × 5), o diagnóstico de payload real antes de ligar a normalização e o reprocessamento depois de uma correção.
- **Guardado:** só os campos listados em `minimizedPayload` (atividade sem GPS; dailies com FC de repouso; sleeps com score; stress com Body Battery), mais IDs Garmin e tempos.
- **Descartado antes da persistência:** conteúdo de usuário desconhecido, tipos fora do escopo (Women's Health, activityDetails/GPS, epochs, entre outros) e todos os campos não listados.
- **Expiração real:** `garmin_purge_push_events()` remove só `processed`/`ignored` vencidos e `dead` com mais de 90 dias. Pendentes nunca são purgados. **Não há agendamento** (HOLD junto com o cron do dreno). Sem ele, nada expira sozinho.
- **Desconexão:** os tokens são apagados. Eventos pendentes daquele usuário viram `ignored/disconnected`, sem recriar dados. **Pendente de decisão de produto:** apagar `garmin_health_summaries` e o payload dos eventos do usuário na desconexão. Proposta: sim, na mesma transação da desconexão (`delete from garmin_health_summaries where user_id = ?; update garmin_push_events set payload = null where user_id = ?`).
- **Exclusão de conta:** `ON DELETE CASCADE` remove eventos e resumos (testado). PUSH que chegar depois vira `unknown_user`, sem conteúdo. O `garmin_user_id` fica guardado por até 30 dias nessas linhas (identificador pseudônimo; risco residual R-3).
- **Licença Garmin:** não lida. Retenção, uso secundário e IA continuam sendo **gate** (R33).
- **Política de privacidade do BLDR:** já menciona Garmin. **Falta** declarar a retenção dos eventos brutos e a exclusão na desconexão. O texto depende da decisão acima (HOLD).
- Women's Health, GPS, HAVOK e BAE: nada coletado nem habilitado.

## S5 — Parecer sobre a atualização de resumos

Fonte: D02 §5.1, que diz que *updates* têm o mesmo início e tipo e "duração igual ou maior", e que "the latest summary should always take precedence".

Regra revisada (`healthReplaces`):

- Duração **maior** substitui.
- Duração **igual** substitui só se foi **entregue depois** (`received_at` do evento). Com isso, o reenvio atrasado de uma versão antiga não vence a nova (testado).
- Duração **menor** não é uma atualização pela definição oficial. É a reentrega de uma versão anterior e não substitui. A linha fica guardada como `superseded`, sem perda silenciosa.

A Health API não oferece versão nem timestamp de modificação. O `summaryId` não tem garantia documentada de estabilidade entre versões, por isso a chave é (usuário, tipo, início).

**Atividades** (D03): não há regra de duração, e uma edição (`manuallyUpdatedActivities`) pode **reduzir** a duração. **Correção:** vale a entrega mais recente (`source_event_at`, coluna nova na 046), nunca a duração (testado com edição de 3600 para 1200 s).

Proteções mantidas:

- Atividade confirmada ou descartada nunca muda (XP uma vez só).
- `summaryId` é único por provedor.
- `findOverlap` (50% ou mais) evita duplicar com WHOOP, Apple Health ou BLDR.

## S6 — Proposta para `delete-user-account` (NÃO aplicada)

Mudança mínima no bloco Garmin (linhas 49–54). Os demais passos, inclusive Apple, Google, WHOOP, RevenueCat e Stripe, ficam intactos:

```ts
// antes: steps.garmin = (await deleteRegistration(garmin.access_token)) ? 'revoked' : 'failed'
const cfg = readGarminConfig()
steps.garmin = cfg
  ? await disconnectGarmin({
      ...supabaseTokenDeps(admin, (rt) => refreshTokens(cfg, rt)),
      deregister: (at) => deregisterUser(at),
      deleteTokens: async (uid) => { await admin.schema('bldr_club').from('garmin_tokens').delete().eq('user_id', uid) },
    }, user.id, { forceLocal: true }).catch(() => 'local_only')
  : 'local_only'
```

- **Renovação:** feita, com lease.
- **Revogação:** `revoked` ou `already_removed`.
- **Falha transitória ou credencial inválida:** `forceLocal` garante `local_only`. A exclusão **nunca** é bloqueada.
- **Dados Garmin:** a exclusão do `auth.users` apaga por cascade eventos, resumos, tokens e atividades.
- **Eventos pendentes:** apagados pelo cascade. Os que estiverem em processamento caem no guard `disconnected`, porque os tokens já não existem.
- **Sem recriação:** PUSH posterior vira `unknown_user`, sem conteúdo.
- **Orientação manual:** quando `steps.garmin = 'local_only'`, a resposta da função inclui `garmin_manual_revoke: true`. O app mostra: "Remova o BLDR em Garmin Connect › Configurações › Aplicativos conectados". O texto depende de aprovação e dos `.arb`.

**Status:** HOLD, aguardando autorização específica para alterar e publicar.

## S7 — Carrossel

- O WHOOP permanece em **fluxo especial**, embutido na seção por compatibilidade (lógica e pixels idênticos). Não houve nova refatoração.
- **Problema encontrado:** se `GetGarminStatus` falhasse sem snapshot, o card sumia (falha era tratada como "desconectado").
- **Correção:** o provider lança erro em vez de devolver `false`. A seção mantém o último estado conhecido e, sem nenhum, faz **uma** nova tentativa após 3 s. Métricas indisponíveis nunca escondem o card; só a conexão decide. Testes novos cobrem os dois casos.
- O card Garmin continua atrás de `garminHomeCardEnabled = false`. Os 8 goldens continuam idênticos.

## S8 — Tabela definitiva do portal (API Configuration Tool)

Evidência do proprietário (sem alteração):

- Daily Health Stats, Activity, Women's Health, Courses e Training aparecem como Approved/Enabled, com **0 endpoints**.
- URLs vazias.
- Partner Verification ainda não executado.
- Enterprise não contratado.

Nenhum PING/PULL nem histórico é pressuposto (Starter = push-only).

**URL (todas as linhas):** `https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-activities` — sem query string (Rev 2.3; substitui a versão com `?token=`). Os nomes abaixo são os tipos de resumo da documentação; o rótulo exato pode variar no portal, e é preciso conferir a correspondência ao cadastrar.

**Prioritários (ativar nesta ordem):**

| # | Endpoint (portal) | Tipo PUSH | Campos usados | Finalidade | Persistência | Normalização | Enabled | On Hold | Critério de teste |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Deregistrations | `deregistrations` | userId | revogação pelo usuário | evento (sem conteúdo) | apaga tokens | Sim | não | remover o app no Garmin Connect (conta de teste) apaga os tokens |
| 2 | User Permissions Change | `userPermissionsChange` | userId, permissions, changeTimeInSeconds | atualizar permissões | evento | atualiza lista | Sim | não | desligar o compartilhamento atualiza `permissions` |
| 3 | Activities | `activities` | §6.1 minimizado (sem GPS) | atividades para confirmação/XP | evento → `wearable_activities` | `GARMIN_NORMALIZE_ACTIVITIES` (off) | Sim | sim até validar | Data Generator gera linha `processed/stored_raw` |
| 4 | Manually Updated Activities | `manuallyUpdatedActivities` | idem | edições | idem | idem (vale a entrega mais recente) | Sim | sim até validar | editar uma atividade gera uma segunda linha; update só se `pending` |
| 5 | Dailies | `dailies` | restingHeartRateInBeatsPerMinute, calendarDate, offset | FC de repouso no card | evento → `garmin_health_summaries` | `GARMIN_NORMALIZE_HEALTH` (off) | Sim | sim até validar | versão maior substitui (§5.1) |
| 6 | Sleeps | `sleeps` | overallSleepScore.value, durationInSeconds | sono no card | idem | idem | Sim | sim até validar | idem |
| 7 | Stress Details | `stressDetails` | timeOffsetBodyBatteryValues | Body Battery no card | idem | idem | Sim | sim até validar | último offset gravado |

**Futuros (não configurar agora):** Activity Details, Activity Files (callbackURL, 50/min), Epochs, HRV, Pulse Ox, Respiration, Body Composition, User Metrics, Health Snapshot, Blood Pressure, Skin Temperature. Exigem consumidor aprovado e minimização.

**Fora do escopo (deixar URL vazia ou desabilitado):** Women's Health (todos os tipos), Training API e Courses API (proibidos nesta revisão), MoveIQ, Nutrition e Hydration. Recomendação: desmarcar as APIs Women's Health, Courses e Training na configuração do app, se o portal permitir, para que não apareçam no consentimento (minimização). Isso depende de autorização.

## S9 — Publicação controlada (não executada)

Dependências:

- `garmin-auth` e `garmin-activities` novas **exigem** a 046 (colunas de lease, claim e `garmin_push_events`).
- `garmin-oauth-callback` nova independe dela (só muda o endpoint de `/user/*`).
- As funções antigas funcionam com a 046 aplicada. Portanto: **migration primeiro, funções depois**, e qualquer subconjunto publicado continua coerente.

| # | Etapa | Interromper / rollback se… |
|---|---|---|
| 1 | Gates: este relatório aprovado, autorização de migration e deploy. Contrato lido **antes da etapa 12**. | falta qualquer autorização |
| 2 | Confirmar no portal: 0 endpoints e URLs vazias | houver endpoint ativo: colocar On Hold antes de seguir |
| 3 | Aplicar a 046 (`db query --remote … -f`) | erro ou lock timeout: parar (a transação desfaz) |
| 4 | Verificações pós-migration (somente leitura, no fim do SQL) | qualquer privilégio indevido ou contagem de atividades diferente: rollback (rename) |
| 5 | `supabase functions deploy garmin-auth --project-ref vhxwujoymxkxyiognual` | `status` com erro no app: redeploy da v5 |
| 6 | `… deploy garmin-oauth-callback …` | conexão de **conta de teste** falha: redeploy da v3 |
| 7 | `… deploy garmin-activities …` | smoke (8) falha: redeploy da v4 |
| 8 | Smoke sem conta real: POST sem token → 401; token certo e corpo vazio → 200 `{received:0}`; JSON inválido → 400; dreno sem `x-cron-secret` → 401 | qualquer resposta diferente: redeploy anterior |
| 9 | Portal: cadastrar a URL nos 7 prioritários, os de dados **On Hold** | erro de revisão de domínio: aguardar 24–48 h |
| 10 | Data Generator da Garmin, se disponível no portal, com usuário de teste | 500 ou nenhuma linha gravada: On Hold e análise |
| 11 | Recepção e persistência: linhas `processed/stored_raw`, payload minimizado, nenhum `dead`, nenhuma pendência com mais de 1 h | `dead` ou pendência parada: On Hold e dreno manual |
| 12 | Normalização validada com payload real; ligar `GARMIN_NORMALIZE_*` (secret, autorização) | valores incoerentes: remover o secret (as linhas continuam como raw) |
| 13 | Aprovação no Figma e build com `garminHomeCardEnabled = true` | regressão visual: build com a flag false |
| 14 | QA físico (`GARMIN_QA_CHECKLIST.md`) | qualquer item crítico falhar: voltar à etapa anterior |
| 15 | Partner Verification (portal) | reprovação: corrigir e reexecutar |

Rollback geral: veja §Rollback (Rev 2.1). A 046 agora tem rollback que preserva dados.

## Parecer GO/HOLD individual

| Item | Parecer |
|---|---|
| Migration 046 | **GO técnico**, HOLD de autorização |
| Cron do dreno, purge e dead (pg_cron) | **HOLD** (autorização específica; proposta acima) |
| `garmin-auth` | **GO** após a 046 |
| `garmin-oauth-callback` | **GO** (independente) |
| `garmin-activities` | **GO** após a 046; dados reais só com o dreno agendado ou monitoramento manual |
| `delete-user-account` | **HOLD** (proposta S6) |
| Portal: Deregistrations e Permissions | **GO** após a etapa 8 |
| Portal: Activities e Health | **GO CONDICIONAL** (On Hold até o Data Generator) |
| Normalização | **HOLD** (payload real e contrato) |
| Card Garmin na Home | **HOLD** (Figma) |
| Branding D09 | **HOLD** (Figma) |
| Contrato Garmin | **HOLD** (jurídico): gate da normalização, retenção e qualquer IA |
| Partner Verification | **HOLD** (depois do QA) |

## Riscos residuais

- **R-1:** rotação com a resposta perdida exige reconexão (inerente ao protocolo).
- **R-2:** sem o cron, pendências esperam o próximo PUSH ou o dreno manual.
- **R-3:** `garmin_user_id` em linhas `unknown_user` por até 30 dias, e nada expira enquanto o purge não for agendado.
- **R-4:** o rótulo exato dos endpoints no portal precisa ser conferido.
- **R-5:** a allowlist de IP fica desligada até confirmar o `x-forwarded-for` atrás do proxy.
- **R-6:** os commits `feb70b9` e `7d0d7c7` não compilam o app.
- **R-7:** resumos com duração menor entregues depois são tratados como reentrega; se a Garmin algum dia mandar uma correção legítima menor, ela fica guardada como `superseded` e exige revisão.

## Decisões tomadas sem orientação explícita (Rev 2.2)

1. **Lease de 30 s em colunas novas de `garmin_tokens`**, em vez de lock no banco. Funciona via PostgREST e não precisa de RPC.
2. Repetir a renovação **só em 429/503**.
3. Renovação oportunista também no `status`, condicionada a 14 dias e com lease.
4. Backoff de 2^n min, teto de 6 h, 5 tentativas, estado `dead` retido por 90 dias.
5. Dreno autenticado pelo `CRON_SECRET` já existente, sem modo de transição.
6. Precedência em empate de duração pela ordem de entrega da Garmin. Atividades pela entrega mais recente.
7. Rollback por rename, nunca drop.
8. Teste SQL com PGlite (Postgres em WASM), porque não há Postgres ou Docker local.

## Rev 2.2 — Publicação executada (26/12/2026, autorizada: "Authorize 046 + deploys")

Etapas 3–8 da S9. Nada além disso foi feito: portal, secrets, normalização, card, `delete-user-account` e o cron continuam como estavam.

| Etapa | Resultado |
|---|---|
| Pré-checagem (somente leitura) | 225 `wearable_activities`, 1 conexão Garmin, tabelas novas inexistentes. A única consulta longa era a replicação do Realtime, sem lock nas tabelas afetadas. |
| 3. Migration 046 | Aplicada (`supabase/migrations/20261226000046_garmin_durable_push.sql`), sem erro. |
| 4. Pós-migration (somente leitura) | Tabelas criadas. anon e authenticated **sem** acesso a `garmin_push_events` nem ao claim. `garmin_health_summaries` só com SELECT para authenticated (RLS ativo). RLS e FORCE em `garmin_push_events`, sem policy. 2 colunas de lease e 7 de atividade. **225 atividades (inalterado)**. Conexão Garmin preservada (`connected`, lease nulo). 0 eventos. As funções `security definer` pertencem a `postgres` (bypassrls), então o claim funciona com FORCE RLS. |
| 5. `garmin-auth` | **v6** (antes v5), `verify_jwt = true`. Smoke: sem JWT → 401. |
| 6. `garmin-oauth-callback` | **v4** (antes v3). Smoke: sem state → 302 para `bldr://garmin/callback?result=invalid`. |
| 7. `garmin-activities` | **v5** (antes v4), `verify_jwt = false`. |
| 8. Smoke sem conta real | GET → 405; POST sem token → 401; token errado → 401; dreno sem `x-cron-secret` → 401 (o `CRON_SECRET` existe, senão seria 503). **Não executado:** POST com o token correto, porque exigiria ler o valor do secret, o que não é permitido. Fica para a etapa 10 (Data Generator). |
| `delete-user-account` | v54, não tocado. |

**Rollback disponível:** redeploy de garmin-auth v5, callback v3 e activities v4 (commit `6c89a8d`). Todas funcionam com a 046 aplicada. Da 046: bloco de rollback por rename.

**Próximas etapas (dependem de autorização ou de ação do proprietário):**

- **9.** Portal: cadastrar os 7 endpoints prioritários, os de dados em On Hold (tabela §S8).
- **10.** Data Generator.
- **11.** Validação de recepção e persistência.
- **Cron do dreno e do purge:** HOLD.
- **12–15.** Normalização, card, QA e Partner Verification: HOLD.

## Rotação do `GARMIN_WEBHOOK_TOKEN` (26/12/2026, autorizada pelo proprietário)

- O valor original não foi recuperável:
  - nenhum arquivo local nem o histórico do shell o contém;
  - a cópia no Vault existe, mas a CLI não decifra (`permission denied for function _crypto_aead_det_decrypt`).
- Dependências verificadas antes de rotacionar:
  - só `garmin-activities` lê o secret;
  - 0 eventos Garmin recebidos, nem em `garmin_push_events` nem em `wearable_webhook_events`;
  - nenhum cron job nem função SQL usa o secret;
  - o portal está com 0 endpoints, conforme o proprietário.
- Novo token de 256 bits (`openssl rand`), gravado **só** nesse secret por `--env-file` temporário (600), apagado logo depois. O digest do secret confere com o token gerado.
- Validação da `garmin-activities` v5:
  - token novo e corpo `{}` → 200 `{received:0}`;
  - token errado → 401; sem token → 401; JSON inválido → 400;
  - nenhuma linha gravada; conexão Garmin intacta.
- A URL completa foi entregue na área de transferência do Mac. O valor não está no Git, nos docs nem nos logs desta sessão.
- **Pendências:**
  - A cópia do token no Vault (`GARMIN_WEBHOOK_TOKEN`) ficou **desatualizada**. Hoje nada a usa; atualizar exige autorização.
  - Os logs de requisição da plataforma Supabase podem registrar a query string. Isso é inerente à autenticação por `?token=` exigida pela Garmin.

## Rev 2.3 — autenticação do PUSH sem credencial na URL (26/12/2026)

**Diagnóstico (logs de borda, só metadados):** as entregas de 15:59:55 e
16:01:59 UTC vieram da Garmin (User-Agent `Garmin Health API`, IP nas faixas
publicadas, rede GARMIN INTERNATIONAL INC.) e chegaram **sem query string**:
401. A documentação não prevê segredo compartilhado nem query params; os
sinais documentados são as faixas de IP (§4) e o header `garmin-client-id`
(exemplo do §8.3). O token da v5 apareceu completo nos logs da plataforma
(testes manuais com `?token=`) e é tratado como exposto.

**Implementação (local, testada; não publicada):**
- `_shared/garmin_webhook_auth.ts` (`authorizeGarminPush`):
  - Garmin: IP de `cf-connecting-ip` (ou `x-real-ip`) nas faixas → senão 403;
    `x-forwarded-for` deixou de ser usado (forjável).
  - `garmin-client-id` == `GARMIN_CLIENT_ID` em tempo constante: observado
    (log só com booleanos `client_id_present`/`client_id_matches`) e
    obrigatório com `GARMIN_REQUIRE_CLIENT_ID=true` (401/503).
  - Teste manual: header `x-bldr-webhook-token` == `GARMIN_WEBHOOK_TOKEN`.
  - `?token=` ignorado; `GARMIN_ENFORCE_IP_ALLOWLIST` removida (IP sempre exigido).
- `garmin-activities/index.ts` usa o módulo; o resto do fluxo não mudou.
- Testes: `garmin_webhook_auth_test.ts` (8) + `clientIp` ajustado; Deno 137/137.

**Publicação (pendente de autorização), em ordem:**
1. Deploy de `garmin-activities` (v6). Validar: POST sem header de fora → 403;
   header manual correto → 200 `{received:0}`; errado → 401.
2. Trocar `GARMIN_WEBHOOK_TOKEN` (encerra o token exposto). Valor só no
   Keychain/clipboard; nunca em URL.
3. Portal: substituir as URLs pela URL sem query string.
4. Aguardar reenvio/Data Generator → linha `processed`/`stored_raw` e log
   `client_id_matches: true`.
5. Só então `GARMIN_REQUIRE_CLIENT_ID=true` (ajuste de secret, com autorização).

### Rev 2.3 — publicação (26/12/2026, autorizada)
- `garmin-activities` publicada (v6 do código; versão 8 na plataforma), `verify_jwt = false`.
- `GARMIN_WEBHOOK_TOKEN` trocado: o token exposto nos logs deixou de valer. O novo não foi guardado em nenhum lugar; para testes manuais, gerar outro.
- Validação (sem gravar dados): header manual → 200 `{received:0}`; header errado → 401; sem header de IP não-Garmin → 403; `x-forwarded-for` forjado → 403; `?token=` → 403. `garmin_push_events` = 0, 225 atividades, conexão `connected`.
- Pendente: no portal, URL sem query string; aguardar PUSH real (`processed`/`stored_raw`, log `client_id_matches`); depois `GARMIN_REQUIRE_CLIENT_ID=true` (com autorização).

### Rev 2.3 — primeiro PUSH real aceito (26/12/2026, 16:22:57 UTC)
- Data Generator (Activities) → POST 200 da Garmin (User-Agent `Garmin Health API`).
- Log: `origem {"via":"garmin","client_id_present":true,"client_id_matches":true}` — a Garmin envia `garmin-client-id` e ele confere.
- 6 eventos `activities` `processed`/`stored_raw`, 1 tentativa, sem erro, todos ligados ao usuário da conexão. Payload minimizado (15 chaves, sem GPS).
- Isolamento: 0 atividades Garmin, 0 resumos de saúde; normalização desligada; conexão `connected`.
- Próximo: `GARMIN_REQUIRE_CLIENT_ID=true` (autorização), depois habilitar os demais tipos no portal.
- 26/12/2026: `GARMIN_REQUIRE_CLIENT_ID=true` aplicado (autorizado). Garmin sem `garmin-client-id` correto → 401. Smoke externo: 403 (IP). Confirmação no modo obrigatório: próxima entrega real com `client_id_matches: true` e 200.
- 26/12/2026 16:25 UTC: modo obrigatório confirmado com entrega real (Data Generator, `dailies`): `via: garmin`, `client_id_matches: true`, 2 eventos `processed`/`stored_raw`, 0 erros. Isolamento mantido (0 atividades Garmin, 0 resumos).

## Rev 2.4 — Final Release (26/12/2026)
- Eventos simulados: coluna `simulated` (migration 047), `GARMIN_SIMULATION_MODE`; simulado → `processed`/`simulated`, nunca normaliza nem aplica controle. Os 12 eventos do Data Generator são marcados pela 047.
- Cron (047): `garmin-push-drain` (*/10, dreno com x-cron-secret do Vault), `garmin-push-stuck` (horário), `garmin-push-purge` (diário 03:30, fila operacional).
- `delete-user-account`: `disconnectGarmin(forceLocal)` antes de excluir; dados somem na cascata.
- HAVOK lê só WHOOP; nenhum dado Garmin chega à IA.
- Testes: Deno 138/138; Flutter 960/960; `dart analyze lib` 0 erros.
- Produção (047, flag de simulação, deploys) aguardando aprovação: bloqueado pelo modo automático.
- Fechamento consolidado: `GARMIN_FINAL_RELEASE.md`.

### Rev 2.4 — publicação (26/12/2026, autorizada)
- Migration 047 aplicada: 12/12 eventos marcados `simulated`; jobs `garmin-push-drain` (*/10), `garmin-push-stuck` (:07), `garmin-push-purge` (03:30) ativos.
- `GARMIN_SIMULATION_MODE=true`. Publicadas: `garmin-activities` (versão 12 na plataforma) e `delete-user-account` (versão 60), ambas `verify_jwt=false` como antes.
- Validação: 1º dreno agendado (16:40 UTC) `succeeded`, HTTP 200 `{processed:0, errors:0}`; dreno sem secret 401; webhook de fora 403; delete sem JWT 401, GET 405.
- Preservação: 226 atividades (todas WHOOP), 0 atividades Garmin, 0 resumos, conexão `connected`.
- Antes de usuários reais: desligar `GARMIN_SIMULATION_MODE` junto com a ativação da normalização (após contrato).


## 2026-12-26 — Garmin → BAE → HAVOK interno

- `garmin_internal.ts`: gate interno fail-closed e `composeGarminInsight`, sobre o `garminMetrics` existente.
- `index.ts`: dados lidos só depois da chamada ao modelo; resumo em `response_data.garminInsight`; log `havok garmin_internal` sem métricas.
- App: consentimento interno separado na tela universal de wearables e `HavokGarminInsightCard`.
- Migration 050 criada e **não aplicada**. Nenhuma flag alterada. Nenhum dado real modificado.


## 2026-12-26 — Paridade funcional (respostas contextuais)

- `garmin_answer.ts` + `index.ts`: perguntas Garmin respondidas pelo BAE sem o modelo.
- Migration 050 aplicada; secrets `HAVOK_GARMIN_INTERNAL`, `GARMIN_INTERNAL_POLICY_VERSION` e `HAVOK_GARMIN_INTERNAL_SCOPE=INTERNAL`; v65 publicada.
- Conta de teste conferida com a allowlist do BAE (digest). Nenhum dado real alterado; conexão Garmin preservada. `GARMIN_AI_*` não criadas.

## 2026-12-27 — Verificação de GARMIN_SIMULATION_MODE (antes do QA v66)

- Valor efetivo em produção (comparação por digest): `GARMIN_SIMULATION_MODE=false`;
  `GARMIN_NORMALIZE_ACTIVITIES=true`; `GARMIN_NORMALIZE_HEALTH=true`;
  `GARMIN_REQUIRE_CLIENT_ID=true`. Nenhuma alteração foi necessária: a flag
  não bloqueia a operação real. A nota "desligar antes de usuários reais",
  acima, já estava cumprida.
- Credenciais e endpoints: `GARMIN_CLIENT_ID`, `GARMIN_CLIENT_SECRET`,
  `GARMIN_WEBHOOK_TOKEN` e `GARMIN_REDIRECT_URI` presentes. Funções
  `garmin-auth` v14, `garmin-oauth-callback` v12 e `garmin-activities` v16
  ativas. O webhook sem autenticação devolve 403.
- Conexão da conta de testes: `connected`, com ACTIVITY_EXPORT e
  HEALTH_EXPORT, desde 26/12 01:47 UTC. **Não é preciso reconectar.**
- Eventos: só os 12 eventos de simulação de 26/12 (`simulated`,
  `stored_raw`). **Nenhum PUSH real chegou desde a conexão.**
- Plano Starter: só PUSH, sem histórico nem backfill. Os dados reais chegam
  apenas quando o relógio sincroniza dados NOVOS com o Garmin Connect depois
  da conexão; nada anterior é enviado.
- Se nada chegar depois de uma sincronização do relógio: conferir no Garmin
  Developer Portal (acesso do responsável) se os endpoints de PUSH apontam
  para `.../functions/v1/garmin-activities` no ambiente da chave em uso.
