# RevenueCat × Stripe — preservação, transição e BL-25

Estado em 25/12/2026 (Native Completion): **sem mudanças na lógica de
pagamentos desde a Rev. 1.1**; corte no servidor segue em HOLD (BL-28);
Portal Profissional não alterado.

## Decisões oficiais de produto

1. **RevenueCat** é a plataforma oficial de gerenciamento de todas as novas
   assinaturas do BLDR (iOS e Android, cobrança pelas lojas).
2. **Stripe** permanece exclusivamente como infraestrutura legada para quem
   já assina por esse canal.
3. A remoção de novas aquisições pelo Stripe não pode prejudicar assinantes
   existentes.

## 1. RevenueCat — verificação de preservação (read-only)

Base: `270d0cd` (03/09/2026, último commit antes do rebranding) × `HEAD`.

| Área | Mudou? | Commit | Antes → depois | Classe | Regressão |
|---|---|---|---|---|---|
| Init do SDK, config, chaves (`revenue_cat_sdk_gateway`, `revenue_cat_config`, `main.dart` defines) | Não | — | — | — | — |
| `identify`/`Purchases.logIn`, `logOut`, App User ID, checagem de identidade | Não | — | — | — | — |
| Offerings, packages, produtos, compra (`purchasePackage`) | Não | — | — | — | — |
| `_mapCustomerInfo` | Sim | `2e32a13` | `hasClubAccess = active.containsKey('bldr_club')` → mesmo cálculo (`active['bldr_club'] != null`) + campos só de leitura (`expirationDate`, `willRenew`, `isTrial`, `billingIssueDetectedAt`, `store`, `productIdentifier`, `managementUrl`) | Nova leitura, sem regra | Nula: o booleano de acesso é idêntico; os campos novos são opcionais e só a tela Plano os lê |
| `ResolveClubAccess` | Não | — | — | — | — |
| Paywall (`club_paywall_sheet`), `checkout_screen` | Não (até esta etapa) | — | — | — | — |
| Restaurar compras | Não no serviço; novo use case `RestoreClubPurchases` | `2e32a13` | — → chama `restorePurchases()` existente | Nova camada de apresentação | Nula |
| Webhooks (`revenuecat-webhook`, `stripe-webhook`, `apple-notifications`), `verify-apple-receipt`, `apple-revenuecat-migration` | Não | — | — | — | — |
| Persistência / renovação / cancelamento (servidor) | Não | — | — | — | — |
| `GetPlanOverview` + `resolvePlanOverview` | Novo | `2e32a13` | — → lê legado + RC + `ResolveClubAccess` e **nunca contradiz** o acesso canônico | Nova camada de domínio, só leitura | Baixa: não grava nada; só é usado pela tela Plano e pelo BL-25 |
| DI | Acréscimos | `2e32a13` | registros novos; nenhum registro existente alterado | — | Nula |
| `payment_form_widget` | Visual | `eaf1c78` | decoração do campo (camada única) | Visual | Nula |
| Gating Free/CLUB | Novo consumidor de leitura | `58c4239` | `ResolveClubAccess` passou a ser lido também pela Minha Semana | Consumidor novo, regra intocada | Nula |

**Conclusão:** nenhuma regra operacional do RevenueCat mudou no rebranding.
A única alteração no serviço é de leitura e mantém o mesmo cálculo de acesso.

## 2. Stripe — pontos de aquisição

| Ponto | Onde | Estado com `REVENUECAT_BILLING_ENABLED=true` (release) |
|---|---|---|
| Paywall CLUB | `club_paywall_sheet.dart` | **Só RevenueCat**; se as offerings falharem mostra "tente mais tarde" e **não** cai no Stripe |
| Rota `/checkout-screen` (Treinos, Treino ativo, Nutrição, Músculos, Configurações/Perfil legados) | `checkout_screen.dart` | Abre o paywall RevenueCat e fecha; formulário Stripe inalcançável |
| Stripe no app com flag desligada | paywall/checkout (Android: Stripe; iOS: `in_app_purchase` direto) | Só em builds com a flag `false` (ex.: `dart_defines.example.json`) |
| Edge Functions `create-subscription`, `create-subscription-payment-intent`, `validate-coupon` | servidor | **Ativas**: atendem builds antigos publicados antes do RevenueCat |
| Portal Profissional | `professional_paywall_screen.dart` (Stripe Checkout no navegador) | Produto diferente (plano profissional), fora da decisão do BLDR CLUB → decisão do responsável |
| Links externos / site | — | Não versionados neste repositório |

**Gerenciamento legado preservado (não é aquisição):** `stripe-webhook`
(renovações, falhas, cancelamentos), registro `user_subscriptions`,
`ResolveClubAccess`, instruções de cancelamento na tela Plano, aviso de
assinatura na exclusão de conta.

### Corte — o que foi feito e o que não foi

- **No app (builds com RevenueCat): o corte já está em vigor.** Desde
  `48176c8`/`de46ffd` o release usa só RevenueCat; esta etapa confirmou que
  não há caminho para o Stripe com a flag ligada. Nada foi desligado.
- **No servidor: NÃO cortado (HOLD, BL-28).** Desligar `create-subscription`
  interromperia a aquisição em builds antigos cujo único canal é o Stripe,
  e o substituto (RevenueCat) não existe nesses builds. Pré-condições:
  1. RevenueCat validado em iOS **e** Android (BL-11: produtos, offerings,
     entitlement `bldr_club`, restauração, webhook).
  2. Medir quantos usuários ainda abrem builds antigos.
  3. Subir `minimum_version` (`app-version`) para forçar atualização.
  4. Só então fazer `create-subscription` responder 410 para **novas**
     assinaturas, mantendo `stripe-webhook` e o gerenciamento intactos.
  - **Rollback:** redeploy da versão atual da função (sem mudança de dados).
  - **Afetados se feito antes:** usuários Free em builds antigos (perdem o
    único meio de assinar). Assinantes legados: nenhum impacto.
- **Importação de clientes no RevenueCat** não transfere a cobrança: a
  cobrança Stripe continua no Stripe até cancelamento/expiração.

## 3. BL-25 — prevenção de assinatura duplicada

- `CheckClubPurchaseEligibility` (domínio) reaproveita `GetPlanOverview` →
  `PlanOverview.hasClubAccess` (legado Stripe + entitlement RC +
  `ResolveClubAccess`). Nenhuma regra do RevenueCat foi alterada.
- O paywall consulta a elegibilidade **antes de qualquer compra** (RC,
  Apple legado ou Stripe legado) — não depende de esconder botão.
- Bloqueia: ativa, teste, cancelada ainda vigente, problema de cobrança, em
  qualquer canal; acesso canônico sem registro (cortesia).
- Libera: Free, expirada, Stripe encerrado de fato (fim do período).
- Falha na consulta → não compra (fail-closed) e pede nova tentativa.
- **Restaurar compras nunca passa pela proteção.**
- Limite: a App Store/Play não permitem bloquear uma compra iniciada fora do
  app (ex.: Ajustes do iOS). Proteção server-side no `create-subscription`
  contra quem já tem entitlement RC fica junto do BL-28.

Testes: `test/features/subscription/purchase_eligibility_test.dart`.
