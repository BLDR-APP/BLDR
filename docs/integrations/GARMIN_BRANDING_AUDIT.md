# Garmin — UI, estados e marca (G5)

Read-only, 2026-12-26. Fonte: D09 *Garmin Developer API Brand Guidelines*
(V 6.30.2025, pacote "GCDP Branding Assets_v2": guia em PDF, Garmin Tag
preto/branco em PNG/JPG/AI/EPS, ícone e badges do Garmin Connect).
As regras do WHOOP não se aplicam aqui.

## Requisitos do D09

| Id | Requisito | Tipo |
|---|---|---|
| B1 | Ao autenticar/apresentar a conexão com app oficial: **nome completo e tile** ("Garmin Connect™"), sem abreviar/estilizar | obrigatório |
| B2 | Telas principais (dashboards, cards, feeds): atribuição **"Garmin [modelo]"** logo abaixo/ao lado do título, acima da dobra, sempre junto do dado; nunca em tooltip/rodapé/expansível. Sem modelo → "Garmin" | obrigatório |
| B3 | Telas secundárias (detalhes, relatórios, configurações, histórico): mesma atribuição (global no cabeçalho ou por item) | obrigatório |
| B4 | Exportação/compartilhamento (CSV, PDF, API, webhook): atribuição junto do dado | obrigatório |
| B5 | Dados combinados/derivados (analytics, algoritmos, **IA**): citar Garmin como fonte distinta/contribuinte; não implicar endosso | obrigatório |
| B6 | Imagens/redes sociais: "Garmin [modelo]" visível em cada imagem | obrigatório |
| B7 | Garmin Tag: não alterar nem animar; não usar em avatares/badges/imagens sem dado Garmin | obrigatório |
| B8 | Garmin pode revisar; não conformidade → suspensão do acesso | aviso |

## Situação atual

| Superfície | Achado | Status |
|---|---|---|
| `BldrGarminCard` (Home, ainda não ligado) | Garmin Tag branco = arquivo oficial *high-res* (idêntico byte a byte), proporção 2,910 preservada, sem `colorBlendMode` | COMPLIANT (B7) |
| `BldrGarminCard` | Sem "Garmin [modelo]"; o `deviceName` não é persistido | NON-COMPLIANT (B2) quando houver dado |
| `BldrGarminCard` | Rodapé fixo "Dados da Garmin · atualizados hoje" (`garmin_footer`) — afirma atualização que pode não ter ocorrido | NON-COMPLIANT (G5.2: timestamp fictício) |
| `BldrGarminCard` | Métricas Body Battery / FC repouso / sono — Health API, **não recebidas**; com null mostra "--" (não zero) | PARTIALLY: correto não inventar, mas o card inteiro depende de dados inexistentes |
| `BldrGarminCard` com Tag sem dados | B7 proíbe o Tag "onde não há dado Garmin" | RISCO: card "conectado sem dados" não pode exibir o Tag como selo de dado; usar o nome em texto |
| Configurações (`WearableManagementScreen`, ícone `assets/images/v2/icons/wearable_garmin.svg`, nome "Garmin") | Conexão apresentada como "Garmin", não "Garmin Connect™"; origem do SVG não comprovada como asset oficial | NON-COMPLIANT (B1) / NOT VERIFIED (ícone) |
| Comunidade (`community_v2_format.dart` → "GARMIN") | Rótulo de fonte em atividades; hoje sem atividades Garmin | NOT APPLICABLE até haver dados; quando houver: "Garmin [modelo]" (B2/B6) |
| HAVOK | Lê só atividades `provider = 'whoop'` (`gerar-resposta-havok` l. 266–273); não usa Garmin | NOT APPLICABLE hoje; B5 obrigatório antes de usar |
| Share Engine / exportações | sem dados Garmin hoje | NOT APPLICABLE; B4/B6 obrigatórios depois |

## Modelo de estados (G5.2)

Existentes em `WearableConnectionState`: `setupPending`, `disconnected`,
`connected`, `partialPermissions`, `reauthRequired`, `error`, `comingSoon`,
`unavailable`. Faltam, para a Home: **aguardando primeira sincronização**
(conectado, nenhum PUSH) e **dados desatualizados**; dependem de
`last_push_at` no backend. "Sincronizando" não se aplica à Garmin (PUSH; o
app não dispara sincronização). Não criar sucesso artificial.

## Proposta (não implementada)

- Card Garmin "conectado, aguardando a primeira sincronização": nome
  "Garmin" em texto, explicação curta, sem métricas, sem Tag de dado, sem
  horário.
- Com dados: cabeçalho "Garmin [deviceName]" (ou "Garmin"), métricas que o
  BLDR de fato recebe, horário real do último PUSH.
- Configurações: "Garmin Connect™" na conexão (B1) e o ícone oficial do
  pacote D09 (`Garmin_Connect_app_1024x1024-02.png`), sem recolorir.
- Mockup 57:383 contém métricas de Health API: decidir no Figma (regra 5 do
  CLAUDE.md — mockup que exige funcionalidade inexistente → aprovação).
- Design System e BL-40 preservados: sem spinners de conteúdo; divider só
  `BldrOfficialDivider`; cards WHOOP e "Conecte outro dispositivo" intactos.
