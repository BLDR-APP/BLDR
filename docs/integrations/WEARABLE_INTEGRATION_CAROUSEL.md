# Seção de wearables da Home — arquitetura independente de fornecedor

> Garmin Rev 2.1, R4 (26/12/2026). A UI é a mesma de antes, pixel a pixel.
> O que mudou foi como os cards são escolhidos.

## Componentes

| Peça | Arquivo | Papel |
|---|---|---|
| `HomeWearableSection` | `lib/shared/presentation/dashboard/wearables/home_wearable_section.dart` | Seção da Home (aba 0). Substitui o `WhoopDashboardWidget`, com a lógica do WHOOP copiada sem mudança. |
| `HomeWearableProvider` | `…/wearables/home_wearable_registry.dart` | Contrato de cada fornecedor: `id`, `peekConnected()`, `loadConnected()` e `buildCard()`. |
| `HomeWearableRegistry` | mesmo arquivo | Lista ordenada dos fornecedores extras. Descarta ids repetidos e o id `whoop`. Fica no `injection.dart`. |
| `GarminHomeProvider` | `…/wearables/garmin_home_provider.dart` | Fornecedor Garmin. Usa `GetGarminStatus`, a mesma fonte da tela de Configurações. Está desligado por `garminHomeCardEnabled = false` (HOLD R4.5). |
| `resolveGarminHomeState` | `lib/features/integrations/domain/home/garmin_home_state.dart` | Estados do card: hidden, awaitingFirstSync, active, stale, reauthRequired e permissionsMissing. |

## Regras de composição (decisões)

1. **O WHOOP é o primeiro card.** Fica embutido na seção, com a mesma posição, o mesmo snapshot (`home/whoop`), o mesmo throttle de 30 min e a mesma sincronização. Não virou um "provider" para não alterar a lógica nem o visual.
2. **Os fornecedores extras vêm em seguida**, na ordem do registro, sem ordenar por dado. A ordem é determinística.
3. **"Conecte outro dispositivo" é sempre o último card.** `hasConnectedDevice` fica verdadeiro quando o WHOOP ou qualquer fornecedor extra está conectado.
4. **Um card só aparece quando a conexão existe.** Ter métricas não é requisito. Fornecedores sem card implementado, como o Apple Health, não entram no registro e não aparecem na Home; eles continuam só em Configurações.
5. **Falhas ficam isoladas.** Cada `loadConnected()` roda separado, com timeout de 15 s. Se der erro ou estourar o tempo, vale o último estado conhecido, ou "não mostrar" quando não houver nenhum. O WHOOP e os outros fornecedores não são afetados.
6. **Sem polling.** Cada fornecedor faz uma leitura ao abrir a Home. Na revisita, `peekConnected()` usa o snapshot do `SwrCache`, que já é separado por usuário (`bindAuth`) e é limpo no logout.
7. **Invalidação.** Ao conectar ou desconectar em Configurações, `wearable_presentation._invalidate()` apaga `integrations/wearables`, `home/whoop` e `home/wearable/garmin`.
8. **Enquanto o WHOOP não é verificado, a seção fica oculta.** Esse é o comportamento de antes (`WhoopCardState.unknown` resulta em `SizedBox.shrink`).

## Novo fornecedor

1. Implementar `HomeWearableProvider` em `lib/shared/presentation/dashboard/wearables/`. Os dados entram por use case.
2. Registrar o fornecedor no `HomeWearableRegistry` do `injection.dart`, atrás de uma flag, até o visual ser aprovado.
3. Escrever um teste no padrão de `test/shared/dashboard/home_wearable_section_test.dart`. Esse arquivo usa fornecedores sintéticos, que existem só em teste.

## Evidência

- `test/shared/dashboard/wearable_section_golden_test.dart`: 8 goldens gerados com o widget ANTERIOR (commit `8b77ec8`) passam com o novo. Os casos são: nenhum wearable e WHOOP; larguras 440 e 320; `textScaler` 1,3; PT, EN e IT; WHOOP indisponível.
- `test/shared/dashboard/home_wearable_section_test.dart`: cenários A–J, mais carregamento único, ausência de registro e flag de produção desligada.
