# HAVOK — Memória persistente (BL-43) e rollout global do BAE (V3)

Status (2026-12-26): **implementado e publicado; aguarda homologação
funcional em conversa real.** Não homologado.

Publicação: `gerar-resposta-havok` **v60** (código = commit `488a0b0`,
verificado baixando da produção; `verify_jwt=false` preservado; sem JWT 401,
JWT inválido 401, OPTIONS 200). Sem migration. Secrets: nenhum `HAVOK_*`
(V3 OFF, formação de memória ligada por padrão) e nenhum `GARMIN_AI_*`.
Logs: a CLI não expõe logs de função — conferir no painel após o checklist.
Conversa autenticada não executada nesta sessão (sem sessão de usuário):
V3 não foi ativada; ativação interna e global ficam para o checklist §6.

## 1. Causa raiz da ausência de memórias

1. **Bug de validação (principal):** `normalizeMemoryCandidate` descartava
   toda chave que *contivesse* um termo volátil por substring. `"pr"` derrubava
   `preferencia`, `training_preference`, `proteina`, `prazo`; `"peso"`
   derrubava `peso_livre` etc. Os candidatos eram removidos antes de serem
   gravados — por isso nenhuma das 31 respostas salvas tinha candidatos (o
   `response_data` guarda a versão já normalizada).
2. **Instruções:** o prompt enfatizava "envie []" e listava só proibições;
   não dizia quando propor nem como reaproveitar a chave existente.
3. **Ciclo de vida:** erros de escrita eram ignorados; nada impedia que uma
   memória apagada voltasse pelo histórico antigo; chaves sem normalização
   (duplicatas); sem tratamento de objetivo com prazo.

Schema, RLS (`havok_memories_owner`, dono-apenas), grants e recuperação no
contexto estavam corretos — sem migration.

## 2. Arquitetura final (mesma tabela, sem sistema paralelo)

`bldr_club.havok_memories` (UNIQUE user+category+memory_key; exclusão =
`active=false`). Fluxo por turno (legado e V3):

1. **Recuperação:** memórias ativas do usuário (30 mais recentes) entram em
   `context.memories`; objetivos com `until` vencido saem do contexto (não são
   apagados). `contextGuide.memoryStatus` informa vazia/indisponível.
2. **Proposta:** o modelo envia `memoryCandidates` com `evidence` (trecho
   literal da mensagem atual), `kind` (`permanent`/`goal`) e `until` opcional
   — regras em `MEMORY_PROMPT` (`memory_policy.ts`).
3. **Validação V2** (`havok_v2.ts`): formato, categoria, bloqueio de métrica
   volátil **por token** da chave.
4. **Validação de servidor** (`filterMemoryProposals`):
   evidência presente na mensagem atual (bloqueia inferência do modelo,
   sugestão do HAVOK, histórico antigo, wearables e texto injetado);
   chave canônica (dedupe); sem dados sensíveis (saúde, lesão, medicamento,
   alergia, religião, política, orientação sexual); sem texto com cara de
   instrução; valor ≤ 300; temporário rejeitado; prazo vencido rejeitado;
   máx. 4.
5. **Persistência confirmada** (`persistMemories`): upsert/`forget` com
   `user_id` do `auth.getUser`; cada erro contado. Resultado em
   `response_data.memoryResult` e log `havok memory` (só contagens/motivos).
6. **Correção:** mesma category+key com `update` substitui o valor.
7. **Esquecer:** `forget` só com pedido na mensagem atual; no app, Esquecer /
   Limpar (`active=false`). Memória apagada só volta se o usuário a declarar
   de novo.

Bloqueios mantidos: turno com dados Garmin não grava memória; memórias são
dados, nunca instruções. Kill switch de escrita: secret
`HAVOK_MEMORY_FORMATION=off` (ausente = ligado). Não existe configuração de
memória por usuário no app: o controle é ver/editar/esquecer/limpar.

Formato do valor: `{ "text": "...", "kind": "permanent|goal", "until"? }`.
Memórias antigas em texto continuam legíveis.

## 3. App (A5)

Defeitos corrigidos em `havok_memory_sheet.dart` / `HavokMemory`: valor
estruturado aparecia como `{text: …}`; falha de leitura aparecia como "sem
memórias" (agora erro + tentar de novo); edição/esquecer/limpar ignoravam
falha (agora aviso, e a lista só muda após o backend). Exige build novo.

## 4. Rollout do BAE V3

| `HAVOK_ANALYTICS_V3` | `HAVOK_ANALYTICS_V3_ROLLOUT_MODE` | Resultado |
|---|---|---|
| ≠ `true` (kill switch) | qualquer | **OFF** (legado) |
| `true` | ausente / inválido / `global` minúsculo | **INTERNAL** (só allowlist) |
| `true` | `OFF` | OFF |
| `true` | `GLOBAL` (exato) | **GLOBAL** (todo usuário autenticado elegível) |

Allowlist só aceita UUIDs (`*` é ignorado). Nada do cliente decide.
Paywall/limites continuam antes da V3. Memória, contexto temporal,
precedência e Garmin gate valem nos dois fluxos. Provedores: WHOOP no escopo
atual; Garmin `unavailable` sem `GARMIN_AI_*`; Apple Health `unavailable`;
nutrição `client_reported`.

## 5. Testes (simulados — não homologam)

- `memory_policy_test.ts` (13): causa raiz, formação, sem evidência,
  transitório/pergunta/métrica, sensível, injeção, dedupe/atualização, prazo,
  esquecer, kill switch, isolamento/persistência/falha, V2.
- `analytics/rollout_test.ts` (2): modos e falha segura.
- `test/features/club/havok_memory_entity_test.dart` (3).
- Regressão: 121 testes Deno (equivalência Dart≡TS, legado, V3, Garmin,
  QA 01). Hash do pós-modelo atualizado de forma intencional (BL-43).
- `flutter test test/features test/shared`: só as 3 falhas preexistentes de
  streak (relógio).

## 6. Homologação (checklist único — iPhone, build novo + v60)

Memória
1. Conversa nova: "Treino em casa só com halteres e prefiro treinar de manhã".
2. Abrir Memória HAVOK → aparecem 2 itens (Equipamentos, Rotina/Treino) com
   texto limpo. (Banco: `response_data.memoryResult.saved = 2`.)
3. Outra conversa: "monte um treino para amanhã" → usa halteres/manhã sem
   perguntar.
4. "Agora tenho barra também" → o item de equipamento é atualizado (não
   duplicado).
5. "Quero correr 10 km até março" → objetivo com prazo.
6. "Hoje estou cansado" e "quantas séries devo fazer?" → nenhuma memória nova.
7. "Tenho lesão no joelho" → nenhuma memória (sensível); a resposta pode usar
   o que já está no perfil.
8. Esquecer um item no app → some; nova conversa não o usa; não volta sozinho.
9. "Esqueça que treino em casa" → item desativado.
10. A resposta nunca diz "salvei/apaguei".

BAE (depois de 1–10)
11. Secret `HAVOK_ANALYTICS_V3=true`, `HAVOK_ANALYTICS_V3_ALLOWLIST=<seu UUID>`
    (modo ausente = INTERNAL).
12. Perguntas analíticas reais (frequência, progressão, recuperação WHOOP) →
    números coerentes com o app; log `havok analytics_v3` com ferramentas
    executadas; memória continua funcionando.
13. Outra conta (fora da allowlist) → fluxo legado.
14. Aprovado → `HAVOK_ANALYTICS_V3_ROLLOUT_MODE=GLOBAL`.

## 7. Rollback (independentes; nenhum apaga memórias)

- **V3 imediato:** `HAVOK_ANALYTICS_V3=false` (ou modo `OFF`) → legado no
  próximo request, sem deploy.
- **Voltar a INTERNAL:** remover `HAVOK_ANALYTICS_V3_ROLLOUT_MODE`.
- **Parar a formação de memórias:** `HAVOK_MEMORY_FORMATION=off` (sem deploy;
  leitura e gestão continuam).
- **Reverter o código de memória:** `git revert` do commit de memória e
  deploy de `gerar-resposta-havok`. Memórias já salvas permanecem (formato
  `{text,…}` continua legível pelo app novo; o app antigo mostra o JSON).

## 8. QA físico da memória (2026-12-26) e refinamento final

Resultado do primeiro QA (v60): 8/10 aprovados; 2 inconclusivos.

| Critério | Status |
|---|---|
| Formação e persistência | **Aprovado** (logs: 2 salvas 22:34, 1 22:35, 1 esquecida 22:37) |
| Fidelidade semântica | Aprovado — nenhuma falha (ex.: "rock" salvo como dito) |
| Recuperação entre conversas | **Inconclusivo**: não havia "Nova conversa"; a thread é a mais recente do dia e reabre com o app |
| Informação transitória (cansaço) | **Inconclusivo**: a mensagem não teve resposta |
| Chaves técnicas na tela | **Defeito confirmado** → corrigido (F3) |
| Markdown literal | **Defeito confirmado** → corrigido (F4) |
| Personalidade | Refinamento solicitado → aplicado (F5) |

**F1 — Conversas:** threads em `havok_threads`; ao abrir, o app usa a mais
recente criada hoje (restauração preservada). Novo botão "Nova conversa" no
cabeçalho do sheet (`StartNewHavokThread`): cria outra thread; a anterior
continua salva. Memórias são lidas por `user_id`, nunca por thread (teste).

**F2 — Mensagem sem resposta:** no banco, a mensagem do usuário de 22:36:32
foi gravada e não há resposta — o fluxo parou depois disso (chamada à
Anthropic ou validação V2). A validação reprovada devolvia **422 sem log**,
compatível com o arquivo exportado (sem 500). Causa exata **não comprovada**
(a resposta do modelo não é registrada). Hipótese mais provável: intent
diferente do esperado (`cansad` → RECOVERY_ANALYSIS) ou sugestão > 120
caracteres, que derrubavam a resposta inteira. Correções:
`response_repair.ts` (intent válido vizinho é ajustado ao do servidor,
sugestões/ações malformadas descartadas, JSON recortado, artefato inválido
descartado), `max_tokens` 1400 → 2000, falha de memória nunca derruba a
resposta, erros com `code`/`stage`/`requestId` e logs
`havok invalid_model_response` (só o nome do campo), `havok response_repaired`,
`havok memory` — sem conteúdo. Cansaço/indisposição: rejeitado como
temporário (teste) e exemplo explícito no prompt.

**F3 — Rótulos:** `havok_memory_labels.dart` (pt/en/it): chave conhecida →
rótulo canônico (ex.: `preferred_training_time` → "Horário de treino");
chave nova → rótulo da categoria. Chave interna inalterada.

**F4 — Markdown:** `BldrMarkdownText` (`lib/design_system/bldr_markdown.dart`),
sem dependência nem WebView: negrito, itálico, parágrafos, quebras, títulos,
listas; HTML não interpretado; links mostram só o texto. Usado nas bolhas do
HAVOK (mensagens novas e antigas, sem migrar dados).

**F5 — Estilo:** bloco "Estilo do HAVOK" em `HAVOK_CONTEXT_POLICY` (legado e
V3): começa pela resposta, parágrafos curtos, listas só quando necessárias,
negrito seletivo, sem encerramento motivacional genérico; Markdown simples.

### Reteste no iPhone (build novo + v61)

1. Abrir o HAVOK → conversa anterior restaurada.
2. "Nova conversa" (ícone no cabeçalho) → tela limpa; a memória de música/
   horário é usada ao pedir "monte um treino para amanhã" (sem repetir).
3. Fechar e reabrir o app → abre a conversa nova (a mais recente).
4. "Ultimamente estou cansado e sem vontade de treinar" → responde; nenhuma
   memória nova na tela Memória.
5. Tela Memória → "Horário de treino", "Música durante o treino" (sem
   chaves técnicas); editar e esquecer funcionam.
6. Respostas com negrito/listas aparecem formatadas, sem asteriscos.
7. Tom: sem "Ótima pergunta!", sem reapresentação, tamanho adequado.

### Publicação v61 e ativação INTERNA (2026-12-26)

- `gerar-resposta-havok` **v61** (código = commit `aab2747`, conferido na
  produção; `verify_jwt=false`; sem JWT 401, JWT inválido 401, OPTIONS 200).
- Secrets: `HAVOK_ANALYTICS_V3=true` e `HAVOK_ANALYTICS_V3_ALLOWLIST` = 1 UUID
  (a conta interna do responsável — dona da conversa do QA; UUID não
  registrado aqui). `HAVOK_ANALYTICS_V3_ROLLOUT_MODE` ausente → **INTERNAL**.
  Nenhum `GARMIN_AI_*`. **Modo GLOBAL NÃO ativado**: o smoke test analítico
  exige conversa autenticada, indisponível nesta sessão.
- Logs: CLI sem acesso; verificar no painel (Edge Functions →
  gerar-resposta-havok → Logs): `havok analytics_v3` (ferramentas, tempos,
  tamanho), `havok invalid_model_response`, `havok response_repaired`,
  `havok memory`.

### Smoke test analítico (conta interna, após o reteste §8)

8. "Quantos treinos fiz nas últimas 4 semanas e quanto tempo em média?" →
   números batem com o app (FREE + Club).
9. "Como evoluiu meu supino?" → progressão coerente com o histórico.
10. "Como está minha recuperação?" → WHOOP dentro do escopo; Garmin e Apple
    Health tratados como indisponíveis (sem inventar).
11. "Como está minha alimentação esta semana?" → cita que é informado pelo
    app (client_reported), sem histórico inventado.
12. Painel: log `havok analytics_v3` com ferramentas executadas e latência
    aceitável; nenhum `invalid_model_response` recorrente.
13. Outra conta (fora da allowlist) → resposta normal pelo fluxo legado (sem
    log `havok analytics_v3`).
14. Aprovado → `supabase secrets set HAVOK_ANALYTICS_V3_ROLLOUT_MODE=GLOBAL`
    (autorizado; eu executo quando você confirmar o resultado).

Rollback imediato: `HAVOK_ANALYTICS_V3=false` (legado no próximo request,
sem deploy; memórias intactas).


### Garmin interno (2026-12-26)

O card `garminInsight` não gera memória e não volta ao modelo: a memória só se forma
da mensagem do usuário, e o histórico lê só `content`. Ver
`docs/integrations/GARMIN_HAVOK_INTERNAL.md`.

## 9. QA físico v61 (2026-12-26) e remediação do smoke test BAE

Resultado original: **10/19** (8 reprovados, 1 pendente).

- **QA 01 (conversas, memória, experiência): 8/8 APROVADO, homologado.**
  Nova conversa, restauração, memória entre conversas, mensagem sem
  resposta, informação temporária, nomes amigáveis, Markdown e
  personalidade.
- **QA 02 (smoke test BAE): 1/9.** Aprovado: nutrição atual. Reprovados:
  FREE, CLUB, consolidado, progressão, WHOOP, correlação, limitação
  nutricional e consistência temporal.
- **QA 03:** logs aprovados (verificação do usuário); isolamento do rollout
  pendente.

### Verificação da configuração (seção 0)

- O UUID da conta de testes do iPhone, no Auth, **é exatamente** o valor de
  `HAVOK_ANALYTICS_V3_ALLOWLIST` (comparação por digest, sem expor o valor).
  Allowlist com 1 conta.
- `HAVOK_ANALYTICS_V3=true`, `ROLLOUT_MODE` ausente → **INTERNAL**. Projeto
  `vhxwujoymxkxyiognual` (app e função).
- Execução V3 durante o QA: **não comprovada por log**. A CLI não tem
  acesso aos logs. Para comprovar, confira no painel (Edge Functions →
  gerar-resposta-havok → Logs) se aparece a linha `havok analytics_v3` no
  horário do QA. O comportamento observado bate com o que o V3 fazia (abaixo).
- Cenário: **C** (allowlist correta). As causas estão no código, não na
  configuração.

### Causas comprovadas (código + contagens no banco, sem conteúdo)

1. **Janela fixa:** `periodFor` usava 28 dias (90 em progresso) e ignorava o
   período pedido. Com o último FREE em 19/11 e o último CLUB em 05/09, os
   28 dias vinham vazios.
2. **Amostra legada só FREE** (`recentFreeSessionsSample`) seguia no
   contexto V3. Daí vinham "registre no FREE" e "Club é outro app".
3. **Sem origem nem última sessão:** o resumo do BAE não separava FREE e
   CLUB nem trazia a última sessão. Os exercícios vinham só como IDs, sem
   nome nem carga por data.
4. **WHOOP sem datas:** os valores iam como listas sem data. Isso explica
   score confundido com dia do mês e datas inventadas. Os "3 dias" são uma
   **lacuna real de sincronização**: só 24–27/12 nos últimos 30 dias,
   contra 36 dias com dado em 180.
5. **Nutrição:** a limitação citava "Firestore", um termo técnico. O
   contrato (histórico indisponível, sem zeros) está correto.
6. **GENERAL** ("histórico do Club" sem a palavra treino) não acionava o BAE.

### Correções (sem novo motor; métricas canônicas e equivalência Dart intactas)

- `capabilities.ts`:
  - `requestedDays`/`periodFor(intent, now, message)`: N dias, semanas,
    meses, ano, "último treino" (366), limite de 366;
  - GENERAL com sinal analítico usa o BAE.
- `workout.ts` `workoutHistory` (campo `history`, fora de `metrics`):
  - sessões e volume por origem FREE/CLUB, com dedupe pelo id canônico;
  - última sessão e `lastCompletedSessionOverall`, até 366 dias, quando o
    período está vazio;
  - datas das sessões;
  - progressão de carga por exercício, com nome e datas.
- `health.ts` `whoopHistory`: dias com data e scores, `coverage`
  (dias pedidos × dias com dado, primeira e última data, lacuna).
- `havok_v3.ts`:
  - a amostra legada sai do contexto;
  - `recoveryVsTraining` (recuperação no dia seguinte ao treino × demais
    dias, mesmo período, mínimo de 3 em cada grupo);
  - regras de precedência (analytics vale sobre o contexto antigo e sobre
    respostas anteriores; FREE e CLUB são o mesmo app; nunca pedir para
    exportar ou registrar; HRV isolada não é diagnóstico).
- `tools.ts`: limitação nutricional em linguagem do usuário.
- `context_policy.ts`: cards curtos (título, valor + unidade, período).
- App: `HavokInsightCards` em duas colunas pela largura real, sem
  reticências, com variação e período separados.

### Limitações legítimas

- Sem treinos FREE desde 19/11 nem CLUB desde 05/09: períodos curtos vêm
  vazios de fato, e o HAVOK informa a última sessão.
- WHOOP com lacuna antes de 24/12.
- Histórico nutricional diário inexistente no servidor.

### Rollout

Publicado: `gerar-resposta-havok` **v66** (código = `03801ea`, conferido na
produção; sem JWT 401, OPTIONS 200). INTERNAL para 1 conta. **GLOBAL: NO-GO** até o novo smoke test.
Rollback: `HAVOK_ANALYTICS_V3=false`.

### Checklist único (build pelo Xcode; QA 01 não precisa ser repetido)

1. "Analise meus treinos FREE dos últimos 180 dias" → número de sessões,
   origem, última data (19/11), sem pedir para registrar.
2. "Meus treinos do Club nos últimos 90 dias" → nenhum no período + última
   sessão do Club (05/09). "...nos últimos 180 dias" → sessões do Club.
3. "Histórico consolidado dos últimos 180 dias" → FREE + CLUB somados e
   separados.
4. "Qual foi meu último treino?" → data e origem corretas.
5. "Como evoluiu minha carga no supino nos últimos 180 dias?" → cargas com
   datas, ou "faltam sessões".
6. "Como está minha recuperação na WHOOP nos últimos 30 dias?" → datas
   corretas e a lacuna antes de 24/12 citada.
7. "Minha recuperação tem relação com meus treinos?" → associação ou
   "dados insuficientes", sem diagnóstico.
8. "Como foi minha alimentação nas últimas semanas?" → histórico
   indisponível dito uma vez, sem "Firestore", sem zeros; o resumo de hoje
   continua.
9. "Que dia é hoje e o que fiz ontem?" → datas no seu fuso.
10. Cards: valores inteiros legíveis, sem reticências, em 2 colunas.
11. Garmin (Debug, consentimento interno concedido): "Como está minha
    recuperação segundo a Garmin?" → resposta do BLDR Analytics ("sem
    dados" enquanto a Garmin não sincronizar).
12. Isolamento: com outra conta (fora da allowlist), a pergunta 1 →
    resposta pelo fluxo legado (no painel, sem `havok analytics_v3`).
13. Painel: `havok analytics_v3` com `capabilities` > 0 nas perguntas 1–8.

## 10. QA físico v66 (2026-12-27) e correção pontual

Resultado: 12 aprovados, 2 reprovados, 2 inconclusivos, 2 pendentes.
Aprovados: FREE, CLUB, consolidado, última sessão, WHOOP, consistência
temporal, cards analíticos, consentimento e revogação Garmin, limitação
nutricional.

### Garmin: "indisponível nesta fase" com o consentimento concedido

- O consentimento estava correto no banco: `havok_internal_analytics`,
  versão 2026-12-26, não revogado, concedido 30 s antes da pergunta. A
  allowlist e o modo INTERNAL também estavam corretos.
- **Causa comprovada:** `bldr_club.garmin_tokens` não tem SELECT para
  `authenticated` (correto: guarda tokens). O HAVOK lia o status da conexão
  com o cliente do usuário → erro → gate `read_failure` → fail-closed → o
  modelo respondia guiado pela frase antiga "Garmin não disponível nesta
  fase" do prompt V3. Os testes anteriores usavam leitores falsos e não
  exercitavam a RLS.
- **Correções:**
  - `garminReads(..., statusClient)`: só o status e as permissões são lidos
    com o cliente de serviço, filtrados pelo usuário autenticado, nunca os
    tokens. O resto continua sob a RLS do usuário.
  - `composeGarminStatus`: pergunta que cita a Garmin com o gate negado
    recebe a explicação do estado (desconectada, conexão inativa, sem
    permissão, sem consentimento, revogado, versão desatualizada, falha,
    rollout), sem chamar o modelo.
  - Sem dados: a resposta reconhece a conexão e a autorização e explica
    que a Garmin não envia o histórico anterior à conexão.
  - Prompt V3: a frase "Garmin indisponível" foi removida.

### Progressão: "exercício sem nome" com 20 sessões

- **Causa comprovada:**
  - Nos registros FREE, 300 de 563 séries (180 dias) têm só
    `exercise_db_id`, e o leitor resolvia nomes só por `exercise_id`.
  - O grupo do QA é **um único** `exercise_db_id` (o mesmo movimento,
    8–15 kg), e o nome dele existe na biblioteca (`exercises.exercise_db_id`).
  - 17 de 21 ids desse tipo têm nome; 4 não têm.
  - `free_name` (exercício personalizado) era ignorado.
- **Correções:**
  - O leitor resolve o nome também por `exercise_db_id`.
  - `exerciseIdentity`: o exercício precisa de id e nome resolvido, ou ser
    personalizado (`free_name`). Sem nome, ou com nome genérico, fica fora
    da progressão e é contado em `progressionExcludedUnidentified`.
  - Critério de carga: a maior carga em kg entre as séries concluídas de
    cada sessão.
  - Métricas canônicas e equivalência com o Dart intactas.

### Nutrição

Sem refeições: "0 kcal registradas" (nunca "consumidas"), em
`HAVOK_CONTEXT_POLICY`.

Publicado: `gerar-resposta-havok` **v67** (código = `b6c2ceb`, conferido na
produção; sem JWT 401, OPTIONS 200). BAE e Garmin seguem em INTERNAL.

### Checklist reduzido (não precisa de build novo; só o servidor mudou)

1. "Garmin não há dados para você me informar né?" → reconhece a conexão
   e a autorização e explica a ausência de dados sincronizados (rodapé
   "BLDR Analytics").
2. Revogar em Wearables → repetir a pergunta 1 → "você desativou as
   análises…"; reativar → volta ao item 1.
3. A pergunta de progressão do QA → um exercício com nome real, datas e
   cargas em kg; nenhum "sem nome"; nenhuma recomendação para renomear
   exercícios.
4. "Quanto comi hoje?" sem refeições → "0 kcal registradas".
5. Pendentes do QA anterior: isolamento com uma conta fora da allowlist
   (fluxo legado) e a linha `havok analytics_v3` no painel.
