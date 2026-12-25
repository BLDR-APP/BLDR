# RevenueCat, Stripe legado e exclusão de conta (P7)

Atualizado em 25/12/2026 (Native Completion). Complementa `docs/profile/STABILIZATION_R1.md` §6–7.
Auditoria, pontos de aquisição, BL-25 e plano de corte: `REVENUECAT_STRIPE_TRANSITION.md`.

## Decisão oficial de produto

RevenueCat para **todas as novas** assinaturas (iOS e Android). Stripe só
legado: acesso, cobranças, renovações, webhooks (`stripe-webhook`) e
gerenciamento **preservados**. Importar assinaturas Stripe no RevenueCat
**não** transfere a cobrança — o Stripe continua cobrando.

## Estado atual no código

| Tema | Estado |
|---|---|
| Identidade RC | `configure`/`logIn` com o uid do Supabase; sem `logOut` (evita usuário anônimo) |
| Logout BLDR | `SignOut` + limpeza do `SwrCache` + volta ao login |
| Plano e assinatura | Tela 158:135: `GetPlanOverview` (Stripe legado + RevenueCat + `ResolveClubAccess`), SWR `settings/plan_overview` |
| Assinatura duplicada (BL-25) | `CheckClubPurchaseEligibility` antes de qualquer compra no paywall; restaurar nunca bloqueado |
| Aquisição Stripe no app | **Inalcançável** com `REVENUECAT_BILLING_ENABLED=true` (release): paywall e `/checkout-screen` usam só RevenueCat |
| Aquisição Stripe no servidor | `create-subscription`/`create-subscription-payment-intent` **ativas** para builds antigos — corte em HOLD (BL-28) |
| Portal Profissional | Stripe Checkout próprio — fora desta política, não alterado |
| Webhooks | `revenuecat-webhook`, `stripe-webhook`, `apple-notifications`, `verify-apple-receipt` — inalterados |

## Checklist externo (responsável)

- [ ] App Store Connect: produtos/assinaturas e grupo; sandbox tester.
- [ ] Play Console: produtos/assinaturas; licença de teste.
- [ ] RC Dashboard: entitlement do Club, offerings, webhook ativo
      (`REVENUECAT_WEBHOOK_AUTH`), integração Stripe só leitura.
- [ ] Sandbox: compra, restauração, renovação, expiração em ambas as lojas.
- [ ] Usuário com Stripe ativo é bloqueado ao tentar comprar pela loja (BL-25, já implementado — validar em sandbox).
- [ ] Só então: autorização comercial e operacional para o corte no servidor (BL-28).

## Exclusão de conta (implementado)

Fluxo: confirmação (frame `158:137`) com aviso pelo canal real → reautenticação
pelo provedor do login (senha; Apple; Google — conta diferente é recusada e a
sessão encerrada) → `delete-user-account`:

1. valida o usuário (`auth.getUser`);
2. lê `amr` (último login ≤ 600 s). **Exigência ligada só com
   `ACCOUNT_DELETE_REQUIRE_REAUTH=true`** — ligar depois que o build com a P7
   estiver nas lojas, para não impedir a exclusão nos apps antigos (BL-18);
3. revoga a Garmin (`DELETE user/registration`);
4. Stripe legado ativo/trial: cancela a assinatura e remove o customer
   (comportamento anterior preservado);
5. App Store / Google Play: não cancelável pelo servidor — o app avisa antes;
   a assinatura ativa não bloqueia a exclusão;
6. `auth.admin.deleteUser` (cascatas).

Pendente (BL-19, bloqueado): revogação do Sign in with Apple
(`POST https://appleid.apple.com/auth/revoke`) exige a chave SIWA (.p8, Team
ID, Key ID — credenciais externas) e o refresh token da Apple, que hoje não é
guardado no login. Entra na frente Login/Cadastro.

Teste: só com fakes (`test/features/profile/account_deletion_test.dart`,
`settings_v2_test.dart`). Nenhuma conta real excluída.

## Tela Plano e assinatura (rev. 1.1, 25/12/2026)

Implementada (158:135). Estados reais: Free, ativo, teste, cancelado ainda
vigente, expirado, problema de cobrança; carregamento (Redacted) e erro.
Datas e período só quando informados (RevenueCat não informa o período do
plano → "—"). Ações: Assinar (paywall RevenueCat existente), Gerenciar
(loja → página de assinaturas; Stripe → instruções anteriores), Restaurar
compras (RevenueCat).


## Histórico

- P7/rev. 1.1 (tela Plano): checkout Stripe para novos ainda era tratado
  como ativo e o BL-25 aguardava decisão.
- Rev. 1.1 (assinaturas): confirmado que a aquisição Stripe já era
  inalcançável no app com RevenueCat; BL-25 implementado; corte no servidor
  em HOLD.
- Native Completion: nenhuma mudança na lógica de pagamentos.
