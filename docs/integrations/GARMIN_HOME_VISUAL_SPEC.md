# Card Garmin na Home — especificação para aprovação visual (HOLD R4.5)

Status (Rev 2.5, 26/12/2026): **implementado** sobre o design já definido (`BldrGarminCard`, 57:383), sem novo conceito visual. Itens 1–3 abaixo aplicados: rodapé derivado de `lastDataAt`, Garmin Tag só com dado na tela (senão "Garmin Connect™"), "HOJE" só com dado de hoje, métricas "--" com permissão revogada/reauth, Redacted no carregamento, toque abre a tela universal. Ligado por `--dart-define=GARMIN_HOME_CARD=true` (QA); público após o aviso de 30 dias (FRM-0952 §6.6, `GARMIN_PARTNER_COMMUNICATIONS.md`). Capturas: `garmin_rev25_shots/`.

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
