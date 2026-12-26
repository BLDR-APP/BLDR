# Authentication V2 — Final Remediation & Stabilization (Rev. 1.1)

Data: 25/12/2026 · Baseline: `FINAL_TECHNICAL_REVIEW.md` (commit `30d892c`).
Nada foi aplicado em produção: sem migration, sem deploy, sem secrets, sem
alteração de Supabase Auth. Consultas remotas só `--read-only`, ao catálogo
e a contagens agregadas (sem dados pessoais).

## 1. Situação de cada achado da revisão anterior

| Achado | Tratamento | Estado |
|---|---|---|
| P1 username perdido fora do OTP | C1 implementado (metadado + listener + RPC/fallback) | **Corrigido no app** · RPC aguardando aplicação (opcional) |
| P2 Lembrar-me sem salvar/remover | C2 implementado | **Corrigido** |
| P3 revogação de Apple ID divergente | C3.1 (servidor) + C3.2 (app) | **Corrigido no código** · deploy da função pendente de autorização |
| P4 Apple vinculado sem revogação | C3.3 implementado | **Corrigido** |
| P5 `OtpType.signup` deprecated | C5 → `OtpType.email` | **Corrigido no código** · validar no QA físico |
| R ordem revogação × exclusão | C3.4 auditado + proposta (§7) | **Proposta** — exige autorização para tocar `delete-user-account` |
| R sem retentativa Apple | Documentado; orientação manual oficial na UI | **Mitigado** |
| R mensagem de falha do perfil | Substituída: aviso só em conflito/formato; falha transitória mantém o pedido | **Corrigido** |
| R consumo código × link | QA físico (BL-32) | **Aberto (QA)** |
| R reenvio invalida código anterior | QA físico (BL-32) | **Aberto (QA)** |
| R rate limit do e-mail embutido | R10 §SMTP | **Aberto (configuração externa)** |
| RecoveryGrant (C4) | R8 (§6): proteção de navegação; sem vulnerabilidade | **Fechado (sem alteração)** |
| BL-37 role | Auditoria (§5) | **Não explorável hoje** · contenção proposta |

## 2. Correções implementadas

- **C1 — Username** (`sign_up_screen.dart`, `pending_username_listener.dart`,
  `supabase_auth_datasource.dart`, `auth_repository_impl.dart`,
  `onboarding_flow.dart`, `main.dart`):
  - cadastro envia `requested_username` no metadado (opcional, normalizado);
  - `PendingUsernameListener` (raiz do app) aplica na sessão confirmada:
    cold start, login após link, outro aparelho, e logo após o onboarding
    criar o perfil (`recheck`);
  - servidor: RPC `claim_requested_username` (migration
    `20261225000044`, **não aplicada**; `security invoker`, lê o metadado do
    JWT, valida `^[a-z0-9._]{3,30}$`, `WHERE username IS NULL`, UNIQUE);
  - sem a RPC: fallback equivalente sob RLS + UNIQUE;
  - resultados: `applied`, `already_set` (preservado), `taken`/`invalid`
    (aviso, pedido descartado), `pending` (sem perfil ou falha: mantido);
  - idempotente; nunca sobrescreve username existente.
- **C2 — Lembrar-me** (`remembered_email_store.dart`, repositório, login,
  `AuthService.signOut` legado): salva o e-mail só após login por e-mail
  bem-sucedido; troca de conta sobrescreve; logout explícito e exclusão
  limpam; senha nunca é guardada (autofill nativo preservado); sessões
  intactas. **Mudança de comportamento:** antes, só quem marcava o checkbox
  tinha o e-mail salvo e não havia limpeza no logout.
- **C3.1 — Identidade Apple no servidor** (`_shared/apple_revoke.ts`,
  `apple-revoke-token/index.ts`): valida o `id_token` (RS256 via JWKS da
  Apple, `iss`, `aud`, `exp`) e compara `sub` com as identidades Apple da
  conta (lidas no servidor). Divergente/não verificável → não revoga (409).
  Logs só com o resultado.
- **C3.2 — Código Apple no app**: ligado ao UID; descartado em logout, troca
  de conta, falha de login, uso e 4 min.
- **C3.3 — Apple vinculado**: após a reautenticação normal, autorização
  Apple opcional só para revogar; pular não bloqueia; sem revogação →
  orientação manual (TN3194) após a exclusão. `DeleteAccount` devolve
  `AppleRevocationStatus`.
- **C5 — OTP**: `verifySignupOtp` usa `OtpType.email` (gotrue 2.16 do app
  já suporta; mesmo tipo usado na recuperação). Reenvio continua
  `resend(type: signup)` (tipo correto para reenvio, doc Dart).

## 3. Pendentes

- Deploy de `apple-revoke-token` (nova versão) — **autorização necessária**.
- Aplicar migration `20261225000044` (opcional; o fallback já funciona).
- BL-37: aplicar a contenção (`proposals/BL37_lock_user_profiles_role.sql`).
- C3.4 (§7) — autorização para alterar `delete-user-account`.
- BL-29 template, BL-30, BL-32 QA físico, BL-18, BL-19 secrets (após deploy).

## 4. Evidências

- Flutter completo: **965 testes passando**; auth: 88; settings: 72.
- Deno: **8/8** (`_shared/apple_revoke_test.ts`), incluindo identidade
  divergente, assinatura de outra chave, `iss`/`aud`/`exp`/`kid` inválidos,
  `id_token` ausente, replay (400) e falhas de rede.
- `dart analyze lib`: 0 erros, 863 issues (= baseline).
- Builds: ver relatório final da sessão.

## 5. BL-37 — resultado da auditoria (read-only)

Produção `vhxwujoymxkxyiognual`, usuário `supabase_read_only_user`:

| Item | Evidência |
|---|---|
| Trigger em `auth.users` | **Nenhum** |
| `handle_new_user` | **Não existe** em produção (só nos arquivos de migration antigos) |
| Criação de perfil | App: `onboarding_flow.dart:300` (`upsert`, sem `role`) → default `member` |
| `is_admin_from_auth` | Existe; usa só `raw_app_meta_data` (servidor); **nenhuma policy usa** |
| Policies que leem `user_profiles.role` | **Nenhuma** (todas as policies scaneadas) |
| Funções/views que leem `role` de `user_profiles` | **Nenhuma** |
| Edge Functions | Nenhuma lê `user_profiles.role` (só `role` de mensagens do HAVOK) |
| App | `UserProfile.role` só é parseado; nenhuma decisão de acesso |
| Portal profissional | Usa `bldr_club.professional_profiles.role`; RLS só com SELECT da própria linha → cliente não escreve |
| Grants | `authenticated`: UPDATE/INSERT inclusive na coluna `role`; policies permitem a própria linha |
| Dados | 173 perfis, todos `member`; 0 `role` em `user_metadata`; 0 admins em `app_metadata` |

**Conclusão:** não há elevação de privilégios explorável hoje — nenhum
privilégio deriva de `user_profiles.role`. O vetor do trigger não está ativo.
Existe, porém, um **problema de integridade (alto, latente)**: qualquer
usuário pode gravar o próprio `role` por UPDATE direto, e qualquer
consumidor futuro (Admin/CRM, policies) que confie nessa coluna herdaria a
falha. Não classificado como crítico por não haver consumidor.

**Contenção proposta:** trigger `user_profiles_lock_role`
(`proposals/BL37_lock_user_profiles_role.sql`) — ignora `role` vindo de
`anon`/`authenticated`; sem alterar dados nem policies; rollback incluído.
Regra adicional: nunca reaplicar as migrations `20250816004909` e
`20250817033341` (recriariam o trigger que lê `role` do metadado).

Observação relacionada (preservada, não alterada): a policy
**"Permitir Leitura CRM"** (`SELECT true` para `authenticated`) permite a
qualquer usuário logado ler todos os perfis. Mantida por instrução; já
registrada em BL-20.

## 6. R8 — Recuperação de senha interrompida

- A recuperação usa `signInWithOtp(shouldCreateUser: false)` +
  `verifyOTP(type: email)`: o código **é um login passwordless**. A sessão
  criada é uma sessão normal (mesmo UID, mesmas RLS, Dashboard, dados
  protegidos, onboarding pela regra de sempre, RevenueCat com o mesmo App
  User ID).
- `RecoveryGrant` só controla a navegação para a tela de nova senha; não é
  autorização de servidor (o servidor autoriza `updateUser(password)` por
  qualquer sessão válida, pois *Secure password change* está desligado).
- Logout encerra a sessão; reinício mantém a sessão (como qualquer login);
  troca de conta substitui a sessão; o grant não sobrevive a reinício.
- **Veredito: comportamento esperado do mecanismo passwordless, não
  vulnerabilidade.** Quem lê o código já poderia entrar por magic link (o
  projeto tem *Magic links and email OTP* habilitado). A diferença é de
  intenção (o usuário queria trocar a senha e pode desistir no meio).
- Sem alteração estrutural necessária. Recomendações (decisão do
  responsável): (a) ligar *Secure password change* — exige avaliar o fluxo
  de troca de senha existente; (b) opcional: lembrar o usuário de definir a
  nova senha se a recuperação foi interrompida.

## 7. C3.4 — Ordem da revogação e da exclusão (proposta)

| Cenário | Hoje | Efeito |
|---|---|---|
| Revoga OK, exclusão falha | Apple desautorizada; conta continua | Próximo login Apple pede consentimento de novo e volta para a MESMA conta (mesmo `sub`) — reversível |
| Exclusão OK, revogação falha | Não ocorre na ordem atual (revoga antes) | — |
| Apple indisponível | `apple_error`; exclusão segue; orientação manual | Direito de exclusão preservado |
| Código já usado (replay) | Apple → 400 `invalid_code` | Sem efeito colateral |
| Retentativa | Impossível sem guardar tokens (código de uso único, 5 min) | Orientação manual (TN3194) |
| Assinaturas | Revogação Apple não toca IAP/RevenueCat/Stripe | Avisos de assinatura da exclusão inalterados |

A ordem atual (revogar → excluir) é a que **nunca deixa uma conta excluída
com autorização Apple ativa sem aviso**; seu único efeito colateral é
reversível. A ordem inversa exigiria trocar o código **antes** de excluir e
guardar o `refresh_token` até o fim da exclusão.

**Proposta (para autorização):** mover a revogação para dentro de
`delete-user-account`, numa única chamada:
1. trocar o código e validar o `sub` (como hoje) **antes** de excluir,
   guardando o `refresh_token` só em memória da função;
2. excluir a conta;
3. só então revogar; se a revogação falhar, devolver
   `apple_revocation: manual` para o app mostrar a orientação.

Sem persistência nova de tokens, idempotente (repetir a chamada após falha
de exclusão usa um código novo da reautenticação), elimina o caso "revogou e
não excluiu". Toca `delete-user-account` (Stripe/RevenueCat não mudam) —
**exige autorização específica**.


## 8. Final Deployment & Closure (26/12/2026)

| Atividade | Ação | Evidência | Rollback | Parecer |
|---|---|---|---|---|
| `apple-revoke-token` (C3.1) | Deploy individual em `vhxwujoymxkxyiognual`, `verify_jwt = true` | "Deployed Functions"; sem token, GET, token inválido e anon sem usuário → **401**; Deno 8/8 | Redeploy do commit `d1ec23f` (versão anterior) | **GO** (operacional só após BL-19) |
| Migration `20261225000044` (C1) | Aplicada individualmente (`db query --yes -f`) | `claim_requested_username`: invoker, `search_path=public, pg_temp`; execute: authenticated sim, anon não; PGlite 5 testes | `drop function public.claim_requested_username();` | **GO** |
| Migration `20261226000045` (BL-37) | Aplicada individualmente | Trigger `user_profiles_lock_role` BEFORE INSERT OR UPDATE OF role; PGlite 3 testes (UPDATE/INSERT/UPSERT bloqueados; onboarding, perfil, service_role e postgres preservados) | `drop trigger if exists user_profiles_lock_role on public.user_profiles; drop function if exists public.user_profiles_lock_role();` | **GO** |
| BL-38 (C3.4) | Não implementado; `delete-user-account` intacto | — | — | **Adiado** (jan/2027 com BL-19) |

- Dados reais: snapshot antes = depois (173 perfis `member`, 2 usernames).
  Nenhuma conta criada, alterada ou excluída; nenhuma revogação real.
- Secrets, Supabase Auth, SMTP, templates e rate limits: **inalterados**.
- Testes isolados: `supabase/tests/auth_v2_migrations_test.ts` (PGlite,
  esquema/grants/policies de produção reproduzidos; 9/9).
- Concorrência (044): o `UPDATE … WHERE username IS NULL` trava a linha; a
  segunda chamada simultânea reavalia o WHERE e devolve `already_set`;
  disputa entre contas pelo mesmo nome cai no UNIQUE → `taken`.
- Compatibilidade: builds antigos não chamam a RPC; o trigger só ignora
  `role` vindo de clientes (nenhuma versão do app envia `role`).
- Não testado em produção: resposta `503 not_configured` com sessão real
  (exige conta autenticada; coberto pela ordem do código e pelo QA BL-32).
