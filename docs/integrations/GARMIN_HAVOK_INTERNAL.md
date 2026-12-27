# Garmin → BAE → HAVOK — processamento interno (2026-12-26)

Status: **implementado e testado com dados sintéticos; inativo em produção.**
`gerar-resposta-havok` publicada na versão **63** da plataforma (código = `3846a5b`, conferido na produção; sem JWT 401, OPTIONS 200). Inerte: `HAVOK_GARMIN_INTERNAL` ausente → `flag_off`. Falta aplicar a migration 050 e ligar as flags (ver §6). Nenhuma validação com
dados Garmin reais. A conta Garmin conectada hoje não tem atividades nem resumos
reais (ver `GARMIN_REMEDIATION_LOG.md`).

## 1. Arquitetura

```
garmin_health_summaries / wearable_activities (normalização existente)
  → garminReads (readers.ts, RLS + filtro user_id)
  → garminMetrics (BAE; espelho Dart GarminAnalyticsEngine, equivalência
    test/fixtures/analytics_equivalence/garmin.json)
  → composeGarminInsight (analytics/garmin_internal.ts, determinístico)
  → response_data.garminInsight → HavokGarminInsightCard (app)
```

- **Sem IA externa.** As métricas são lidas DEPOIS da chamada à Anthropic e
  não entram no prompt. O modelo recebe só uma nota genérica, sem provedor e
  sem números (`GARMIN_INTERNAL_MODEL_NOTE`).
- `content`, o texto que volta ao modelo como histórico ou resumo, é só o texto do
  modelo. Histórico e resumo leem `role, content`, nunca `response_data`.
  A memória só se forma de trechos da mensagem do usuário.
- Sugestões de mensagem são do modelo, que não viu os dados.
- Os logs registram só `{requestId, reason, attached}`.
- O card mostra "Calculado pelo BLDR Analytics · sem IA externa" e a Garmin Tag
  oficial. Não é apresentado como interpretação do modelo.
- Nenhuma métrica é equiparada à WHOOP (chaves `garmin_*`, provider
  próprio). Duplicidade não se aplica: o card Garmin é um bloco à parte e o
  `HealthProvider` Garmin do BAE continua bloqueado pelo gate de IA externa.
- Correlações: só |r| ≥ 0,5 com ≥ 5 pares, descritivas ("correlação, não
  causa"). Métrica ausente é omitida; zero é exibido como zero.

Comparação com a WHOOP: a WHOOP entra no contexto do modelo (escopo
autorizado). A Garmin usa o mesmo BAE (readers, contratos, `garminMetrics`),
mas a composição é interna e a saída vai direto ao app.

## 2. Gate interno (`garminInternalGate`, fail-closed, nesta ordem)

1. `HAVOK_GARMIN_INTERNAL=true` (kill switch próprio).
2. BAE efetivo para o usuário (`analyticsV3EnabledFor`: OFF, INTERNAL ou GLOBAL).
3. Escopo: `HAVOK_GARMIN_INTERNAL_SCOPE=GLOBAL`, ou o usuário está na
   allowlist do BAE. O padrão é só interno, até o aviso de 30 dias (§6.6).
4. `GARMIN_INTERNAL_POLICY_VERSION` definida.
5. Intent RECOVERY, PROGRESS ou WORKOUT_ANALYSIS.
6. Conexão `connected` com HEALTH_EXPORT ou ACTIVITY_EXPORT.
7. Consentimento `havok_internal_analytics` ativo, não revogado e na versão vigente.

Erro de leitura vira `read_failure`, e nesse caso nada é lido nem exibido. Isso
inclui a migration 050 não aplicada.

## 3. Consentimento

- Linha própria em `wearable_ai_consents` (purpose `havok_internal_analytics`,
  migration 050). **Não autoriza IA externa**, que continua no purpose
  `havok_personalized_inference` com as flags `GARMIN_AI_*` desligadas.
- No app: seção "Análises do HAVOK" na tela universal de wearables. Conceder
  passa por um sheet com dados, finalidade e "sem IA externa". Revogar nunca
  fica bloqueado. A opção de conceder aparece no Debug (Xcode Run), como o card
  da Home.
- Revogação: no turno seguinte o gate retorna `consent_revoked` e nada é lido.
  Desconectar a Garmin dá `connection_not_active`.

## 4. Base contratual (FRM-0952 Rev.H; ver `GARMIN_FINAL_RELEASE.md` §2)

- §4.1(b): formatar, exibir e usar os dados no app, segundo o consentimento.
  Cálculo determinístico já está classificado como permitido.
- §15.10/§15.11: aplicam-se à IA. Aqui não há IA externa nem treino de modelo.
- **Impedimento concreto mantido:** §6.6, aviso de 30 dias antes de uma nova
  exibição de dados Garmin. Por isso o escopo é INTERNAL por padrão e a
  concessão é oferecida só no Debug.
- Pendente, a cargo do BLDR: publicar a Política de Privacidade
  (`GARMIN_LEGAL_UPDATES.md`), que já cita os cálculos do BAE.
- IA externa: segue bloqueada (§4.1 e §15.11, confirmação escrita pendente).

## 5. Testes (sintéticos)

- `analytics/garmin_internal_test.ts` cobre:
  - ordem do gate;
  - interno ≠ externo;
  - composição (zero ≠ ausente, sem chave WHOOP);
  - nota sem provedor nem números;
  - isolamento no código-fonte (dados lidos só depois da chamada ao modelo;
    histórico e resumo sem `response_data`; log sem métricas).
- `test/features/integrations/garmin_test.dart`: consentimento separado e revogação.
- `test/features/club/havok_garmin_insight_card_test.dart`: 320/440 px, 1,3×,
  atribuição, formatação.
- Fluxo legado: hash pós-modelo atualizado de propósito, com comentário.

## 6. Ativação e rollback

1. Aplicar `supabase/migrations/20261226000050_garmin_internal_consent.sql`
   (exige autorização).
2. Secrets: `HAVOK_GARMIN_INTERNAL=true`,
   `GARMIN_INTERNAL_POLICY_VERSION=2026-12-26`. O escopo fica no padrão, interno.
3. No iPhone (build Debug), em Wearables → Garmin → "Permitir análises no
   HAVOK", perguntar "Como está minha recuperação?".

Rollback: `HAVOK_GARMIN_INTERNAL=false` vale no turno seguinte, sem deploy.
`GARMIN_AI_*` continuam desligadas.
