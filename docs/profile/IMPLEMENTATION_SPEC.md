# Profile & Settings V2: especificação implementada (Rodada 1)

Fonte visual: Figma (HUB `158:123`, Editar `158:124`, Configurações `158:125`,
Idioma `158:126`, Notificações `158:127`, Metas `158:132/133/134`).

## Camadas

```
lib/features/profile/
  domain/entities/        profile_hub.dart, notification_preferences.dart
  domain/repositories/    profile_hub_repository.dart, notification_preferences_repository.dart
  domain/usecases/        profile_hub_usecases.dart, notification_preferences_usecases.dart
  data/datasources/       supabase_profile_hub_datasource.dart, notification_preferences_datasources.dart
  data/repositories/      *_impl.dart (Failure pt-BR)
  presentation/hub_v2/    HUB, seguidores, compartilhamento, Editar Perfil
  presentation/settings_v2/ Configurações, Integrações, sheets
  presentation/goals_screen.dart  (Metas v2)
  profile_di.dart         registerProfileV2 (chamado em injection.dart)
```

As telas não acessam o Supabase: tudo passa por `getIt<UseCase>()`.

## Decisões aprovadas

- **Bio de 160** (não 120 como no mockup), igual ao check da migration 035.
- **6 categorias de notificação operacionais.**
- O controle geral é `user_profiles.notifications_enabled`. Desligado, ele
  suspende as notificações opcionais **sem apagar** as categorias.
- Fail-open: sem a tabela de preferências, nada é bloqueado.

## Componentes do design system

- `lib/design_system/bldr_profile_v2_components.dart`: botões de ícone 44pt,
  chips, cards, sparkline, barra de XP, badge, `BldrSwitchV2`,
  `BldrSettingsRowV2`, `BldrTextFieldV2`.
- `BldrV2Sheet`: subtitle sem eyebrow agora renderiza com título à esquerda.
- Tokens: `BldrProfileColorsV2`, `BldrProfileTextV2`, `BldrProfileV2` em
  `bldr_tokens.dart` (degraus 11–32 de `BldrTextV2`).

## Carregamento

- HUB: `SwrStateMixin`, chaves `profile/<seção>/<uid>`. Clube e assinatura são
  `realtime` com `force`.
- Configurações: plano por SWR `realtime` + `force`.
- Notificações e Metas: leitura direta a cada abertura (estado operacional e
  formulário). Metas usa `BldrRedacted` no lugar do spinner antigo.

## Fora do escopo (Rodada 2)

- P5 Integrações completas.
- P7 Plano e exclusão (reautenticação, Apple revoke, RevenueCat, Storage).
- P8 QA.
- Restyle completo de Privacidade.
- Login/Cadastro e Esportes.


## Estabilização (rev. 2.0)

Escopo executado: revalidação, correções de infraestrutura (040/041/Edge
Functions), notificações, melhor streak, Privacidade V2, Divider oficial,
especificação do Profile Link e auditorias Apple Health e RevenueCat. Fora do
escopo: P5, P7, P8, Login/Cadastro, Esportes, Feedback. Ver
`STABILIZATION_R1.md`.
