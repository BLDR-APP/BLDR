# HAVOK v2 — Nutrição no chat, limite grátis e ExerciseDB

Branch `feat/havok-v2-nutrition-exercisedb`. Figma: arquivo HAVOK
`3Vqg68S8823k08VXwRuQMT`, página "Screens • Baldur" (`53:8`), protótipo a
partir de `63:29` (Start) → `63:140` (card de receita) → `63:261` (sheet
de refeição) → `63:418` (limite 3/3).

## 1. Visual (presentation)

- `HavokSheet` (`havok_sheet.dart`) refeito com `bldr_havok_v2_components.dart`
  e tokens `BldrHavokChatColorsV2` (`bldr_tokens.dart`).
- Cabeçalho: "HAVOK" + status de contexto, botões Nova conversa
  (`message-plus`) e Memória (`brain`); `BldrOfficialDivider`. Removidos o
  selo "BLDR AI", o ícone de marcador e o botão expandir (`HavokHubScreen`
  deixa de ser aberto pelo chat; o arquivo continua no repositório).
- Estado inicial: mascote oficial (assets do Figma em
  `assets/images/havok_v2/`), Live Context Card (kcal restantes, proteína que
  falta e IQD de hoje, de `GetDailySummary`/`GetNutritionGoals`/
  `GetIqdWeeklyComparison`) e prompts.
- CTAs de texto: sempre `HavokV2OutlineCta` (transparente, borda 1 px
  #D4AF37, pílula, texto dourado).

### Desvios conscientes

- Botão de enviar: círculo dourado sólido, como no mockup 63:115. É botão de
  ícone, não CTA de texto; a regra de CTA transparente vale para os CTAs.
- Moldura do chat: `showModalBottomSheet` com a moldura do mockup (fundo
  #060606, borda #C9A227, raio 42), que difere do `BldrV2Sheet`. Os sheets
  internos (refeição, foto) usam `BldrV2Sheet`.
- Fonte do título: o mockup usa Manrope, que não está no app; usa Inter 800
  no degrau 24.

## 2. Limite do plano grátis (servidor)

- `gerar-resposta-havok` decide antes de gravar a mensagem (`quota.ts`):
  - assinatura ativa em `user_subscriptions` (Stripe legado + espelho
    RevenueCat: `active`, `trialing`, `past_due`, dentro do período);
  - senão, conta o dia local do usuário (`tzOffsetMinutes` do app) em
    `bldr_club.havok_daily_quota`;
  - no limite, confirma direto no RevenueCat (API v2) antes de bloquear;
  - 3/3 → **HTTP 429** `daily_limit_reached` com `quota`.
- Falha de leitura nunca bloqueia (fail-open).
- A resposta 200 traz `quota {limit, used, unlimited}`.
- Contador incrementado após gravar a mensagem do usuário, pela função
  `bldr_club.havok_usage_increment` (só `service_role`).
- Migration **053** (`20261227000053_havok_daily_quota.sql`): tabela
  `havok_daily_quota`, que o usuário só lê e o servidor escreve. A view
  legada `havok_daily_usage` fica intacta para builds antigos.
  - Sem a 053 aplicada, o servidor não conta (libera) e o app lê a view
    legada.
- Por que não contar `havok_messages`: a política do dono é `ALL`, então o
  usuário poderia apagar mensagens e zerar o limite.
- App: contador "Plano grátis · n/3"; em 3/3 o composer é trocado pelo card
  de limite, cujo CTA abre o `ClubPaywallSheet`.

## 3. Nutrição no chat

- Artifact `recipe` V2 normalizado no servidor (`artifacts_v2.ts`):
  - título, selo, `mealSlot` (6 chaves), kcal, macros e ingredientes;
  - sem dados válidos, o artifact é descartado e o texto continua.
- Card interativo (`HavokV2RecipeCard`) → `BldrV2Sheet` com as 6 refeições
  (`HavokMealWindow`):
  - pré-seleção: a refeição indicada pelo HAVOK; senão, o horário;
  - `LogHavokRecipe` grava no diário de hoje via `LogMeal`, com macros por
    100 g derivados do total, então o diário bate com o card;
  - depois de gravar, o card mostra "✓ Registrado em …" (estado da sessão).
- Foto (câmera do composer e "Foto / IA" da Nutrição):
  - escolha câmera/galeria;
  - compressão ≤ 1280 px, JPEG 70 (`flutter_image_compress`);
  - enviada ao modelo com visão no mesmo endpoint. Comida → card de
    refeição; outra foto → resposta normal;
  - conta no mesmo limite diário;
  - a imagem não é persistida no servidor (só a mensagem de texto/📷).
- Microfone: `speech_to_text` (pt_BR/en_US/it_IT pelo idioma do app).
  - Android: `RECORD_AUDIO` + query `RecognitionService`.
  - iOS: já tinha `NSMicrophone`/`NSSpeechRecognition`.

## 4. ExerciseDB + idioma

- `gerar-plano-havok`, `gerar-treino-havok` e `gerar-resposta-havok`
  pedem, por exercício, `name_localized` (idioma do app) e `search_en`.
- Servidor: tenta o catálogo local (`search_en`, depois o nome).
  - Sem match: `resolution: UNRESOLVED`, sem 422 e sem 500.
- App (`ResolveHavokExercises` + `HavokExerciseCatalogImpl`):
  - busca na ExerciseDB pelo `search_en` (catálogo em cache do
    `ExerciseDbRapidService`);
  - com match: `upsertToSupabase` em `public.exercises`, mantendo
    `exercise_db_id`;
  - sem match: `workout_template_exercises.free_name = name_localized`.
- Aplicado no onboarding (`GenerateOnboardingPlan`) e no treino do chat
  (`WorkoutDetailScreen`).
- A chave RapidAPI segue só no app (decisão do usuário: busca no app).

## 5. Deploy / SQL (não executados — exigem autorização)

1. Migration 053 (SQL Editor ou `supabase db query --remote=<ref> --yes -f`).
2. `supabase functions deploy gerar-resposta-havok` (importa
   `../apple-revenuecat-migration/revenuecat_verifier.ts`).
3. `supabase functions deploy gerar-treino-havok`.
4. `supabase functions deploy gerar-plano-havok`.

Ordem: 053 antes do deploy do `gerar-resposta-havok`. Sem a 053 o limite
não é aplicado, mas o chat continua funcionando.

## 6. Testes

- Deno: `quota_artifacts_test.ts` (8 testes); suíte inteira 170/170, com o
  hash do pós-modelo atualizado e justificado em `legacy_regression_test.ts`.
- Flutter:
  - `test/features/club/havok_v2_test.dart`: quota, receita, refeições,
    `LogHavokRecipe`, ExerciseDB/free_name, onboarding;
  - `havok_v2_components_test.dart`: 320/440 px, `textScaler` 1,3;
  - nutrição: "Foto / IA".

## Pendências (BL-47)

- QA físico: microfone, câmera, 429 com conta grátis, paywall.
- "Registrado em" não persiste entre aberturas do chat.
- Comparação visual lado a lado com os frames no aparelho.
- `gerar-plano-havok` tem erros de tipo antigos no `deno check` (já estavam
  no `HEAD`).

## 7. Polimento pós-QA (27/12/2026) — frames 53:274, 56:22, 56:131

Só app (sem Edge Functions nem migrations).

| Ajuste | Onde |
|---|---|
| Memória como painel escuro (mini mascote, `×`, divisória oficial, contador, estado vazio, itens com ícone Tabler e `>`, card de transparência, "Gerenciar memória") | `havok_memory_sheet.dart` (`showHavokMemorySheet`) |
| Gerenciar: toque no item exclui na hora; "Limpar toda a memória" com `BldrV2ConfirmDialog`; fora do modo, toque abre Editar/Esquecer | idem |
| Pensando: status dourado, `HAVOK · Pensando •••`, card CRUZANDO SEU CONTEXTO BLDR, linhas suaves, hint "HAVOK está analisando...", Parar | `havok_sheet.dart` + `bldr_havok_v2_components.dart` |
| Sinais reais: treinos, nutrição (com meta de proteína), sono (só WHOOP com dado de hoje), sequência (≥ 1 dia) | `havok_thinking_signals.dart` |
| Digitando: revelação progressiva (≤ ~2,5 s), selo "Contexto analisado · …", cursor dourado, hint "Gerando resposta...", Parar | `havok_sheet.dart` |
| 3ª sugestão do Dashboard (Nutrição) e todas as sugestões iniciais em `AppLocalizations` | `havokInitialSuggestions` |
| Card de métricas em terços exatos (divisores sobrepostos) | `HavokV2ContextCard` |
| Linha dourada só na curva superior | `BldrV2TopEdgePanel` (opcional; demais sheets inalterados) |

Decisões e limites:

- **Parar no Pensando** só deixa de esperar nesta tela: o servidor já
  recebeu a pergunta, grava a resposta e conta no limite diário. Ela
  aparece ao reabrir a conversa.
- **Parar no Digitando** mantém só o texto já mostrado nesta sessão; o texto
  completo continua salvo e volta ao reabrir.
- **Sono/wearable:** o app só tem dado local de WHOOP. Garmin é processado
  no servidor (`garmin_internal.ts`) e Apple Health não é lido para o HAVOK
  (regra do CLAUDE.md), então nunca aparecem no card.
- "Gerenciar memória": fundo transparente, borda e texto `#D4AF37` (pedido
  explícito; o mockup usa preenchimento dourado sutil). Título 22 → 24 (escala v2).
- Durante a revelação o texto é simples; ao terminar vira Markdown.
- Plural "0 itens ativos" usa `=0` explícito (o CLDR do português trata 0
  como "one").

Testes: `test/features/club/havok_v3_polish_test.dart`.

## 8. Resposta finalizada (27/12/2026) — frames 69:44, 69:114

Só app. Commit `ac3d6b7`.

- Resposta sem bolha: mesmo `HavokV2AgentHeader` do Pensando/Digitando
  (badge 30 px + "HAVOK · Agora"/"há N min"/HH:mm), selo "Contexto
  analisado" (só respostas desta sessão; o histórico não guarda os sinais) e
  `BldrMarkdownText` em largura total com `havokV2AnswerStyle()` — o mesmo
  estilo do texto do Digitando, sem salto. Corte do Parar preservado.
- Cards de resumo: `HavokV2InsightGrid` (pares 50/50, gap 10, altura igual;
  ímpar em largura total). Ícone/destaque pelo título (plano/semana →
  calendário e valor dourado; treino/sessão/recuperação → atividade).
  Valor zerado → "Nenhum treino ainda · Comece quando quiser" (ou "Nada
  registrado ainda"), em PT/EN/IT.
- Recuo legado de 34 px removido dos cards de resumo, treino, rascunho e
  Garmin.
- "CONTINUAR CONVERSA" (`HavokV2ContinueButton`): toque envia na hora; a lista
  é limpa no início de todo envio, então só aparece sob a última resposta.
- Degradê de 34 px no topo da conversa quando rolada (> 4 px).

Testes: `havok_v3_polish_test.dart`, `havok_insight_cards_test.dart`,
`havok_suggestions_layout_test.dart`.
