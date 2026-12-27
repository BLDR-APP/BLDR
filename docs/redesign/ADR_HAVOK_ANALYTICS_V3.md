# ADR — HAVOK Analytics V3 (Fase 12, Opção C)
> Rollout (2026-12-26): `HAVOK_ANALYTICS_V3` = kill switch; modo
> `HAVOK_ANALYTICS_V3_ROLLOUT_MODE` OFF / INTERNAL (padrão, allowlist) /
> GLOBAL (valor exato). Ver `HAVOK_MEMORY.md` §4 e §7.
> Estado (2026-12-26, v61): INTERNAL ativo para 1 conta interna; GLOBAL não ativado.
> Smoke test v61 reprovado (1/9): período fixo, amostra legada só FREE e
> WHOOP sem datas. Corrigido com `requestedDays`, `history` por ferramenta
> (fora de `metrics`, que segue equivalente ao Dart) e regras de
> precedência. Ver `HAVOK_MEMORY.md` §9. GLOBAL: NO-GO até novo smoke test.
> Garmin interno respeita o modo efetivo do BAE (`bae_off` bloqueia) e tem
> kill switch e escopo próprios (`GARMIN_HAVOK_INTERNAL.md`). Ativo em
> INTERNAL desde a v65; responde perguntas Garmin pelo BAE, sem o modelo.
>
> QA 01 (2026-12-26): `context_policy.ts` roda ANTES de `prepareHavokContext`
> e vale para o legado e a V3 (política anexada a `extraSystem`). Não é um
> terceiro motor: só rotula fatos já lidos. Ver `HAVOK_QA01.md`.

Status: **implementado atrás de flag + allowlist, desligado** (2026-12-26).
Etapas 12.1–12.6 e hardening 12.6.1. Deploy e ativação (12.7) dependem de autorização separada.

## Contexto

O BAE (Bldr Analytics Engine, `lib/features/analytics/domain`) é o motor
analítico de referência em Dart, mas o HAVOK roda numa Edge Function (Deno),
que não executa Dart. Antes desta fase o HAVOK tinha uma análise TS própria
(`workoutAnalytics()` em `index.ts`): só FREE, 28 dias, sem status, erros
viravam "vazio" e medições truncadas pareciam histórico completo (G1–G9 do
diagnóstico).

## Decisão

1. **BAE em Dart continua sendo a referência.** O espelho TS fica em
   `supabase/functions/gerar-resposta-havok/analytics/` e replica regras,
   limites, status e mensagens do BAE.
2. **A equivalência é verificável.** As fixtures em
   `test/fixtures/analytics_equivalence/*.json` têm entradas cruas e
   resultados esperados comuns. Os dois lados as executam:
   - Dart: `test/features/analytics/analytics_equivalence_test.dart`
   - TS: `gerar-resposta-havok/analytics/equivalence_test.ts`
3. **Flag `HAVOK_ANALYTICS_V3`** (env, só `"true"` liga; padrão OFF). Com a
   flag desligada, o código novo não roda e prompt/contexto/system ficam
   byte a byte iguais aos de antes.
4. **Provedores de saúde extensíveis** (`HealthProvider`): WHOOP ativo;
   Apple Health e Garmin ficam `unavailable` por política (nem são
   consultados). Para ativar o Garmin basta registrar um provider em
   `readers.ts#healthProviders`, depois do contrato aprovado.
5. **Nutrição:** o histórico continua `unavailable`. O resumo diário do
   aparelho segue validado por `validateNutritionSnapshot` e, na V3, chega ao
   prompt como `{verification: "client_reported", verified: false, data}`.

## Módulos

| Arquivo | Espelha |
|---|---|
| `contracts.ts` | `ai_tool_contracts.dart`, limites do router e da policy |
| `workout.ts` | `CanonicalWorkoutMapper`, `_ValidatingWorkoutReader`, `WorkoutAnalyticsEngine` |
| `progress.ts` | `ProgressAnalyticsEngine` + mapeamento de `user_measurements` |
| `health.ts` | `HealthRecoveryAnalyticsQuery/Engine` (WHOOP) + registro de provedores |
| `tools.ts` | `AiToolRouter` + ferramentas |
| `context.ts` | `HavokContextPlanner/Policies/Builder` + saneamento de texto |
| `capabilities.ts` | seleção de capacidades (nova, determinística, ≤ 4) |
| `readers.ts` | leituras Supabase (FREE + CLUB, WHOOP, medições) |
| `havok_v3.ts` | integração com `index.ts`, gate de rollout, prompt de estados e lacunas |
| `../system_prompt.ts` | system prompt e prompt do usuário (extraídos sem mudança de texto) |

## Divergências Dart ↔ TS (12.6.1)

- **Completude de Progress: resolvida.** Os dois lados pedem `limit` linhas.
  Se vierem `limit` ou mais, o resultado é `completeness: "possibly_truncated"`
  com a limitação `progressPossiblyTruncatedLimitation`. Abaixo disso, é
  `complete`. Atingir o limite nunca é tratado como prova de truncamento.
  Coberto pela fixture `limit_reached_possibly_truncated`.
- **Valor nulo em medição: resolvido (aprovado em 2026-12-26).** Agora
  `ProgressRepositoryImpl.measurements()` descarta linhas com `value` não
  numérico, em vez de convertê-las em 0. A entidade e os demais métodos
  (`recordMeasurement`, telas) ficaram iguais, e um 0 real continua
  preservado. Teste: `test/features/progress/progress_measurements_null_value_test.dart`.
  O teste de equivalência Dart agora passa as linhas cruas pelo repositório
  real, e a fixture `null_value_is_not_zero` dá o mesmo resultado nos dois
  lados. Caso residual nos dois lados: se o limite for atingido e houver
  linhas nulas descartadas, a contagem fica abaixo do limite e o resultado
  diz `complete`. Na produção isso não acontece, porque a coluna é `NOT NULL`.
- **Health:** o TS agrega o status entre os provedores ativos e ignora os
  `unavailable` por política. Com Apple `[]`, o resultado é igual ao do BAE.
- **Paginação de treinos no servidor:** keyset exato
  `(completed_at desc em µs, source, id)`, com o filtro `or` por tabela. Isso
  garante `hasMore` correto mesmo com timestamps empatados. As séries são
  lidas em blocos de 100 sessões, paginadas de 1.000 em 1.000 linhas, por
  causa do teto do PostgREST. Ver `analytics/readers_test.ts`.

## Rollout restrito

A ativação exige as duas condições:
1. `HAVOK_ANALYTICS_V3=true`;
2. o `user.id` do `auth.getUser` estar em `HAVOK_ANALYTICS_V3_ALLOWLIST`
   (UUIDs separados por vírgula; entradas inválidas e `*` são ignoradas).

As duas variáveis são lidas só no servidor e nada do payload participa da
decisão. A lista vazia ou ausente não ativa ninguém. Usuários fora da lista
seguem o fluxo legado. Paywall e permissões comerciais não foram alterados.
Cobertura: `legacy_regression_test.ts`.

## Segurança

- A identidade vem só de `auth.getUser` (JWT). As leituras usam o cliente do
  usuário (RLS) **e** `.eq("user_id", user.id)`, e o leitor descarta linhas
  de outro `user_id`. O argumento `userId` é rejeitado pelo router.
- Texto do banco é tratado como dado não confiável. Ele passa por NFKC,
  remoção de controles e caracteres bidi/zero-width, remoção de `<>{}` e
  crase, e corte em 80 caracteres. As chaves sensíveis
  (`token`, `user_id`, …) são removidas.
- O contexto analítico tem limite de 24 KB, e o payload do aparelho na V3
  tem limite de 4 KB.
- O system prompt declara que valores do contexto são dados, não instruções.
  A delimitação JSON não é a única defesa.
- A telemetria registra só contagens e tempos.

## Sincronização Dart ↔ TS (procedimento obrigatório)

Toda mudança de regra analítica (fórmula, filtro, limite, status, mensagem,
unidade) deve seguir estes passos:

1. Alterar o BAE (referência) e os testes Dart da regra.
2. Alterar o módulo TS correspondente (tabela acima).
3. Atualizar ou criar o caso em `test/fixtures/analytics_equivalence/` com o
   `expected` novo.
4. Rodar `flutter test test/features/analytics` **e**
   `deno test --allow-read supabase/functions/gerar-resposta-havok/analytics/`.
   Os dois precisam passar.
5. Fazer tudo num commit só. Divergência intencional entra na seção acima
   deste ADR.

PR que muda uma regra num lado só não é aceito.

## Rollback

- Imediato: `HAVOK_ANALYTICS_V3` diferente de `"true"` (ou removida). A
  flag vence a allowlist e o fluxo antigo volta sem deploy. Para tirar um
  usuário específico, basta removê-lo da allowlist.
- Código: reverter o commit da Fase 12. A pasta `analytics/` é isolada, e
  `index.ts` só ganha o bloco `if (v3)` e o parâmetro `extraSystem`.
