# Garmin — APIs, entrega e pipeline de dados (G3/G4)

Read-only, 2026-12-26. Fontes: D02 Health API 2.1 (30/10/2026), D03 Activity
API 2.1, D04 Courses 2.0, D05 Women's Health 2.0, D06 Start Guide 2.0
(15/10/2026), D08 Training API V2 2.0.

## Modelo de entrega (D06 §2.3, D02 §4, D03 §4)

- Acesso **Starter**: até 1.000 usuários, **só PUSH**, **sem histórico**
  (sem backfill), 1 client ID. PING/PULL e Historical = Enterprise.
- PUSH: HTTPS POST com JSON `{ <tipo>: [ {userId, summaryId, …} ] }`.
  Timeout 30 s. **Responder 200 antes de processar.** Sem 200 → reenvio de
  hora em hora por até 7 dias. Validação de origem documentada: faixas de IP
  (D02/D03 §4). Não há assinatura nem header de autenticação.
- Cada tipo de resumo tem sua URL no API Configuration Tool
  (`apis.garmin.com/tools/endpoints`), com Enabled / On Hold.

## Implementação atual — `garmin-activities`

| Item | Status | Evidência / risco |
|---|---|---|
| Aceita POST JSON no formato `{tipo:[…]}` | COMPLIANT | `pushEntries` |
| Autenticação por `?token=` na URL | COMPATÍVEL | a Garmin chama a URL cadastrada com a query; não exige header. Risco P2: token aparece em logs de request. Complementar com allowlist das faixas de IP documentadas |
| Responder 200 antes de processar | **PARTIALLY** | processa tudo (insert, lookups, upsert) e só depois responde. Lotes grandes podem passar de 30 s → reenvio |
| Deduplicação de reenvio | COMPLIANT | `trace_id` (tipo+userId+summaryId) como PK |
| **Atualizações de resumo** | **NON-COMPLIANT** | D02 §5.1: atualização = mesmo usuário, mesmo tipo e mesmo início, duração ≥ anterior; deve **substituir** o registro. O código não tem essa regra: se o `summaryId` se repete, a atualização é descartada como duplicata (`trace_id`); se muda, as duas versões coexistiriam (contagem dupla). O documento não diz qual dos dois acontece — confirmar com payload real |
| **Guarda do payload** | **NON-COMPLIANT** | o comentário diz "nada se perde", mas só são gravados metadados (`trace_id`, tipo, id, status). Com a normalização desligada, **o conteúdo do resumo é descartado** após o 200. Starter não tem backfill → perda definitiva |
| Tipos Health (dailies, sleeps, stressDetails, hrv…) | NOT IMPLEMENTED | se habilitados no portal com esta URL, viram `stored_raw` (sem dados) |
| Activity Files (FIT/GPX/TCX) | NOT IMPLEMENTED | callbackURL ignorado (limite Starter 50/min) |
| `manuallyUpdatedActivities` / `moveIQActivities` | NOT IMPLEMENTED | sem regra (D03 permite aceitar ou ignorar) |
| Normalização de `activities` | COMPLIANT nos campos, **desligada** | `normalizeGarminActivity` usa `summaryId`, `startTimeInSeconds`, `durationInSeconds`, `averageHeartRateInBeatsPerMinute`, `maxHeartRateInBeatsPerMinute`, `activeKilocalories`, `distanceInMeters` — todos confirmados no D03 §6.1. Ausente → null (não vira zero). `GARMIN_NORMALIZE_ACTIVITIES` não definido em produção |
| `deviceName` | NOT IMPLEMENTED | não persistido; é necessário para a atribuição "Garmin [modelo]" (D09) |
| Fuso | PARTIALLY | UTC correto; `startTimeOffsetInSeconds` descartado |
| Atividade como `pending` + confirmação do usuário | COMPLIANT com o fluxo WHOOP existente | |

## Recebimento real (produção, read-only)

- `wearable_webhook_events` provider `garmin`: **0 eventos** desde sempre.
- `wearable_activities` provider `garmin`: **0**.
- Possíveis causas (NOT VERIFIED; depende do portal): endpoints não cadastrados
  ou não "Enabled" no API Configuration Tool; URL sem `?token=` correto (→ 401,
  que **não** gera evento, pois a autenticação é checada antes do insert);
  domínio em security review (24–48 h, D06 §2.4); nenhuma sincronização do
  relógio desde a conexão (~3 h antes da consulta).

## Matriz de capacidade (G3.6)

Colunas: 1 documentado · 2 disponível no Starter · 3 habilitado p/ BLDR ·
4 autorizado pelo usuário · 5 recebido · 6 persistido · 7 normalizado ·
8 consumido · 9 apresentado · 10 homologado.

| Dado | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Atividades (summary) | ✔ | ✔ | ? portal | ✔ ACTIVITY_EXPORT | ✘ | ✘ | código, off | ✘ | ✘ | ✘ |
| Activity details / files / GPS | ✔ | ✔ (files 50/min) | ? | ✔ | ✘ | ✘ | ✘ | ✘ | ✘ | ✘ |
| Dailies (passos, calorias, FC, FC repouso, Body Battery) | ✔ | ✔ | ? | ✔ HEALTH_EXPORT | ✘ | ✘ | ✘ | ✘ | ✘ (card fora da Home) | ✘ |
| Sono / estágios / score | ✔ | ✔ | ? | ✔ | ✘ | ✘ | ✘ | ✘ | ✘ | ✘ |
| Stress, HRV, SpO2, respiração, composição, user metrics, temperatura, pressão, nutrição, hidratação | ✔ | ✔ (conforme dispositivo) | ? | ✔ | ✘ | ✘ | ✘ | ✘ | ✘ | ✘ |
| Histórico / backfill | ✔ | ✘ Enterprise | — | — | — | — | — | — | — | — |
| Treinos (Training API) | ✔ | ✔ | ? | ✔ WORKOUT_IMPORT | n/a | — | — | — | — | — |
| Percursos (Courses) | ✔ | ✔ | ? | ✔ COURSE_IMPORT | n/a | — | — | — | — | — |
| Women's Health | ✔ | ✔ | ✘ | ✘ (MCT_EXPORT ausente) | — | — | — | — | — | — |

"?" = verificar no portal (sem acesso nesta auditoria). Nenhuma métrica está
operacional.

## Deduplicação entre provedores (G4.5)

- Atividades: `findOverlap` (≥ 50 % da menor duração) contra outros
  provedores em `wearable_activities` antes de inserir; atividade nasce
  `pending` e só gera XP após confirmação (fluxo existente). Apple Health não
  grava em `wearable_activities` (leitura sob demanda no app) → sobreposição
  Garmin × Apple Watch **não é detectada** no servidor. Registro manual no
  BLDR também não entra na comparação.
- Métricas diárias (passos, calorias, sono, FC): não há consumo Garmin, logo
  não há soma hoje. A política de precedência não existe — necessária antes de
  consumir dailies (não somar fornecedores).
- D03 §6.1: os dados de bem-estar de uma atividade já estão em Dailies/Epochs
  — não somar atividade + daily.

## Ciclo de sincronização (G4.6)

Conexão ≠ sincronização: o app não "sincroniza Garmin"; os dados só existem
quando a Garmin faz PUSH após o relógio sincronizar com o Garmin Connect.
Primeira conexão sem histórico (Starter) ⇒ estado legítimo "aguardando
primeira sincronização". Não há marcação de último PUSH por usuário (proposta:
`last_push_at` em `garmin_tokens`).

## Training / Courses / Women's Health (G3.3–G3.5)

- Training API V2: envio de treinos estruturados e agendamento (planejamento
  semanal, protocolos, HAVOK). **P3 — futuro**; permissão `WORKOUT_IMPORT` já
  concedida pelo usuário, sem uso.
- Courses API: envio de percursos (corrida/ciclismo/Esportes). **P3**.
- Women's Health: fora do escopo; não habilitar.

## Proposta (não implementada)

1. Responder 200 imediatamente e processar em segundo plano
   (`EdgeRuntime.waitUntil`) ou fila.
2. Guardar o payload bruto de cada entrada (jsonb, com retenção definida) —
   requer migration (coluna em `wearable_webhook_events` ou tabela
   `garmin_raw_summaries`, RLS sem policies).
3. Chave de atualização = `(provider, tipo, userId, summaryId)` com
   **upsert substituindo** (não ignorar); manter dedup só para o mesmo
   conteúdo.
4. Persistir `deviceName` e `startTimeOffsetInSeconds`.
5. Allowlist de IP das faixas documentadas (sem remover o token).
6. Antes de ligar a normalização: validar 1 PUSH real de cada tipo (o guia §7
   continua válido).
