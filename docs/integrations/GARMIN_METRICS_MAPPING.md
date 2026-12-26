# Garmin — Mapeamento de métricas (Rev 2.1, R3)

Fontes: D02 Health API 2.1 e D03 Activity API 2.1. Os documentos oficiais ficam fora do Git e apenas os nomes de campo são citados aqui.

Regras comuns a todas as métricas:

- **Entrega:** PUSH (Starter), recebido pelo `garmin-activities` e gravado em `bldr_club.garmin_push_events`. A migration 046 é uma proposta e ainda não foi aplicada.
- **Tempo:** UTC em segundos, mais `startTimeOffsetInSeconds`, que é o fuso do dispositivo. Os resumos diários também trazem `calendarDate`, o dia como aparece no Garmin Connect.
- **Atualização (D02 §5.1):** mesmo usuário, tipo e início. A versão com duração maior ou igual substitui a anterior (`healthReplaces`). Uma versão mais curta que chegue depois é ignorada.
- **Ausência:** um campo ausente fica ausente. Nunca vira 0, e a UI mostra "--".
- **Permissão:** `HEALTH_EXPORT` para os resumos de saúde e `ACTIVITY_EXPORT` para atividades. Sem a permissão, nada chega.
- **Rev 2.5 (26/12/2026):** normalização ATIVA (`GARMIN_NORMALIZE_*=true`); `dailies` passa a guardar `averageStressLevel`, `maxStressLevel` (−1/−2 → ausente) e `steps`. Consumidores: card da Home, `GarminAnalyticsEngine` (BAE) e o HAVOK só via AI Compliance Gate (`GARMIN_FINAL_RELEASE.md` §5).
- **Consumidores (até a Rev 2.4):** nenhum. A normalização está desligada (`GARMIN_NORMALIZE_HEALTH` e `GARMIN_NORMALIZE_ACTIVITIES` sem valor) e o card da Home também (HOLD R4.5). HAVOK e BAE estão bloqueados até haver contrato (R33).

## Saúde → `public.garmin_health_summaries` (proposta 046), em `metrics` (jsonb)

| Métrica BLDR | Tipo PUSH | Campo oficial | Unidade | Granularidade | Identificador | Disponibilidade | Modelo interno |
|---|---|---|---|---|---|---|---|
| FC de repouso | `dailies` | `restingHeartRateInBeatsPerMinute` | bpm (int) | dia (`calendarDate`) | user + start | maioria dos relógios com FC | `metrics.restingHeartRateInBeatsPerMinute` |
| Sleep score | `sleeps` | `overallSleepScore.value` (`qualifierKey` ignorado) | 0–100 | noite | user + start | relógios com Sleep Score | `metrics.overallSleepScore` |
| Duração do sono | `sleeps` | `durationInSeconds` | s | noite | user + start | com sono detectado | `metrics.sleepDurationInSeconds` |
| Body Battery (nível atual) | `stressDetails` | `timeOffsetBodyBatteryValues` (último offset) | 0–100 | amostras na janela | user + start | só aparelhos com Body Battery | `metrics.bodyBattery {value, atSeconds}` |
| Body Battery (+/−) | `dailies` | `bodyBatteryChargedValue` / `bodyBatteryDrainedValue` | pontos | dia | — | idem | **não guardado** (fora do card) |

As demais métricas (passos, estresse, SpO2, HRV, respiração, composição corporal, pressão arterial, temperatura da pele, epochs) **não são guardadas**. `minimizedPayload` descarta esses campos. Para incluí-las, primeiro é preciso ter um consumidor aprovado.

## Atividade → `public.wearable_activities` (provider `garmin`, status `pending`)

| Coluna | Campo oficial (D03 §6.1) | Observação |
|---|---|---|
| `external_activity_id` | `summaryId` (fallback `activityId`) | chave de idempotência |
| `activity_type` | `activityType` | texto da Garmin |
| `started_at` / `ended_at` / `duration_seconds` | `startTimeInSeconds`, `durationInSeconds` | UTC |
| `start_offset_seconds` (046) | `startTimeOffsetInSeconds` | antes era descartado |
| `average_heart_rate` / `max_heart_rate` | `averageHeartRateInBeatsPerMinute` / `maxHeartRateInBeatsPerMinute` | |
| `calories` | `activeKilocalories` | |
| `distance_km` | `distanceInMeters` ÷ 1000 | |
| `average_speed_mps`, `average_pace_min_per_km`, `elevation_gain_m` (046) | `averageSpeedInMetersPerSecond`, `averagePaceInMinutesPerKilometer`, `totalElevationGainInMeters` | |
| `device_name` (046) | `deviceName` (`unknown` vira null) | atribuição "Garmin [modelo]" (D09) |
| `is_manual` (046) | `manual` | atividade manual |

GPS (`startingLatitude/Longitude`, `activityDetails`) e Activity Files **não** são guardados.

A atividade entra como `pending`. O XP só conta depois que o usuário confirma, pelo fluxo já existente. Uma versão atualizada (`manuallyUpdatedActivities` ou reenvio com conteúdo diferente) substitui a anterior apenas enquanto ela estiver `pending`. Depois de confirmada ou descartada, a atividade não muda mais, então não há XP duplicado.

## Integridade entre provedores (proposta, não implementada)

O mesmo treino pode chegar pelo WHOOP e pela Garmin. Hoje o `findOverlap` descarta a atividade Garmin quando há sobreposição de 50% ou mais com outro provedor. A proposta é manter essa regra até haver uma política aprovada.

Na saúde não existe agregação: cada provedor fica na própria tabela, e nada soma métricas de WHOOP e Garmin. Antes de qualquer consumo combinado, é preciso definir a precedência por métrica (por exemplo, sono do WHOOP primeiro e Body Battery só da Garmin) e a atribuição de marca. Isso depende de decisão de produto e do contrato.
