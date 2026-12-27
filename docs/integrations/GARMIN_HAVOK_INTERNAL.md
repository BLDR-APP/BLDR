# Garmin → BAE → HAVOK — processamento interno (2026-12-26)

Status (2026-12-26): **ATIVO em modo INTERNAL** (só contas da allowlist do
BAE, hoje 1 conta interna, conferida por digest). Migration 050 aplicada;
`gerar-resposta-havok` v65 (código = commit `2c17cac`, conferido na produção).
Validação **só com dados sintéticos**: a conta Garmin real conectada não tem
resumos nem atividades sincronizados. Homologação com dados reais pendente. `GARMIN_SIMULATION_MODE` já está `false` (verificado em 27/12). Faltam dados novos: o Starter não tem backfill, então só chega o que o relógio sincronizar depois da conexão.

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

1. Migration 050 **aplicada** em 2026-12-26 (check com os 2 purposes; RLS
   ativa/forçada; 3 policies; 0 consentimentos afetados).
2. Secrets **configurados**: `HAVOK_GARMIN_INTERNAL=true`,
   `GARMIN_INTERNAL_POLICY_VERSION=2026-12-26`,
   `HAVOK_GARMIN_INTERNAL_SCOPE=INTERNAL`.
3. No iPhone (build Debug), em Wearables → Garmin → "Permitir análises no
   HAVOK", perguntar "Como está minha recuperação?".

Rollback: `HAVOK_GARMIN_INTERNAL=false` vale no turno seguinte, sem deploy.
`GARMIN_AI_*` continuam desligadas.

## 7. Respostas contextuais (paridade com a WHOOP)

`analytics/garmin_answer.ts`. Pergunta sobre dados de wearable + gate
liberado → o HAVOK responde **sem chamar o modelo**: o BAE lê o período
pedido e o texto é composto por regras fixas. Gravada `garmin_derived = true`
(fora do histórico e do resumo enviados ao modelo; sem memória).

- Quando: cita "Garmin"/"Body Battery", ou é pergunta de saúde (sono,
  estresse, FC, passos, atividades, recuperação) e a WHOOP não está
  conectada. Com WHOOP conectada e sem citar Garmin, segue o fluxo WHOOP
  (+ card Garmin nos intents de análise).
- Período: "N dias" (1–180), semana 7, mês 30, 3 meses 90; padrão 30
  (recuperação/treino de hoje: 7).
- Tópicos: recuperação, sono, Body Battery, estresse, estresse × treino
  (dias com e sem treino concluído no BLDR, FREE + Club, via
  `workoutPageReader`), FC de repouso e FC em atividades, passos,
  atividades, treino de hoje.
- Regra de prontidão (treino de hoje), último dia disponível:
  Body Battery < 40 ou Sleep Score < 50 → leve/descanso; < 70 em qualquer
  um → manter o treino e reduzir intensidade; senão intensidade normal.
  Regra interna do BLDR, não diagnóstico, não equivale ao Recovery WHOOP.
- Limites reais: **HRV** não é recebida da Garmin (dito na resposta);
  **nutrição** não tem histórico diário no servidor (client_reported), então
  não há correlação; textos em pt-BR.
- Sem dados no período: a resposta diz isso, sem números.
- IA externa: caminho equivalente ao WHOOP já existe (`garminProvider` +
  `garminAiGate`, flags `GARMIN_AI_*`), desligado.

| Capacidade | WHOOP | Garmin |
|---|---|---|
| Histórico por período | modelo + BAE | BAE, resposta interna |
| Sono / recuperação | Recovery, Sleep (WHOOP) | Sleep Score, Body Battery, FC repouso (sem equivalência) |
| HRV | sim | não recebida |
| Estresse | não | sim |
| Atividades / passos | strain | atividades, passos |
| Correlação com treino | modelo | estresse × dias de treino (descritiva) |
| Correlação com nutrição | modelo (client_reported) | indisponível |
| Recomendações | modelo | regra interna de prontidão |
| Perguntas livres | modelo | tópicos acima; fora deles, fluxo normal sem Garmin |

## 8. Pendências contratuais e documentais (FRM-0952 Rev.H)

Nenhuma conformidade declarada sem evidência. Responsável: BLDR.

1. **Confirmar no portal** que Rev.H é a versão aceita (sem instrumento
   assinado no repositório).
2. **Comunicação prévia + 30 dias (§6.6):** enviar o e-mail A de
   `GARMIN_PARTNER_COMMUNICATIONS.md` (card da Home, tela de consentimento,
   respostas/card Garmin no HAVOK). Só 30 dias depois, ou com resposta da
   Garmin, liberar: `HAVOK_GARMIN_INTERNAL_SCOPE=GLOBAL`, card público
   (`GARMIN_HOME_CARD`) e a concessão fora do Debug
   (`GARMIN_INTERNAL_CONSENT`).
3. **Política de Privacidade (§15.4)**: publicar o texto de
   `GARMIN_LEGAL_UPDATES.md` antes da liberação pública.
4. **IA externa (§4.1, §15.10, §15.11):** confirmação escrita da Garmin
   (e-mail B), AI Transparency Statement publicado e ZDR recomendado com a
   Anthropic. Só então `HAVOK_GARMIN_AI`, `GARMIN_AI_CONTRACT_AUTHORIZED`,
   `GARMIN_AI_ALLOWED_PROVIDERS`, `GARMIN_AI_POLICY_VERSION`.
5. **Partner Verification:** só no onboarding Enterprise.
6. **Testes internos (condição adotada):** só contas da allowlist do BAE,
   conta Garmin própria do BLDR, consentimento interno concedido no app; sem
   exibição a terceiros. É uma interpretação do BLDR, não uma autorização
   da Garmin.

## 9. Correção QA v66 (2026-12-27)

A conexão era lida com o cliente do usuário, mas `garmin_tokens` não é
legível por `authenticated` → o gate negava sempre (`read_failure`). Agora o
status e as permissões são lidos pelo cliente de serviço, filtrados pelo
usuário autenticado (nunca os tokens). Perguntas que citam a Garmin com o
gate negado recebem a explicação do estado (`composeGarminStatus`), sem
chamar o modelo. Ver `docs/redesign/HAVOK_MEMORY.md` §10.
