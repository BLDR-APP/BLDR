# Authentication V2 — Final Technical Review (Rev. 1.0)

> **Status (25/12/2026):** achados tratados em `FINAL_REMEDIATION.md`.
> Correção: a afirmação sobre `handle_new_user` vale só para os arquivos de
> migration — em produção a função e o trigger não existem (ver §5 de lá).

Data: 25/12/2026 · Revisão **read-only** do código operacional e da
infraestrutura (nenhuma alteração de código, Supabase, secrets ou deploy).
Baseline: commits `92a0821`, `d1ec23f`, `4cb085a`.

Legenda: **P** = problema comprovado · **R** = risco · **OK** = verificado.

---

## R1 — Username e confirmação de cadastro

Evidência: o username vive só na memória da `VerifyEmailScreen`
(`lib/features/auth/presentation/sign_up_screen/sign_up_screen.dart` → push
com `username:`; aplicado em
`lib/features/auth/presentation/v2/verify_email_screen.dart:108,117-134`).
Não vai para o `signUp` nem para o banco. O trigger `handle_new_user`
(`supabase/migrations/20250817033341_add_email_confirmation.sql:123-148`)
grava só `full_name` e `role` do metadata. Unicidade: `username TEXT UNIQUE`
(`20250816004909_bldr_fitness_complete.sql:22`).

| Cenário | Resultado | Classe |
|---|---|---|
| Confirmação por OTP na mesma sessão do app | Username salvo (`CheckUsernameAvailability` + `UpdateProfileIdentity`) | OK |
| Confirmação pelo link legado | Username **perdido sem aviso** (a tela de OTP não roda) | **P1** |
| App encerrado antes de confirmar | Perdido sem aviso | **P1** |
| Reinício do app → login → "e-mail não confirmado" | Abre `VerifyEmailScreen(sendOnOpen: true)` **sem username** (`login_screen.dart:116`) → perdido sem aviso | **P1** |
| Confirmação em outro dispositivo | Perdido sem aviso | **P1** |
| Username ocupado entre cadastro e confirmação | Aviso (toast) e a conta segue; usuário escolhe no perfil | OK (perda avisada) |
| Falha ao atualizar o perfil após confirmar | Aviso genérico "em uso" (texto impreciso) e a conta segue | **R** (mensagem) |
| Corrida entre checagem e gravação | A constraint `UNIQUE` do banco decide; o erro cai no aviso | OK |

Contrato preservado: o username continua opcional e o payload de cadastro
não mudou. Problema: **perda silenciosa em 4 dos 7 cenários**.

**Correção proposta (para aprovação) — C1:** enviar o username escolhido no
metadata do cadastro (`additionalData: {'requested_username': ...}`; o
contrato já aceita `additionalData`). Na primeira sessão confirmada (por
OTP, link, reinício ou outro aparelho), um passo idempotente aplica o
username se o perfil ainda não tiver um e se estiver livre, e depois limpa a
chave. Se estiver ocupado, aviso único. Sem migration e sem tornar obrigatório.
Alternativa mínima: avisar no cadastro que o username só é aplicado na
confirmação por código.

## R2 — "Lembrar-me"

Evidência: antes, o checkbox gravava ou removia `rememberMeEmail`. Agora
`LoginScreen` só **lê** essa chave (`login_screen.dart:61-66`) e nunca grava
nem remove.

| Ponto | Antes | Agora | Classe |
|---|---|---|---|
| Novo usuário salva o e-mail | Marcando o checkbox | Nunca (só o autofill do sistema, se o usuário salvar a senha) | **P2** (paridade parcial) |
| Usuário existente remove o e-mail salvo | Desmarcando | **Não consegue**: a chave fica para sempre (logout não limpa) | **P2** |
| Troca de conta | E-mail salvo aparece só se marcado | E-mail antigo sempre pré-preenchido, editável | **R** (privacidade em aparelho compartilhado) |
| Autofill (iCloud Keychain / Google) | — | Cobre quem usa gerenciador de senhas; não cobre quem recusa salvar | Substituição parcial |

**Propostas (escolher uma) — C2:**
- (a) Gravar o e-mail após login bem-sucedido e limpar no logout explícito.
  Sem UI nova; respeita o Figma.
- (b) Parar de ler a chave e confiar só no autofill (e apagar a chave na
  primeira abertura).
- (c) Toggle discreto "Lembrar e-mail" abaixo da senha. Exige ajuste no Figma.

Recomendação: (b), por privacidade e fidelidade ao Figma, ou (a) se o
pré-preenchimento for importante para o produto.

## R3 — Revogação do Sign in with Apple

Referências oficiais (lidas em 25/12/2026):
- Token validation —
  `developer.apple.com/documentation/signinwithapplerestapi/generate-and-validate-tokens`
  ("The code is single-use only and valid for five minutes";
  `redirect_uri` "only if the application provided a redirect_uri"; a
  resposta traz `access_token`, `refresh_token` e `id_token`).
- Token revocation —
  `developer.apple.com/documentation/signinwithapplerestapi/revoke-tokens`
  (POST `/auth/revoke` com `client_id`, `client_secret`, `token` e
  `token_type_hint`; 200 também "if the token value was previously
  invalidated").
- Creating a client secret —
  `developer.apple.com/documentation/accountorganizationaldatasharing/creating-a-client-secret`
  (ES256/P-256, `kid` de 10 caracteres, `iss` = Team ID, `aud` =
  `https://appleid.apple.com`, `sub` = o mesmo App ID/Services ID do
  `client_id`, `exp` ≤ 6 meses).
- TN3194 (2025-10-03) — sem token ou código, a exclusão **deve** ser
  atendida mesmo assim e o usuário é orientado a revogar manualmente.
  Recomenda verificar o identity token.

| Item | Implementação | Classe |
|---|---|---|
| Client ID | `com.bldr-fitness.app` (App ID do login nativo) = `aud` do identity token | OK (doc) |
| Team ID / Key ID | `iss` / `kid` vindos de secrets | OK (doc) |
| client_secret | ES256 P-256, assinatura P1363 64 bytes, `exp` = +300 s (`_shared/apple_revoke.ts`). Teste Deno verifica a assinatura | OK (doc) |
| Troca do código | `grant_type=authorization_code`, sem `redirect_uri` (login nativo não usa) | OK (doc) |
| Revogação | `refresh_token` (ou `access_token`) com `token_type_hint` | OK (doc) |
| Expiração / uso único | Apple: 5 min e uso único. App: 4 min e consumo único em memória (`supabase_auth_datasource.dart:28-35`) | OK |
| Replay | O código é de uso único na Apple; o endpoint exige JWT do usuário | OK |
| **Identidade do código = identidade Apple do usuário excluído** | O servidor só confere que a conta **tem** identidade Apple (`apple-revoke-token/index.ts:29`). **Não** compara o `sub` do `id_token` devolvido pela Apple com o `sub` da identidade Apple do usuário | **P3** |
| Código "sobrando" | O código de um login Apple é guardado mesmo se a reautenticação falhar por conta diferente (`ReauthenticateUser` faz logout) ou após logout. Logout não limpa o código (`datasource:67`). Se outra conta com Apple vinculada excluir em até 4 min, revoga a autorização de **outro** Apple ID | **P3** (raro, mas real) |
| Seleção do método de reauth | `reauthMethodFor(user.provider)` usa só o provedor **principal** (`settings_v2_screen.dart:217`; `auth_repository_impl.dart:135`). Conta e-mail com Apple vinculado reautentica por senha → **sem código → sem revogação** | **P4** |
| Ordem | A revogação ocorre **antes** da exclusão. Se a exclusão falhar (rede, 401), a autorização Apple já foi revogada e a conta continua (o próximo login Apple pede consentimento de novo) | **R** |
| Falha temporária / retentativa | Sem retentativa possível (código de uso único, nenhum token guardado). Resultado só no log do servidor | **R** (best-effort documentado) |
| Falha definitiva | `invalid_code` e `apple_error` não bloqueiam a exclusão | OK |
| Contas Apple antigas | Cobertas: a reautenticação Apple gera um código novo | OK |
| `ACCOUNT_DELETE_REQUIRE_REAUTH` / BL-18 | Independente: o app novo **sempre** reautentica (`settings_v2_screen.dart:223`), com a flag ligada ou não. Builds antigos não chamam a revogação. A flag continua desligada | OK |

**Correções propostas — C3 (para aprovação; só código, sem secrets):**
1. Em `apple-revoke-token`: decodificar o `id_token` da resposta `/auth/token`
   e exigir que `sub` seja igual ao `provider_id`/`identity_data.sub` da
   identidade `apple` do usuário (e `aud` = Client ID). Se divergir, não
   revogar e responder `identity_mismatch`.
2. No app: limpar o código Apple no `signOut` e quando a reautenticação
   falhar. Guardar junto o `userIdentifier` da credencial.
3. P4: escolher o método Apple quando a conta tiver identidade Apple
   vinculada (precisa expor `identities` em `AuthUser`). Alternativa: mostrar
   a orientação de revogação manual da TN3194 após a exclusão.
4. Ordem: passar o código para `delete-user-account` e revogar no servidor
   **após** `deleteUser` bem-sucedido. Exige tocar a função de exclusão sem
   mexer no Stripe e depende de autorização específica.

Não há declaração de conformidade com a Apple: a implementação segue os
endpoints e claims documentados, mas a evidência operacional (log `revoked`)
depende dos secrets e do teste com conta Apple de teste.

## R4 — RecoveryGrant

Evidência: `create_new_password_screen.dart:53-55`. `_authorized` = o
argumento da rota é `RecoveryGrant` **e** há usuário logado.

| Item | Situação |
|---|---|
| Associação ao usuário / sessão | **Não**: é um marcador sem dados. Qualquer sessão serve |
| Validade temporal / uso único / invalidação | **Não** (a rota é substituída ao concluir, mas o marcador não expira) |
| Logout / troca de conta | Sem sessão → bloqueia (OK). Troca de conta durante a tela → aceitaria a nova sessão |
| Acesso direto pela rota (`/create-new-password`) sem argumento | Bloqueado (OK) |
| Deep link | Não existe deep link para a rota; um link não consegue criar o objeto Dart (OK) |
| Sessão autenticada comum | Não alcança a tela sem o argumento, que só é criado em `verify_otp_screen.dart` após `verifyOTP` com sucesso (OK) |
| Recuperação interrompida | **Pré-existente:** o código de recuperação é um login por OTP (`signInWithOtp` + `verifyOTP email`). Se o app for fechado antes da nova senha, o usuário **já está logado** e o próximo cold start vai para o app sem trocar a senha. Mesmo comportamento de antes da V2 |

Conclusão: o RecoveryGrant é **proteção de navegação**, não de segurança.
A segurança real da troca de senha é a do Supabase: `updateUser(password)`
exige sessão válida, e com "Secure password change" ligado pode exigir
reautenticação recente (configuração a conferir). Ele **não introduz
vulnerabilidade nova**: qualquer sessão válida já podia trocar a senha pelo
SDK antes da V2.

**Proposta — C4 (opcional):** ligar o grant ao `userId` e a um timestamp
(≤ 10 min) e invalidá-lo em `signOut`. Documentar o comportamento
pré-existente da recuperação interrompida (decisão de produto: aceitar ou
migrar para `resetPasswordForEmail` + `OtpType.recovery`, o que muda o
template usado).

## R5 — Template Supabase

Referências oficiais (lidas em 25/12/2026):
- `supabase.com/docs/guides/auth/auth-email-templates`: `{{ .Token }}` é o
  OTP de 6 dígitos "to use instead of the `{{ .ConfirmationURL }}`". O
  prefetch de e-mail pode consumir links; o código é recomendado. Projetos
  Free criados a partir de 03/06/2026 não editam templates no e-mail embutido.
- `.../auth-email-passwordless`: OTP expira em 1 h por padrão (máximo
  recomendado 86.400 s). A expiração vale também para os links de
  confirmação, recuperação, troca de e-mail e convite. Um template que ainda
  tiver link continua aceitando o link. `signInWithOtp` usa "Magic link or
  OTP" para usuários confirmados e "Confirm sign up" para não confirmados.
- `.../reference/dart/auth-verifyotp`: para e-mail, os tipos `signup` e
  `magiclink` estão **deprecated**; os recomendados são `email`, `recovery`,
  `invite` e `email_change`.
- `.../auth/rate-limits`: e-mail embutido = **2 e-mails/hora**. OTP/resend:
  30 a cada 5 min por IP. Verify: 30 a cada 5 min. Intervalo mínimo de 60 s
  por usuário (compartilhado entre confirmação de cadastro e magic link para
  não confirmados).

| Item | Situação | Classe |
|---|---|---|
| Código + link no mesmo template | Suportado (vars documentadas; o link segue válido) | OK (doc) |
| Consumo do código vs link | A doc não afirma que consomem o mesmo token. `TokenHash` é hash do `Token`, o que indica o mesmo segredo. A não duplicação de perfil independe disso (o perfil é criado no cadastro) | **R** (validar no QA) |
| Links emitidos antes | Continuam válidos até expirar (template não altera tokens já emitidos) | OK |
| Builds antigos / novos | Antigo: link. Novo: código (e o link também funciona) | OK |
| `verifyOTP(type: signup)` | Funciona, mas é **deprecated** na doc Dart (`supabase_auth_datasource.dart:83`). Recomendado: `OtpType.email` | **P5** |
| Email OTP Length | **Não documentado** nas páginas lidas (a doc fala em 6 dígitos). Se o campo existir no Dashboard, ele é global (cadastro, magic link e recuperação). O app exige 6 | Conferir |
| Recuperação | Usa "Magic link or OTP" (usuário confirmado). Precisa conter `{{ .Token }}` | Conferir |
| Reenvio | `resend(type: signup)` é o tipo correto para reenvio (doc Dart). Se reenvio invalida o código anterior, a doc não diz | **R** (QA) |
| Rate limit | Com o e-mail embutido, **2/hora** inviabiliza cadastros e testes → conferir SMTP próprio | **R alto** |
| Redirects | `bldr://email-confirmation` e `bldr://login-callback` na allow-list | Conferir |
| Rollback | Restaurar o template anotado. A expiração do OTP também afeta links: anotar antes | OK |

**Correção proposta — C5:** trocar `OtpType.signup` por `OtpType.email` em
`verifySignupOtp` (uma linha, com teste), antes do build de release.

**Valores a conferir no Dashboard antes de qualquer alteração** (sem mudar):
1. Authentication → Sign In / Providers → Email: *Confirm email*, *Email
   OTP Expiration* e, se existir, *Email OTP Length*.
2. Emails → SMTP Settings: SMTP próprio ligado? (com o embutido, 2/h).
3. Rate Limits: `rate_limit_email_sent`, OTP, verify e intervalo de 60 s.
4. Emails → Templates: conteúdo **atual** de *Confirm signup* e *Magic link*
   (copiar para o rollback; conferir `{{ .Token }}` no Magic link).
5. URL Configuration: Site URL e Redirect URLs (`bldr://email-confirmation`,
   `bldr://login-callback`).
6. Password: comprimento mínimo e caracteres exigidos; *Secure password change*.
7. Plano do projeto e se a edição de templates está liberada.

## R6 — QA

`QA_CHECKLIST.md` complementado (seção "Complemento — Final Technical
Review"), com a classe de cada teste: automatizado, simulado ou físico.

## R7 — Decisões registradas

- Política de senha **mantida** (8+, maiúscula, número). Sem caractere
  especial obrigatório (BL-31 encerrado como decisão).
- Checkbox explícito de aceite **mantido**.
- Username **opcional**.
- BL-30 confirmado como tarefa dedicada (versão e data do aceite), sem
  consentimentos retroativos e sem migration nesta revisão.

## Achado pré-existente (fora do escopo, registrado)

`handle_new_user` lê `role` de `raw_user_meta_data`
(`20250817033341_add_email_confirmation.sql:142`), que é controlado pelo
cliente no `signUp`. O app não envia `role`, mas qualquer cliente pode. Risco
de escalada se `role` conceder privilégios. **Não alterado** (B13 / banco).
Registrado como BL-37.

---

## Parecer

| Área | Parecer | Motivo |
|---|---|---|
| Login / Cadastro / Recuperação (UI e contratos) | **GO CONDICIONAL** | QA físico; C2 (Lembrar-me) a decidir |
| Username opcional | **GO CONDICIONAL** | P1: perda silenciosa fora do OTP (C1 proposto) |
| Verificação por OTP | **GO CONDICIONAL** | C5 (tipo deprecated) recomendado antes do release; conferir SMTP/rate limit |
| RecoveryGrant | **GO** | Proteção de navegação, sem vulnerabilidade nova; C4 opcional |
| Revogação Apple | **HOLD** para secrets/operacional | Corrigir P3 (identidade) antes de configurar secrets; P4 e a ordem a decidir |
| Configuração externa — template + OTP | **Pode prosseguir** | Após conferir os itens 1–7 do R5 e anotar os valores atuais (compatível com builds antigos) |
| Configuração externa — secrets Apple | **Aguardar** | Até C3.1–C3.2 aprovados e implementados |

Correções operacionais (C1–C5) aguardam autorização.
