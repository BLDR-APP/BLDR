# BLDR Fitness — Regras do Projeto

App Flutter (fitness) em **Clean Architecture por features**. Antes de mexer em
qualquer coisa, consulte:

- **[ESTRUTURA.md](ESTRUTURA.md)** — onde está cada tela/camada e o padrão de
código (leia primeiro).
- **[ARCHITECTURE.md](ARCHITECTURE.md)** — decisões, fases da migração e
dívidas conhecidas.
- **[docs/redesign/DESIGN_SYSTEM.md](docs/redesign/DESIGN_SYSTEM.md)** — tokens e
  componentes visuais da fase 1. Implementados em `lib/theme/bldr_tokens.dart` e
  `lib/design_system/bldr_components.dart`. Telas devem compor a partir deles.
- **[docs/redesign/REDESIGN_SPEC.md](docs/redesign/REDESIGN_SPEC.md)** — mudanças
  tela a tela. Itens [V] são visuais; [F] dependem de código ainda não escrito.
- **[docs/redesign/BACKLOG_FUNCIONAL.md](docs/redesign/BACKLOG_FUNCIONAL.md)** —
  fase 2, pós-visual.
- **[docs/redesign/HAVOK_SPEC.md](docs/redesign/HAVOK_SPEC.md)** — HAVOK como
  agente: camadas, localização, limites de segurança.

> **Redesign em andamento:** mudanças visuais são presentation-only. Nenhum item
> [V] toca `domain/` ou `data/`, altera assinatura de use case ou muda rota.

## Rebranding v2 — Figma

Os mockups do Figma são a **fonte da verdade visual**: a implementação deve
ficar igual ao desenhado.

- Arquivo: `https://www.figma.com/design/Bn5NBPkg7Yr1shm5F7vmb0/Home`
  (fileKey `Bn5NBPkg7Yr1shm5F7vmb0`).
- Ler cada estado pelo MCP do Figma (`get_design_context` + `get_screenshot`),
  um node por vez. **Não** usar código de plugins de exportação para Flutter
  (layout absoluto, cores fixas, sem dados, perde elementos).

### Precedência

Em telas com mockup no Figma, **o mockup vence o DESIGN_SYSTEM.md e o
REDESIGN_SPEC.md**. Não "corrigir" o mockup para seguir regras da fase 1 — ele
as contradiz de propósito: cards sólidos em vez de glass (G2), peso 700 (G7),
cores oficiais do WHOOP nos anéis (G4), CTAs em caixa alta (G8), fundo
`#050505` (G1). Telas sem mockup continuam seguindo a fase 1.

Exceções ao Figma:

- **Guidelines do WHOOP:** selo "DATA BY WHOOP" e wordmark mantêm os tamanhos
  mínimos já implementados em `bldr_whoop_card.dart`. Sem `colorBlendMode`.
- **Responsividade:** em 440 px de largura fica idêntico ao frame; em telas
  menores, adapta proporcionalmente, sem overflow e sem esconder elementos.

### Escala tipográfica (v2)

- Degraus fixos em `BldrTextV2` (`BldrTextV2.scale`): **11 · 12 · 13 · 15 · 17 ·
  20 · 24 · 28 · 32**, mínimo 11. Cada tamanho do mockup vai para o degrau mais
  próximo (empate sobe); pesos, cores e espaçamento entre letras seguem o
  mockup. Nunca usar tamanhos soltos em telas v2.
- Sem overflow, corte ou sobreposição em 320 e 440 px e com `textScaler` 1,3;
  textos longos com reticências. Detalhes e exceções em
  `docs/redesign/TREINOS_V2.md`.

### Ícones (v2)

- Ícones: sempre Tabler Icons, conforme o nome da camada no Figma. Não usar
  ícones do Material em telas do rebranding.

### Sheets e confirmações (v2)

- Sheets e confirmações: sempre `BldrV2Sheet` e `BldrV2ConfirmDialog`
  (`lib/design_system/bldr_v2_sheet.dart`). Não usar
  `showModalBottomSheet`/`AlertDialog` com visual próprio em telas do
  rebranding.

### Divider oficial (regra permanente)

- Todo divider, em qualquer interface do BLDR (Home, Treinos, Nutrição,
  Esportes, Evolução, Comunidade, Profile & Settings, Autenticação, HAVOK,
  sheets, dialogs, cards e componentes compartilhados), corresponde ao
  componente **Assets > BLDR OFFICIAL COMPONENTS > Divider**
  (`https://www.figma.com/design/i7tNK50cQOCmGJkVQvjLoN/BLDR-OFFICIAL-COMPONENTS`,
  node `27:31`).
- Figma: usar a instância vinculada; sem detach, sem recriar à mão.
- Flutter: sempre `BldrOfficialDivider`
  (`lib/design_system/bldr_official_divider.dart`). Preserva gradiente
  (#353535 0% → #D4AF37 49% → #353535 0%), espessura 0,5 px e pontas
  redondas; só a largura/recuo se adaptam ao contexto.
- Proibido como substituto visual: `Divider`/`VerticalDivider` do Material,
  `Container` com linha sólida, `BorderSide` ou implementações locais.
- Telas legadas fora do escopo atual não são refatoradas em massa:
  divergências vão para o backlog (`docs/redesign/DESIGN_SYSTEM.md` §Divider).

### Wearables — tela universal (decisão oficial de produto)

- O frame **158:131** (Profile, desenhado com o WHOOP) é a **Universal
  Connected Wearable Screen**: a ÚNICA tela de gerenciamento de wearables
  (WHOOP, Garmin, Apple Health e futuros). Flutter:
  `WearableManagementScreen` + `WearableIntegration` (domínio) +
  `WearableIdentity` (nome/ícone). Não criar tela por fabricante nem pedir
  mockup por provedor. Detalhes: `docs/redesign/DESIGN_SYSTEM.md` §13.

### Pagamentos e Apple Health (decisões oficiais)

- **RevenueCat** é a plataforma oficial de todas as novas assinaturas (iOS e
  Android, pelas lojas). **Stripe** é só infraestrutura legada de quem já
  assina; remover a aquisição Stripe nunca pode prejudicar esses usuários.
  Toda compra passa por `CheckClubPurchaseEligibility` (BL-25); restaurar
  compras nunca é bloqueado. Ver `docs/integrations/REVENUECAT_STRIPE_TRANSITION.md`.
- **Apple Health:** a ampliação de dados é só capacidade de autorização e
  leitura (`AppleHealthReader`). Usar os dados em qualquer funcionalidade
  exige autorização específica. Proibido criar coleta automática,
  persistência, sincronização ou compartilhamento desses dados sem
  aprovação. Catálogo: `docs/profile/APPLE_HEALTH_DATA_CATALOG.md`.

### Garmin no HAVOK — só processamento interno (decisão oficial)

- Garmin → BAE → HAVOK é determinístico e interno (`garmin_internal.ts`,
  `garmin_answer.ts`): perguntas Garmin são respondidas pelo BAE sem o
  modelo (`garmin_derived`). Escopo INTERNAL até o aviso §6.6.
- `garmin_tokens` não é legível por `authenticated`: o status da conexão é
  lido pelo cliente de serviço, filtrado pelo usuário, e nunca os tokens.
  O resumo vai em `response_data.garminInsight` e nunca entra em prompt,
  histórico, resumo, memória ou log.
- Consentimento próprio (`havok_internal_analytics`), separado do de IA
  externa. `GARMIN_AI_*` seguem desligadas.
- Kill switch `HAVOK_GARMIN_INTERNAL`. Ver `docs/integrations/GARMIN_HAVOK_INTERNAL.md`.

### HAVOK — memória e rollout (decisão oficial)

- Memória persistente só a partir de declaração explícita na mensagem atual
  do usuário, validada no servidor (`memory_policy.ts`); nunca de wearables,
  saúde/lesões ou inferência do modelo. Mesma tabela `havok_memories`.
- BAE V3: o período vem da mensagem (`requestedDays`, ≤ 366 dias); fatos
  extras vão em `history`, nunca em `metrics` (equivalência Dart).
- BAE V3: `HAVOK_ANALYTICS_V3` é o kill switch; modo
  `HAVOK_ANALYTICS_V3_ROLLOUT_MODE` (OFF/INTERNAL/GLOBAL). Ver
  `docs/redesign/HAVOK_MEMORY.md`.

### Esportes V2 (decisão oficial)

- Entrada única: NavBar → Treino → Workout HUB → aba Esportes. Rotas e
  deep links legados só redirecionam (`SportsEntry`); o gating CLUB fica no
  WorkoutsScreen. Não recriar telas de esportes fora de `lib/features/sports/`.
- Mapas: `flutter_map` + CARTO escuro (sem Mapbox até haver token aprovado).
  Android sem `ACCESS_BACKGROUND_LOCATION`. Ver `docs/redesign/ESPORTES_V2.md`.

### Feedback (decisão oficial)

- `send-feedback` grava no Admin novo (`weaqnuktoyhvfcwzgnav`) com os
  secrets `ADMIN_FEEDBACK_*`; `GESTAO_*` continuam com `get-whats-new` e não
  devem ser trocados sem auditoria. Identidade sempre da sessão. Ver
  `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md`.

### Autenticação V2 (decisão oficial)

- Cadastro confirmado por **OTP de 6 dígitos** nativo do Supabase
  (`VerifySignupOtp`); o link legado continua no e-mail para builds antigos.
  Contrato de auth, UID, sessões e identidade do RevenueCat preservados.
  Componentes em `bldr_auth_v2_components.dart`. Ver `docs/authentication/`.

### Campos de entrada — camada única (regra permanente)

- Todo campo de entrada do BLDR tem UMA única camada responsável pela
  decoração (borda, fundo, raio). Proibido sobrepor bordas, backgrounds ou
  corner radius. Unidades (kg, kcal, g, cm) ficam dentro dessa camada.
- Campo com moldura desenhada por fora (container) ou inline sem moldura:
  `decoration: BldrInputDecoration.bare(InputDecoration(...))`
  (`lib/design_system/bldr_input_decoration.dart`). Nunca só
  `border: InputBorder.none`: o tema global define `enabledBorder`,
  `focusedBorder` e `filled`, que vencem o `border`.
- Foco e erro passam a ser desenhados na moldura externa. Reutilizar os
  componentes oficiais (`BldrTextFieldV2`, etc.). Detalhes:
  `docs/redesign/DESIGN_SYSTEM.md` §14.

### Cobertura de frames (regra permanente)

- Um frame aprovado só está "implementado" com: tela Flutter, navegação
  funcional, paridade com o frame, estados pertinentes e evidência
  (screenshot/teste). Infra pronta ou testes verdes não bastam. Matriz:
  `docs/profile/PARIDADE_FUNCIONAL.md` §Cobertura de frames.

### Regras

1. **Presentation-only**, como no resto do redesign. Valores dos mockups
   ("71 kg", "Push A", "Bom dia") são exemplos — ligar ao dado que o widget já
   recebe.
2. **Tokens do Figma são adicionados** em `lib/theme/bldr_tokens.dart`, numa
   seção própria (v2). Não sobrescrever os da fase 1: telas ainda não
   redesenhadas não podem mudar. Nenhum `Color(0x…)` dentro de widgets.
3. Elementos repetidos (card sólido, chip de stat, barra, anel, CTA com borda)
   viram componentes em `lib/design_system/`.
4. Textos novos ou alterados vão para os `.arb`.
5. **Mockup que exige funcionalidade inexistente → parar e avisar.** Listar o
   que falta e esperar aprovação; não implementar por conta própria.
6. Ao fim de cada estado: validação obrigatória (abaixo) + comparação com o
   `get_screenshot` do node.

### Home — estados (frame 440 × 956)

Uma única tela (aba 0 do `dashboard.dart`) com seções que recebem o próprio
estado — não criar uma tela por estado. Reaproveitar `BldrWhoopCard`,
`BldrNavBar` e `BldrBackground`. O efeito de cards empilhados do wearable deve
ser um widget genérico que recebe o card ativo, para o Garmin encaixar depois.

| Seção | Estado | node-id |
|---|---|---|
| Base | Sem insight do Havok | `57:388` |
| Havok | Banner flutuante / card expandido | `57:390` / `57:389` |
| Treino de hoje | Planejado / descanso / sem plano | `57:387` / `57:386` / `57:385` |
| Treino de hoje | Em andamento / concluído | `57:380` / `57:379` |
| Wearable | WHOOP / sem wearable / dados indisponíveis | `57:384` / `57:382` / `57:381` |

Fora do escopo: Garmin (`57:383`, integração não existe) e os frames ocultos
`2:5` e `19:297`.

## Carregamento (Redacted Loading v1.0) — obrigatório

Toda tela/feature nova que carrega dados de leitura segue
**[docs/redesign/REDACTED_LOADING_V1.md](docs/redesign/REDACTED_LOADING_V1.md)
§0**:

- Seções com `BldrRedacted` (`lib/design_system/redacted/`) usando o widget
  real + placeholder constante e inerte. **Sem spinner de tela inteira**
  para leitura.
- Estado via `SwrStateMixin` + `SwrCache` (`lib/core/async/`): chave
  `'<feature>/<seção>'`, `SwrTtl` adequado, `markStalePrefix`/`invalidate`
  após escritas, erro com dado em tela → toast.
- Estados operacionais (treino ativo, assinatura, paywall, HAVOK,
  rastreamento) nunca decididos pelo cache: snapshot `realtime` e sempre
  revalidar. Ações explícitas (salvar, upload, pagamento) mantêm indicador
  próprio.
- Tokens fixos: `BldrColorsV2.redactedBone`/`redactedHighlight`, shimmer
  1.600 ms. Não alterar sem aprovação.
- Scroll principal de aba com `PageStorageKey`. Teste de revisita sem
  skeleton e placeholder inerte em `test/`.

## Regras inegociáveis

1. **Telas nunca acessam dados diretamente.** Proibido `Supabase.instance`,
  `FirebaseFirestore.instance` ou `XService.instance` em `presentation/`.
   Dados entram via use case/repository: `getIt<UseCase>()`.
2. **Código novo segue o layout de feature**: `lib/features/<x>/{domain,data,presentation}`.
  Queries só em `data/datasources/`; regras de negócio em `domain/`.
3. **Erros são** `Failure` **via** `Result<T>` (`lib/core/errors/`), com mensagem
  pt-BR pronta para a UI. Nada de `throw Exception('...$error')` atravessando camadas.
4. **Imports absolutos**: `package:bldr_fitness/...`. Nunca relativos (`../..`).
5. **Dependência nova → registrar em** `lib/core/di/injection.dart`**.**
6. `lib/services/` é **legado em extinção**: só os repositories podem usá-lo.
  Não adicionar métodos lá para consumo de telas (exceção documentada:
   `UserService` abriga dados de perfil até a feature profile nascer).
7. **Toda feature/regra nova ganha teste de unidade** em `test/features/<x>/`
  com repository fake (exemplos em `test/features/auth/` e `test/features/nutrition/`).
8. Usuário logado: `getIt<GetCurrentUser>()()` / `getIt<AuthRepository>()` —
  nunca `auth.currentUser` do SDK em telas.



## Validação obrigatória antes de encerrar

```bash
dart analyze lib
flutter test test/features
```

Ambos devem passar sem erros novos.

## **Avisos de ambiente**

- Ambiente atual: **PC novo (Xcode 26)** — builda iOS normalmente.

- O Mac antigo (macOS 13 / Xcode 15.2) **não builda iOS**: o projeto usa o formato

  do Xcode 26. Não "consertar" o `project.pbxproj` para abrir lá.

- Build iOS por linha de comando: `xcodebuild -workspace ios/Runner.xcworkspace
  -scheme Runner -destination 'generic/platform=iOS Simulator'` **sem**
  `-sdk iphonesimulator` (o SDK forçado quebra o asset catalog do Watch).
- Sempre abrir `ios/Runner.xcworkspace` — nunca o `.xcodeproj` (com CocoaPods, o

  `.xcodeproj` sozinho não enxerga os Pods e gera erros de `lstat` no pub-cache).

- `ios/Flutter/Generated.xcconfig` é por máquina — não commitar.
- `android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist`
  são por máquina (ignorados no Git): baixar do Console do Firebase,
  projeto `bldr-app-notifications` (Android `com.bldr_fitness.app`, iOS
  `com.bldr-fitness.app`). Nunca commitar nem gerar provisórios.

- Config de chaves em `dart_defines.dev.json` (nunca hardcode de chave em Dart).

## Backlog

- Backlog oficial: **[docs/redesign/BACKLOG_FUNCIONAL.md](docs/redesign/BACKLOG_FUNCIONAL.md)**
  (pendências ativas na seção BL-xx). Não criar backlogs paralelos.
- A cada unidade relevante, atualizar também **ESTRUTURA.md** e
  **ARCHITECTURE.md** quando a mudança afetar estrutura, camadas, decisões
  ou dívidas — junto com o backlog, no mesmo commit de docs.

## Supabase CLI — deploy de Edge Functions

- Método preferencial: `supabase functions deploy <nome> --project-ref
  vhxwujoymxkxyiognual`, **uma função por vez**, com o `verify_jwt` do
  `supabase/config.toml` (que deve espelhar a produção). Nunca deploy global
  nem `--no-verify-jwt` indiscriminado.
- Projeto do app: `vhxwujoymxkxyiognual` (BLDR APP). Não confundir com o
  Supabase do BLDR Admin.
- Migrations: histórico remoto não reconciliado (aplicações manuais). Proibido
  `db push`, `db reset`, `migration up`/`repair`; aplicar cada SQL
  individualmente pelo SQL Editor.
- Aplicação individual de SQL: `supabase db query --remote=<ref> --yes -f <arquivo>`.
- Consultas remotas só com `supabase db query --read-only`. Sem
  `secrets set/unset`, deploy ou alteração remota sem autorização explícita.
  Guia: `docs/profile/INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` §9.

