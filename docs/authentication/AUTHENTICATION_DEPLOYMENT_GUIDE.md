# Authentication V2 — Guia de implantação

> Dev = PROD. Nada aqui foi aplicado no Dashboard. Siga a ordem.

## 1. Conferir a configuração atual (Dashboard → Authentication)

Projeto `vhxwujoymxkxyiognual` (BLDR APP). Anote antes de mudar (rollback):

| Onde | O que conferir | Valor esperado |
|---|---|---|
| Sign In / Providers → Email | Confirm email | **ligado** (o fluxo depende disso) |
| Sign In / Providers → Email | Email OTP Length | **6** (o app exige 6 dígitos) |
| Sign In / Providers → Email | Email OTP Expiration | 3600 s (padrão) ou menor |
| URL Configuration → Redirect URLs | inclui `bldr://email-confirmation` e `bldr://login-callback` | manter |
| Rate Limits | e-mails/hora e verificações | manter (o app tem contagem de 60 s) |
| SMTP Settings | SMTP próprio configurado? | manter |
| Password | Minimum length / required characters | anotar (ver BL-31) |

## 2. Template "Confirm signup" (código + link)

Emails → Templates → **Confirm signup**. Substituir o corpo por (mantendo o
assunto atual ou "Confirme seu e-mail no BLDR"):

```html
<div style="background:#050505;padding:32px 24px;font-family:Inter,Arial,sans-serif;color:#F5F5F5">
  <p style="color:#D4AF37;font-weight:700;letter-spacing:2px;margin:0 0 24px">BLDR</p>
  <h2 style="margin:0 0 8px">Confirme seu e-mail</h2>
  <p style="color:#949494;margin:0 0 24px">Use este código no app para concluir seu cadastro:</p>
  <p style="font-size:32px;font-weight:700;letter-spacing:8px;color:#F5F5F5;margin:0 0 24px">{{ .Token }}</p>
  <p style="color:#949494;margin:0 0 8px">Ou, se preferir, toque no link pelo celular:</p>
  <p style="margin:0 0 24px"><a href="{{ .ConfirmationURL }}" style="color:#D4AF37">Confirmar e-mail</a></p>
  <p style="color:#666;font-size:12px;margin:0">O código expira em breve. Se você não criou uma conta no BLDR, ignore este e-mail.</p>
</div>
```

- `{{ .Token }}`: código de 6 dígitos (app novo, `verifyOTP type=email` —
  `signup` é deprecated na doc Dart do Supabase; BL-36).
- `{{ .ConfirmationURL }}`: link legado → redirect `bldr://email-confirmation`
  (builds publicados). Os dois coexistem: o primeiro uso confirma o e-mail;
  o outro passa a responder "inválido/expirado" — **nenhuma conta ou perfil
  duplicado**. Correção (25/12/2026, auditoria read-only): em produção NÃO
  há trigger em `auth.users`; o perfil nasce no fim do onboarding
  (`upsert onConflict: id`), independente de como o e-mail foi confirmado.
- Links emitidos antes da troca continuam válidos até expirar.
- Não alterar Recovery, Invite, Change email nem Reauthentication.

### Template "Magic Link" (recuperação de senha — conferir, não trocar)

A recuperação usa `signInWithOtp` → template **Magic Link**. Conferir que
ele já contém `{{ .Token }}` (o fluxo atual depende disso). Se não contiver,
acrescentar a linha do código sem remover o link.

## 3. Ordem de aplicação

1. §1 (anotar valores). 2. Garantir OTP Length = 6. 3. Trocar o template
"Confirm signup" (§2) — **compatível com builds antigos**, pode ir antes da
publicação do app. 4. Testes do §4. 5. Publicar o build novo (responsável).

## 4. Testes após aplicar

1. App antigo (loja): criar conta com e-mail de teste próprio → e-mail traz
   código e link → link abre o app e confirma.
2. App novo: criar conta → digitar o código → entra no onboarding.
3. Código errado → "Código inválido ou expirado"; reenviar após 60 s.
4. Login de conta pendente → abre a verificação e reenvia o código.
5. Recuperação: e-mail → código → nova senha → login com a nova senha.

## 5. Rollback

Colar de volta o template anotado no §1 (ou remover o bloco do código).
Sem impacto em contas; o app novo passa a depender do link legado
(`/email-confirmation-screen` segue registrado).

## 6. Edge Function `apple-revoke-token`

Implantada em 25/12/2026 (`verify_jwt=true`). Sem os secrets responde 503
`not_configured` e a exclusão segue normalmente. Configuração:
`APPLE_TOKEN_REVOCATION_GUIDE.md`. Rollback: `supabase functions delete
apple-revoke-token` (o app ignora a ausência).


## Configuração verificada pelo responsável (R10 — 25/12/2026)

| Item | Valor informado | Leitura técnica |
|---|---|---|
| Email provider | Habilitado | OK |
| Magic links and email OTP | Habilitado | Necessário para a recuperação por código |
| Email OTP length | 6 | Igual ao app (`isOtp` = 6 dígitos) |
| Email OTP expiration | 86.400 s | Máximo recomendado pela doc; vale também para links de confirmação/recuperação. Considerar 3.600 s (padrão) — decisão do responsável |
| Minimum password length | 6 | App exige 8+, maiúscula e número no cadastro/nova senha (mais forte, compatível). Login aceita senhas antigas de 6+ |
| Password requirements | Nenhum | A regra vive no app (BL-31 decidido) |
| Secure email change | Habilitado | OK |
| Secure password change | Desabilitado | Qualquer sessão válida troca a senha sem reautenticar (pré-existente; ver R8) |
| Require current password | Desabilitado | Idem |
| Plano | Free | Projetos Free criados a partir de 03/06/2026 não editam template no e-mail embutido; e-mail embutido limitado a 2/hora |

Template híbrido: em preparação pelo responsável, **não confirmado como
aplicado**.

### Verificações restantes (antes de aplicar o template)

1. **Confirm email** ligado (Sign In / Providers → Email).
2. **SMTP** próprio configurado? Sem ele, 2 e-mails/hora no projeto inteiro
   (cadastro, reenvio e recuperação somados).
3. **Rate limits**: `rate_limit_email_sent`, OTP (30/5 min por IP), verify
   (30/5 min), intervalo de 60 s por usuário (o app já espera 60 s).
4. **Redirect URLs**: `bldr://email-confirmation` e `bldr://login-callback`.
5. **Template "Magic Link or OTP"** contém `{{ .Token }}` (recuperação).
6. **Senha app × servidor**: compatível (regra do app ⊇ servidor).
7. **Expiração do OTP**: manter 86.400 s ou voltar a 3.600 s.
8. Copiar os templates atuais (rollback) antes de colar o novo.
