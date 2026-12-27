# Onboarding V2

Figma: arquivo `mkRHTqXTGtkkmrhiTD2ZQz`, página `0:1` (Onboarding • Baldur).
Frames: 2:80 (01) · 2:141 · 2:235 · 2:341 · 2:431 · 2:529 · 3:11 · 3:107 ·
3:207 · 3:281 (10) · 3:323 (11) · nota 3:408 (Paywall → Home).

## Onde está

| Camada | Arquivo |
|---|---|
| Regras puras (unidades, alvo, ritmo, prazo, foco muscular, lesões, nutrição) | `lib/features/onboarding/domain/onboarding_v2_rules.dart` |
| Persistência | `CompleteOnboarding` → `OnboardingRepository.completeOnboarding` (grava `onboarding_data`, `onboarding_completed`, `target_weight_kg`) |
| Etapas 01–09 | `lib/shared/presentation/onboarding_flow/onboarding_flow.dart` (`OnboardingV2Answers.toPayload`) |
| Etapas 10–11 + Paywall → Home | `lib/shared/presentation/onboarding_completion_screen.dart` |
| Componentes | `lib/design_system/bldr_onboarding_v2_components.dart`; tokens `BldrOnboardingColorsV2` |
| Textos | chaves `onb2_*` (pt/en/it) |

## Contrato (inalterado)

- `onboarding_data` mantém as chaves e os valores canônicos em português do
  onboarding legado (`main_goal`, `goal_pace`, `experience_level`,
  `workout_environment`, `injuries`, `muscle_focus`…). O `gerar-plano-havok`
  e o `_sanitize` do repositório não mudaram.
- Novas chaves (só aditivas): `preferred_units`, `target_weight`,
  `muscle_focus_all`. Peso/altura sempre em kg/cm, qualquer que seja a
  unidade exibida.
- "Todos os músculos" = `muscle_focus: []` (o backend já trata vazio como
  equilibrado). "Outro" em lesões entra só com texto.
- Manter o peso: sem etapa 04, `goal_pace: ''`, sem `target_weight`.

## Fluxo

1. Etapa 09 → `CompleteOnboarding` (conclusão gravada **antes** do plano e do
   Paywall; fechar o app depois não reinicia o onboarding). O antigo resumo
   (passo 9) foi removido.
2. Etapa 10: checklist de 4 passos enquanto o `GenerateOnboardingPlan` roda
   (limite 60 s). Falha → tela de erro com "TENTAR NOVAMENTE" e "Continuar
   sem plano".
3. Etapa 11: metas do plano (fallback nas calculadas), banner atual → alvo
   com prazo, treino de hoje/próximo, semana A/B/C/Off (toque abre os
   exercícios), regenerar até 2×.
4. COMEÇAR AGORA: `GetPlanOverview.hasClubAccess` (6 s) → Home direto; caso
   contrário `ClubPaywallSheet` com "Continuar no plano grátis". Qualquer
   fechamento (grátis, X, arrastar, voltar) → `AppRoutes.dashboard`. Falha
   na checagem → mostra o Paywall (ele revalida a elegibilidade, BL-25).

## Desvios conscientes

| Item | Decisão |
|---|---|
| Etapa 07 "Outdoors" (pedido) | O frame 3:11 traz "Apenas Peso Corporal" — mockup vence; valor canônico já aceito pelo backend. |
| Período preferido de treino (pedido na etapa 06) | Não existe no frame 2:529 nem no contrato do `gerar-plano-havok`. Não implementado — ver BL-48. |
| Paywall V2 | Não está na `main`; usado o `ClubPaywallSheet` com o novo `continueFreeLabel`. |
| Peso alvo 54 pt e número 22 pt | Escala v2: 32 e 24 (máximo/degrau mais próximo). |
| Fontes Manrope/Inter do mockup | Família única do app (`BldrTextV2.family`). |
| Ritmo de ganho | Frame só mostra perda (0,3/0,6/0,9 kg/sem); ganho usa 0,2/0,3/0,4. |
| "Run" na semana (mockup) | A semana mostra letras dos treinos do plano e "Off"; esportes não vêm do plano. |
| Mascote | `assets/images/havok_v2/havok_mascot.png` (asset oficial já exportado). |

## Testes

`test/features/onboarding/onboarding_v2_rules_test.dart`,
`onboarding_flow_v2_test.dart` (etapa 04 condicional, sem overflow em
320 px/1,3× e 440 px), `onboarding_completion_screen_test.dart` (retry,
CLUB → Home, Paywall → Home, falha na checagem).

## QA físico pendente

Fluxo completo no iPhone (kg e lb), Paywall real (X, arrastar, grátis,
compra), Home mostrando o "Peso alvo" logo após o onboarding.
