# Splash & Loading V2 — "Final · Encaixe + Reflexo"

Figma: `NFtKGYJNapymPMDA2ZgN1e`, página "Splash & Loading • Baldur" (`23:2`),
frames `44:182 → 44:188 → 44:194 → 44:200 → 44:243`.

## Fluxo

| Fase | Frame | Duração / curva | O que acontece |
|---|---|---|---|
| Nativa | — | até o 1º frame Flutter | #080808 + monograma no estado da fase 1 (PNG 4x) |
| 1 | 44:182 | — | BL (−22, −16) e DR (+22, +16) a 25%; aura 180 px · 0 |
| 2 | 44:188 | 340 ms `easeOutBack` | encaixe em 86 × 111; aura 240 px · 0,28 |
| 3 | 44:194 | 440 ms `easeInOut` | feixe metálico de 42 px a 28°, mascarado no BL/DR; aura 310 px · 0,55 |
| 4 | 44:200/243 | 180 ms `easeOut` | fade-out; por baixo, skeleton da Home (se carregando) ou a Home |

- Bootstrap (`AppLoader._initialize`) corre em paralelo. Se ainda não terminou
  ao fim do reflexo e há sessão salva, o skeleton aparece na hora.
- `SplashScreen` (resolução de destino) mantém o skeleton quando a splash já
  o revelou (`BldrSplashHandoff`), ou o mostra após 150 ms. Troca para o
  destino com fade de 300 ms. Navegação e auth inalteradas.
- Movimento reduzido: sem deslocamento e sem reflexo, apenas fade.
- Só transform, opacity e shader; nada bloqueia a thread de UI.

## Arquivos

- `lib/shared/presentation/splash_screen/bldr_animated_splash.dart`
- `lib/shared/presentation/splash_screen/bldr_home_skeleton.dart`
- `assets/images/splash/bldr_monogram_{bl,dr}.svg`: vetores exatos do
  "Logo Mask" do Figma, mesmo viewBox 86 × 111 (encaixe por sobreposição).
- `assets/images/splash/bldr_native_splash*.png`: gerados dos SVGs (4x).
  Após alterar: `dart run flutter_native_splash:create`, depois reaplicar o
  fundo #080808 da view no `LaunchScreen.storyboard` (o gerador põe branco).
- Tokens: `BldrSplashColorsV2` em `lib/theme/bldr_tokens.dart`.
- Removidos: `startup_video_splash.dart` e `assets/videos/bldr_splash.mp4`.

## Desvios

- Skeleton: as barras douradas do mockup usam o osso padrão do Redacted
  Loading (`redactedBone`), porque os tokens do Redacted são fixos. Cards,
  bordas e layout seguem o 44:200.
- Feixe: termina na posição do frame 44:194 e some com o fade (como no
  protótipo).
- `video_player` ficou sem uso no app; mantido no `pubspec` (remoção separada).
