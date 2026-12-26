# Card Garmin na Home — especificação para aprovação visual (HOLD R4.5)

Status: **aguarda aprovação no Figma**. Enquanto não for aprovado, `garminHomeCardEnabled = false` e a Home de produção continua idêntica à de antes.

O componente atual, `BldrGarminCard` (usado só no showcase), tem o mesmo tamanho do card WHOOP e três métricas: Body Battery, FC de repouso e Sleep. A posição na pilha segue o carrossel: depois do WHOOP e antes do "Conectar".

## Estados que precisam de frame

| Estado (`GarminHomeState`) | Quando | Conteúdo proposto |
|---|---|---|
| `awaitingFirstSync` | conectado, sem PUSH | métricas "--" e texto "Aguardando a primeira sincronização da Garmin" |
| `active` | último dado há 48 h ou menos | métricas reais e rodapé "Garmin [modelo] · atualizado às HH:mm" (de `lastDataAt`) |
| `stale` | último dado há mais de 48 h | últimas métricas e "Última sincronização: dd/MM" |
| `reauthRequired` | refresh recusado | "Reconecte sua conta Garmin Connect™", com CTA para Configurações |
| `permissionsMissing` | sem ACTIVITY/HEALTH_EXPORT | "Ative o compartilhamento no Garmin Connect" |

## Mudanças pendentes de aprovação no `BldrGarminCard`

1. **Remover o rodapé fixo** `garmin_footer` ("Dados da Garmin · atualizados hoje"). Hoje ele é um timestamp fictício, e precisa passar a ser derivado de `lastDataAt`.
2. **Atribuição D09:** "Garmin [deviceName]" quando o modelo for conhecido, ou só "Garmin" quando não for.
3. **Garmin Tag** (asset oficial intacto, proporção 2,910): exibir só quando houver dado Garmin na tela. Em `awaitingFirstSync`, mostrar o nome "Garmin Connect™" sem o Tag.

## Configurações (branding, também pendente)

- A conexão deve aparecer como "Garmin Connect™" com o tile oficial do D09, no lugar de "Garmin" com o SVG atual. Os textos vão para os `.arb`.
- Nenhuma dessas mudanças foi aplicada.
