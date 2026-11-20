# NavBar v2 (Liquid Glass + minimizar no scroll) — Auditoria

> Auditoria **somente leitura** (2026-11-20). Nenhum código alterado.
> Fontes: `BLDR_Navigation_System_v1.1.md`; Figma `i7tNK50cQOCmGJkVQvjLoN`
> — frame oficial **101:236** "NavBar • Oficial" (atualizado pelo usuário;
> substitui 96:205), cápsula 97:3, HAVOK 97:26, "NavBar • ANTIGA" 52:2;
> código atual; pub.dev `ios_liquid_glass`.
>
> **Decisão nova do produto:** a NavBar **minimiza no scroll**. Ficam sem
> efeito as proibições de hide/minimize do doc v1.1 (§2 item 4, §4 e
> critérios). Continuam obrigatórios: 5 destinos + HAVOK sempre acessíveis
> (inclusive minimizada), Tabler outline thin, HAVOK em cápsula separada e
> fora da seleção, alvos de toque acessíveis.

## 1. NavBar atual

| Item | Onde |
|---|---|
| Widget em produção | `BldrNavBarV2` — `lib/design_system/bldr_v2_components.dart` |
| NavBar fase 1 (vitrine/legado) | `BldrNavBar` — `lib/design_system/bldr_components.dart` (só no `bldr_showcase_screen`) |
| Uso | `shared/presentation/dashboard/dashboard.dart` → `Scaffold(extendBody: true, bottomNavigationBar: BldrNavBarV2(...))` |
| Tokens | `BldrSpacingV2.navHeight = 42`, `navBottom = 22`, `BldrRadiusV2.navPill = 60`, `navHavok = 15`, `BldrColorsV2.goldFill`, `navIcon #939393`, `BldrSpacing.navClearance = 130` |

**Estado de navegação:** `_DashboardState` com `TabController(length: 6)` e
`TabBarView(physics: NeverScrollableScrollPhysics)` — abas 0 Home, 1 Treinos,
2 Comunidade, 3 Club (sem botão na barra), 4 Nutrição, 5 Perfil. A barra tem
5 índices; `_navIndex`/`_tabFromNav` mapeiam (Club → `-1`, nenhum ativo).
`_onTabSelected` faz `setState` + `animateTo`; incrementa revisões de Home e
Treinos para recarregar. Não há rotas por aba nem IndexedStack; o
`TabBarView` não mantém estado das abas fora da tela (sem keep-alive).

**HAVOK:** `onHavokTap: () => showHavokSheet(context, originScreen:
_havokOriginScreen)` (`dashboard.dart:452`). É uma ação separada, **não
altera `_selectedIndex`** → ao fechar o sheet, a aba ativa continua a mesma
(requisito §2.8 já atendido).

## 2. Indicador e estado de seleção

| | NavBar v2 atual (código) | Figma "NavBar • ANTIGA" 52:29 (Home ativo) | Figma oficial 101:236 | NavBar fase 1 (legado) |
|---|---|---|---|---|
| Ativo | Ícone tinto `#D4AF37` (`ColorFilter srcIn`) | Ícone dourado | **Sem variante de seleção** (todos cinza) | Círculo 46 `#E0B830` 16% + ícone `#E0B830` |
| Inativo | SVG original `#939393` | Cinza | Cinza | Ícone branco 40% |
| Indicador/lente | **Nenhum** | Nenhum | Nenhum | Círculo de fundo |
| Animação | **Nenhuma** (troca seca) | — | — | Nenhuma |
| Fundo da pílula | `goldFill` (dourado 16%) + borda `#D4AF37` | **Preto** + borda `#D4AF37` | Vidro `#101010` plus-lighter + branco 4% luminosity, sombras de borda `#d0d0d0/#ccc`, sem borda dourada | Vidro escuro 55% + blur 14 |

Código do ativo atual:
```dart
colorFilter: active
    ? const ColorFilter.mode(BldrColorsV2.gold, BlendMode.srcIn)
    : null,
```

**Diferenças / pontos para decidir**
- O "estado de seleção da NavBar anterior" a preservar é **só a cor dourada do
  ícone** (sem lente, sem círculo, sem animação). O doc v1.1 §5 pede que o
  "indicador herdado se desloque de modo fluido" — **não existe indicador**
  para deslocar. → Pergunta Q2.
- Seleção só por cor conflita com §7 ("não depender exclusivamente da cor").
- O fundo da pílula no código (dourado 16%) já difere do Figma antigo
  (preto); o oficial novo é vidro neutro, sem dourado.

## 3. Ícones

- Os 5 ícones são **Tabler**: `tabler-icon-home`, `-barbell`, `-users`,
  `-tools-kitchen-2`, `-user` (nomes das camadas no Figma 97:16–97:24 e nos
  SVGs `assets/images/v2/icons/nav_*.svg`).
- **Traço fino:** os SVGs são exportação do Figma com o traço **convertido em
  contorno** ("Vector (Stroke)", espessura 1 px em 24 × 24 — Tabler com
  stroke 1, o "outline thin"), cor `#939393`.
- Pacote `flutter_tabler_icons ^1.43.0` está no projeto, mas é **fonte com
  traço fixo 2** — não reproduz o traço fino. **Manter os SVGs atuais**
  (`flutter_svg`), recolorindo por `ColorFilter`. Recomendação: reexportar do
  frame 101:236 só para conferir que são idênticos.
- **HAVOK — conflito:** o frame oficial novo (101:236) usa uma **imagem
  raster nova** "havok_navbar_512_beta 1" (512 × 512, mascote preto em forma
  de chama, desenhada 51 × 51 sobre a cápsula 56 × 56). O código usa o vetor
  da pantera dourada `assets/images/havok_vector.svg` (21.5 × 24.4), que é o
  "emblema original" exigido pelo doc §2.3. O asset novo **não existe** no
  repositório. → Pergunta Q1.

## 4. `ios_liquid_glass`

| | |
|---|---|
| Versão | **0.10.0** (pub.dev, ~2 meses); MIT; 130 pontos, adoção baixa (~100 downloads) |
| SDK | Dart ≥ 3.8 (Flutter 3.44.9 do projeto atende); iOS 26 SDK para o tier nativo; deployment pode ficar menor |
| Android | Sem código nativo: Dart puro com fallback "frosted" |
| Tiers | **Nativo** (iOS 26: `UIGlassEffect` via **platform view**, 1 view por controle; exige `io.flutter.embedded_views_preview`), **Liquid** (shader Impeller via `liquid_glass_easy`: refração real dos pixels Flutter, aberração cromática, "gota" com mola), **Frosted** (blur Flutter) |
| API | `LiquidGlassTabScaffold`, `LiquidGlassBottomNav(.liquid)`, `LiquidGlassContainer`, `LiquidGlassButton/IconButton` (`minTapTargetSize` 44), `LiquidGlassStyle` (`nativeVariant` regular/clear, `nativeTintColor`, fallback `frostedBlurSigma`, `frostedTintOpacity`…), `LiquidGlassVisibility` |
| Minimizar no scroll | **Não oferece** (`tabBarMinimizeBehavior` não aparece na doc) |
| Limitações | Não aceita `Opacity`/`FadeTransition`/clip sobre o vidro nativo (desliga o efeito); muitos controles = custo de platform view; liquid tier precisa Impeller e restart completo; nativo não informa o que amostra (sem cor adaptativa do ícone); ícones de tab nativa só como PNG; simulador exagera artefatos |
| UIScene | **Não documentado.** O app usa `FlutterSceneDelegate` (Info.plist `UISceneConfigurations`) → validar em aparelho |
| Impeller | iOS usa Impeller por padrão (não há `FLTEnableImpeller=false` no Info.plist) → tier liquid viável |

**Parâmetros do Figma (Refraction 70, Frost 6, Light Angle 0, Splay 20,
Depth 30, Dispersion 20)**
- Nativo iOS 26: **nenhum é configurável** (só regular/clear + tint). O
  material da Apple define refração/luz.
- Liquid tier: só `chromaticAberration` (≈ Dispersion). Refração, depth,
  light angle e splay **não expostos** (classe `LiquidGlassStyle` não aberta
  linha a linha — conferir na implementação).
- Fallback Flutter próprio: Frost ≈ `BackdropFilter` sigma; Light/Splay ≈
  gradiente de borda + highlight; Depth ≈ sombra interna; Refraction e
  Dispersion reais exigem **fragment shader** (custo GPU).

**Alternativas**
- `liquid_glass_widgets` 1.19.0 (publisher verificado): shader Flutter com
  blur, specular e aberração cromática — candidato a **fallback/plano B**
  multiplataforma.
- `liquid_glass_easy` 5.2.0: shader de lente (base do tier liquid).
- `cupertino_native_better` 2.11.0: controles nativos iOS 26 (tab bar nativa).

**Recomendação:** cápsulas desenhadas em Flutter (geometria, ícones SVG,
seleção, minimização sob nosso controle) com **material plugável**:
(a) `LiquidGlassContainer` nativo atrás de cada cápsula no iOS 26;
(b) fallback Flutter (BackdropFilter + borda/brilho) no Android, iOS < 26 e
enquanto o QA não aprovar o nativo. A tab bar nativa (`LiquidGlassTabScaffold`)
**não** serve: não reproduz a seleção dourada, o emblema do HAVOK nem a
minimização customizada.

## 5. Minimização no scroll

### a) Nativo × Flutter
- iOS 26: `UITabBarController.tabBarMinimizeBehavior = .onScrollDown`
  (SwiftUI `.tabBarMinimizeBehavior(.onScrollDown)`): a tab bar encolhe para
  uma cápsula com o ícone da aba ativa ao rolar para baixo e volta ao rolar
  para cima; o acessório (`tabViewBottomAccessory`) se reposiciona. Exige a
  tab bar **nativa** — o `ios_liquid_glass` não expõe isso.
- **Replicar em Flutter** (recomendado) com um controlador global
  `BldrNavBarController` (`ValueNotifier<bool minimized>`) no dashboard:
  - Cada aba marca **explicitamente** sua rolagem principal com um widget
    `BldrNavScrollSource` (um `NotificationListener<ScrollNotification>`
    colocado logo acima do scrollable principal). Só ele alimenta o
    controlador.
  - Filtros: `notification.depth == 0`, `metrics.axis == Axis.vertical`,
    `ScrollUpdateNotification` com `dragDetails != null` ou inércia do mesmo
    gesto.
  - Regras: acumula delta na mesma direção; **minimiza** após 24 pt para
    baixo e com `pixels > 56`; **expande** após 12 pt para cima, ao chegar ao
    topo (`pixels <= 0` / overscroll no topo), ou se o conteúdo não rola
    (`maxScrollExtent < 1`). Zera o acumulador ao inverter a direção
    (histerese, sem oscilar). Velocidade alta para baixo (> 1500 pt/s)
    minimiza na hora; para cima (> 800 pt/s) expande na hora.
  - Ao trocar de aba: expande; ao voltar ao app (resumed): expande.

### b) Estado minimizado (sem frame no Figma → **proposta para aprovar ou desenhar**)
- Cápsula principal vira **círculo 56 × 56** (raio 28), mesmo material,
  mostrando **só o ícone da aba ativa** em dourado (24 × 24).
- **Posição:** ancorada na borda esquerda do conjunto (onde a pílula
  começa); o HAVOK **não se move** (alvo estável sob o polegar). Alternativa
  B: o conjunto recentraliza (56 + 12 + 56 = 124) — mais simétrico, mas o
  HAVOK desliza.
- **Animação:** morph de largura 244 → 56 com os 4 ícones inativos em fade
  + escala 0.8; 300 ms `Curves.easeOutCubic` ao minimizar, 280 ms
  `Curves.easeOutBack` (overshoot leve) ao expandir. Movimento reduzido:
  troca em 120 ms (fade) ou instantânea.
- **Toque** no círculo: expande (não troca de aba). A barra fica expandida
  até o próximo gesto de rolar para baixo.

### c) Rolagens que não podem disparar
- Só a rolagem marcada com `BldrNavScrollSource` controla. Ignorados por
  construção: sheets (rota própria, a notificação não chega à aba),
  carrosséis/`PageView` horizontais (eixo), listas internas (depth > 0 ou
  sem marcador), `RefreshIndicator` (overscroll no topo = expandir).
- Telas com abas internas (Comunidade, Perfil com `PageView`): marcar o
  scrollable vertical de **cada** aba interna; ao trocar a aba interna,
  expandir.
- Rotas empurradas por cima do dashboard (detalhes, treino ativo) não têm a
  barra → não afetam.

### d) Toque, movimento, leitor de tela
- Círculo minimizado 56 × 56 (≥ 44 pt). Expandido: 5 slots de 48.8 pt
  (244/5) ou 44 pt mínimo em telas estreitas.
- Movimento reduzido (`MediaQuery.disableAnimations`): sem morph.
- **Leitor de tela ativo** (`MediaQuery.accessibleNavigation`): **não
  minimizar** (recomendado). Se minimizar mesmo assim: o círculo expõe
  `Semantics(button, label: "Navegação, aba atual: X", hint: "toque duas
  vezes para expandir")` + 5 `CustomSemanticsAction` (um por destino) +
  o HAVOK continua com seu próprio rótulo.

### e) Interações
- **Sheets** (`BldrV2Sheet`): cobrem a barra (scrim); não mexer no estado.
- **Teclado:** com `extendBody`, a barra fica atrás do teclado; manter.
- **FAB da Nutrição** (`bottom: inset + 84`): a altura da barra não muda
  ao minimizar → o FAB não pula. Opcional: descer o FAB 0 pt.
- **Card do HAVOK na Home** (`havok_insight_widget`, inline): sem conflito.
- **Toasts:** no topo → sem conflito.

## 6. Conteúdo por trás da barra

Já é o modelo atual: `Scaffold(extendBody: true)`; o corpo recebe
`MediaQuery.padding.bottom` com a altura da barra e as telas usam
`BldrSpacing.navClearance` (130) ou `bottomInset + 110` (Nutrição).

| Tela | Rolagem principal | Padding inferior hoje | Ação |
|---|---|---|---|
| Home | `SingleChildScrollView` (`dashboard.dart:489`) | `navClearance` 130 | marcar fonte |
| Treinos | `CustomScrollView` (`workouts_screen.dart:482`) | `navClearance + …` | marcar; há 2º `CustomScrollView` (l.1094) em outra seção |
| Comunidade | `CustomScrollView` (`comunidade_screen.dart:492`) + `ListView` (l.671) | `navClearance + 40` / 48 | marcar a principal; `ListView` com 48 fica coberto → revisar |
| Nutrição | `ListView` (`nutrition_hub_sections.dart:674`) | `bottomInset + 110` | marcar |
| Perfil | `PageView` horizontal (l.1092) + `SingleChildScrollView` (l.1504) | a conferir | marcar o vertical |

Altura nova 56 (era 42) → a barra cresce 14 pt; `navClearance` 130 cobre
(22–34 de safe + 56 + folga). **Minimizar só muda a largura**, então o
padding é o mesmo nos dois estados (sem salto de layout).

## 7. Geometria

- 440 pt: 244 + 12 + 56 = 312 centralizado.
- **320 pt:** com margem lateral 16 → 288 disponíveis < 312. Proposta:
  pílula `= largura − 32 − 12 − 56` com mínimo **220** (5 × 44); em 320 pt
  dá exatamente 220. HAVOK fixo 56.
- `textScaler 1.3`: sem texto na barra → sem impacto; rótulos só semânticos.
- Safe area: `bottom = max(22, viewPadding.bottom)` (já é a regra atual).

## 8. Acessibilidade

- Rótulos já existem (`nav_tab_*`, `havok_entry_semantics`) com
  `selected` e `button`. Manter nos dois estados (ver §5d).
- Contraste: ícone inativo `#939393` sobre vidro escuro ≈ 4.5:1 em fundo
  escuro; sobre fotos claras atrás do vidro pode cair → o material precisa
  de tint escuro mínimo (fallback: `#101010` ~60%). Validar em fotos claras
  (Comunidade, check-ins).
- Ativo só por cor: propor reforço não visual (já há `selected: true`) e,
  se aprovado, um ponto/linha dourada de 4 pt abaixo do ícone (Q2).

## 9. Proposta de texto para a v1.2 (não aplicado ao arquivo original)

> **§2 item 4 (substitui):** A NavBar **minimiza durante a rolagem para
> baixo** da tela da aba ativa e **expande** ao rolar para cima, ao tocar na
> barra minimizada, ao chegar ao topo, ao trocar de aba e ao voltar ao app.
> No estado minimizado a cápsula principal mostra só o ícone da aba ativa;
> **o HAVOK permanece visível e na mesma posição**. Os cinco destinos ficam
> a **um toque** (o toque expande; não troca de aba).
>
> **§4 (substitui):** Somente a rolagem vertical principal de cada aba,
> marcada explicitamente, controla a barra. Rolagens horizontais, listas
> internas, sheets e rotas empilhadas não alteram o estado. Limiares:
> minimizar após 24 pt para baixo com deslocamento > 56 pt; expandir após
> 12 pt para cima; histerese ao inverter a direção.
>
> **Estados:** `expandida` (244 × 56 + HAVOK 56) · `minimizada` (56 × 56
> com ícone ativo + HAVOK 56) · `transição` (300 ms ease-out; reduzido:
> ≤ 120 ms ou nenhuma). Com leitor de tela ativo, a barra não minimiza.
>
> **Critérios de aceite (novos/alterados):**
> - [ ] Rolar para baixo na rolagem principal minimiza; para cima, topo,
>   toque, troca de aba e retorno ao app expandem.
> - [ ] Carrossel horizontal, lista em sheet e abas internas não minimizam
>   por engano.
> - [ ] HAVOK visível e com o mesmo alvo nos dois estados; abrir/fechar não
>   muda a aba.
> - [ ] Alvos ≥ 44 pt nos dois estados; leitor de tela acessa os 5 destinos
>   e o HAVOK.
> - [ ] Padding inferior igual nos dois estados; último item visível.
> - [ ] Sem oscilação com rolagem lenta/alternada.

## 10. Plano incremental (NavBar antiga mantida até o QA)

Interruptor `BldrNavBarVariant` (const/flag local) no dashboard alternando
`BldrNavBarV2` (atual) e `BldrNavBarV3` (nova); remover a antiga só após QA.

| Fase | Conteúdo | Testes |
|---|---|---|
| 1 | `BldrNavBarV3` com geometria 244/12/56, regra de 320 pt, fallback Flutter (blur + `#101010` + brilho de borda), ícones SVG atuais, HAVOK (emblema conforme Q1) | widget: 5 itens + HAVOK, tamanhos em 320/440, alvos ≥ 44; renders 320/440/320@1.3 |
| 2 | Seleção (ouro conforme Q2) + transição de cor; semântica | widget: selected, HAVOK não muda índice |
| 3 | Material iOS 26 com `ios_liquid_glass` (`LiquidGlassContainer` atrás das cápsulas), detecção `supportsNativeGlass`, fallback | aparelho iOS 26 + iOS < 26 + Android; UIScene; perf (Instruments) |
| 4 | Minimização: `BldrNavBarController`, `BldrNavScrollSource`, morph, toque expande, movimento reduzido, leitor de tela | unit do controlador (limiar, histerese, topo, velocidade); widget com listas aninhadas/horizontal/sheet |
| 5 | Marcar fontes e revisar padding por tela (Home, Treinos, Comunidade, Nutrição, Perfil) | renders do fim de cada lista nos 2 estados |
| 6 | Acessibilidade e contraste (VoiceOver/TalkBack, fundos claros) | QA físico |

**Riscos**
- `ios_liquid_glass` jovem (0.x, pouca adoção), platform views por controle,
  sem suporte documentado a UIScene; vidro nativo não aceita fade/clip →
  conflita com o morph da minimização (talvez morph só no fallback e troca
  com `LiquidGlassVisibility` no nativo).
- Parâmetros do Figma não reproduzíveis no material nativo.
- Contraste do ícone sobre fotos claras.
- Comunidade/Perfil com várias rolagens: exige marcar cada uma.

## Perguntas em aberto

| # | Pergunta |
|---|---|
| Q1 | ✅ **Decidido (2026-11-20): mascote novo** do frame 101:236 (substitui a pantera do doc v1.1 §2.3). Pendente: asset em alta (PNG 512 ou vetor). — **Emblema do HAVOK:** o frame oficial 101:236 usa uma imagem nova (mascote preto "havok_navbar_512_beta"), mas o doc v1.1 §2.3 exige o emblema original (pantera dourada vetorial). Qual vale? Se for o novo, preciso do asset em alta (PNG 512 ou vetor). |
| Q2 | ✅ **Decidido (2026-11-20):** só a cor dourada (com transição de cor), sem indicador. — **Seleção:** a "seleção antiga" é só o ícone dourado, sem indicador. O doc pede indicador que "se desloca". Mantém só a cor (com transição de cor) ou aprova um indicador novo (ex.: ponto 4 pt)? |
| Q3 | ✅ **Decidido (2026-11-20):** aprovado o círculo 56 × 56, ancorado à esquerda, HAVOK fixo. — **Minimizada:** aprova o círculo 56 × 56 com o ícone ativo, ancorado à esquerda e HAVOK fixo (proposta §5b)? Ou prefere desenhar no Figma? |
| Q4 | ✅ **Decidido (2026-11-20):** sim, não minimiza com VoiceOver/TalkBack ativo. — Com leitor de tela ativo, desligar a minimização (recomendado)? |
| Q5 | ✅ **Decidido (2026-11-20):** vidro neutro como no Figma, sem dourado. — Pílula: vidro neutro do Figma oficial (sem borda dourada) substitui o fundo dourado 16% atual? |
| Q6 | ✅ **Decidido (2026-11-20):** material nativo iOS 26 já na primeira entrega (fallback Flutter mantido). — Material nativo iOS 26 já na primeira entrega ou só o fallback Flutter até validar o pacote em aparelho? |
