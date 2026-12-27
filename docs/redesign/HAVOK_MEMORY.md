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
