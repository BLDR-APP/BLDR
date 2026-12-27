# Garmin Rev 2.5 — alterações nos documentos legais (texto definitivo)

Site oficial: https://www.bldrapp.com.br/ (repositório
`BLDR-APP/BLDR-NOVOINSTITUCIONAL`). Arquivos:
`src/components/sections/PrivacyDocument.tsx` (Política de Privacidade) e
`src/components/sections/AITransparency.tsx` (AI Transparency Statement).
**Não publicado.** As demais disposições permanecem como estão.

Base: FRM-0952 Rev.H §15.4 (aviso antes da coleta), §15.10 (AI Transparency
Statement com consentimento explícito e revogação fácil), §15.11 (sem
treinamento), LGPD arts. 7º, 8º, 11 (dado de saúde = sensível,
consentimento específico e destacado), 18 e 33.

Publicação: editar os arrays `pt-BR` e `en` (e `it`, tradução livre do pt);
trocar "Última atualização" para a data de publicação; rodar os testes do
repositório institucional; publicar (Vercel). Depois, definir
`GARMIN_AI_POLICY_VERSION` com a mesma data usada em `garminAiPolicyVersion`
(se a data mudar, atualizar a constante no app e gerar novo build).

## 1. Política de Privacidade — substituir as seções 4, 5 e 8

### 4. Integração com Garmin Connect (pt-BR)

Ao conectar sua conta Garmin Connect, você autoriza a Garmin a enviar ao
BLDR, pelas APIs Health e Activity, somente:

- **Atividades:** tipo, início, duração, distância, calorias ativas, FC média
  e máxima, velocidade/ritmo médios, ganho de elevação, modelo do aparelho e
  indicação de atividade manual. **Não coletamos GPS, rotas nem arquivos de
  atividade.**
- **Resumos diários:** FC de repouso, nível de estresse médio e máximo,
  passos.
- **Sono:** Sleep Score e duração.
- **Body Battery:** último valor do período.

Training API, Courses API e Women's Health API **não são utilizadas**.
Finalidades: exibir seus dados no app (Home, Atividades, Esportes),
registrar atividades para sua confirmação (XP) e calcular médias e
tendências no BLDR Analytics Engine. Você pode desconectar a qualquer
momento no app ou no Garmin Connect; a desconexão revoga o acesso do BLDR
e interrompe novos envios. Permissões alteradas no Garmin Connect são
respeitadas automaticamente.

### 5. Compartilhamento de dados Garmin (pt-BR)

Os dados Garmin são armazenados e processados no Supabase (infraestrutura
do BLDR). Nenhum outro fornecedor recebe dados Garmin, exceto, se você
autorizar expressamente, a Anthropic, conforme a AI Transparency Statement.
Não vendemos dados Garmin, não os usamos para publicidade e não os usamos
para treinar, avaliar ou melhorar modelos de IA.

### 8. Retenção e exclusão (acrescentar parágrafo, pt-BR)

Dados Garmin são mantidos enquanto sua conta existir ou até você pedir a
exclusão, o que ocorrer primeiro. Ao desconectar, o BLDR apaga as
credenciais e deixa de receber dados; o histórico já recebido pode ser
excluído a pedido pelo canal de privacidade. Ao excluir a conta, todos os
dados Garmin (brutos, normalizados, derivados e o registro de
consentimento) são apagados e a integração é revogada na Garmin. Registros
técnicos da fila de recepção são removidos em até 30 dias (90 dias para
falhas).

### English (sections 4, 5, 8)

**4. Garmin Connect integration.** When you connect your Garmin Connect
account, you authorize Garmin to send BLDR, through the Health and Activity
APIs, only: activities (type, start, duration, distance, active calories,
average and max HR, average speed/pace, elevation gain, device model, manual
flag — **no GPS, routes or activity files**); daily summaries (resting HR,
average and max stress level, steps); sleep (Sleep Score and duration); and
Body Battery (latest value). Training, Courses and Women's Health APIs are
**not used**. Purposes: showing your data in the app, logging activities for
your confirmation (XP) and computing averages and trends in the BLDR
Analytics Engine. You can disconnect at any time in the app or in Garmin
Connect; disconnecting revokes BLDR's access and stops new deliveries.
Permission changes in Garmin Connect are honored automatically.

**5. Sharing Garmin data.** Garmin data is stored and processed on Supabase
(BLDR's infrastructure). No other provider receives Garmin data, except, if
you expressly allow it, Anthropic, as described in the AI Transparency
Statement. We do not sell Garmin data, use it for advertising, or use it to
train, evaluate or improve AI models.

**8. Retention and deletion (add).** Garmin data is kept while your account
exists or until you request deletion, whichever comes first. Disconnecting
deletes BLDR's credentials and stops deliveries; previously received history
can be deleted on request through the privacy channel. Deleting your account
erases all Garmin data (raw, normalized, derived and the consent record) and
revokes the integration at Garmin. Technical delivery-queue records are
removed within 30 days (90 days for failures).

## 2. AI Transparency Statement — substituir "Consentimento e revogação para dados Garmin"

### pt-BR

**Dados Garmin e o HAVOK.** O HAVOK só usa dados Garmin se você ativar
"Permitir que o HAVOK use dados Garmin" na tela da Garmin em Perfil →
Integrações. Conectar a Garmin não ativa essa opção.

- **Dados:** Sleep Score e duração do sono, Body Battery, nível de estresse,
  FC de repouso, passos e resumos de atividades (sem GPS).
- **Finalidade:** responder às suas perguntas com orientações de treino e
  bem-estar. O HAVOK não faz diagnóstico médico.
- **Como:** o BLDR Analytics Engine calcula médias, tendências e
  correlações e envia ao modelo apenas o resumo necessário para a pergunta.
- **Terceiro:** o modelo é operado pela Anthropic, PBC (EUA), como
  processadora do BLDR, sob termos que proíbem o uso dos dados para
  treinamento. A Anthropic apaga os dados em até 30 dias (até 2 anos se
  seus sistemas de segurança sinalizarem abuso). Há transferência
  internacional (LGPD art. 33).
- **Sem treinamento nem memória:** dados Garmin, e prompts, respostas ou
  resumos derivados deles, nunca são usados para treinar, testar, avaliar ou
  melhorar modelos, e não são gravados na memória de longo prazo do HAVOK.
- **Revogação:** desative a opção a qualquer momento no app. O HAVOK deixa de
  acessar seus dados Garmin na próxima mensagem; a integração Garmin continua
  funcionando. A revogação não afeta o tratamento anterior.
- **Alterações:** mudanças neste texto exigem novo consentimento.

### English

**Garmin data and HAVOK.** HAVOK uses Garmin data only if you turn on
"Allow HAVOK to use Garmin data" on the Garmin screen under Profile →
Integrations. Connecting Garmin does not turn it on. Data: Sleep Score and
duration, Body Battery, stress level, resting HR, steps and activity
summaries (no GPS). Purpose: answering your questions with training and
wellness guidance; HAVOK does not provide medical diagnoses. How: the BLDR
Analytics Engine computes averages, trends and correlations and sends the
model only the summary each question needs. Third party: the model is
operated by Anthropic, PBC (USA), as BLDR's processor, under terms that
prohibit training on the data; this is an international transfer. No
training and no memory: Garmin data, and prompts, responses or summaries
derived from it, are never used to train, test, evaluate or improve models
and are not stored in HAVOK's long-term memory. Withdrawal: turn the option
off at any time in the app; HAVOK stops accessing your Garmin data from the
next message, and the Garmin integration keeps working. Withdrawal does not
affect prior processing. Changes to this text require new consent.

## 3. Termos de Uso

Sem alteração obrigatória. Recomendado acrescentar: "Dados e marcas Garmin
pertencem à Garmin Ltd. e subsidiárias; Garmin Connect™ é marca da Garmin."

## 4. Pontos a confirmar pelo responsável (não presumidos)

- Contrato/DPA com a Anthropic e opção de retenção zero (a frase sobre
  "termos que proíbem treinamento" depende disso).
- Encarregado (DPO) e canal de privacidade citados na seção 10 da política.
