# Sign in with Apple — revogação na exclusão de conta (BL-19)

## Como funciona

1. A exclusão já exige reautenticar com o provedor da conta
   (`ReauthenticateUser`, método `apple`).
2. Esse login devolve um `authorization_code` novo (uso único, 5 min). O app
   o guarda **só em memória** (4 min, uso único) em `SupabaseAuthDatasource`.
3. `AuthRepositoryImpl.deleteAccount` chama `apple-revoke-token` com o código
   **antes** de `delete-user-account` (best-effort: falha nunca bloqueia a
   exclusão, exigência da App Store).
4. A função confere a sessão (`auth.getUser`) e a identidade Apple **no
   servidor**, gera o `client_secret` ES256, troca o código em
   `https://appleid.apple.com/auth/token` e revoga o `refresh_token` em
   `https://appleid.apple.com/auth/revoke`.

Contas Apple antigas funcionam igual: nada depende de refresh token guardado.
Nenhum token Apple é persistido nem logado. Nenhuma chave no app.

## Credenciais (responsável — nunca pelo chat)

Apple Developer → Certificates, Identifiers & Profiles:

| Item | Onde | Uso |
|---|---|---|
| Team ID | canto superior direito / Membership | `APPLE_SIWA_TEAM_ID` |
| Client ID | Bundle ID do app iOS: `com.bldr-fitness.app` (login nativo) | `APPLE_SIWA_CLIENT_ID` |
| Key | Keys → "+" → marcar **Sign in with Apple** → Configure → App ID primário `com.bldr-fitness.app` → baixar `.p8` (uma vez) | conteúdo → `APPLE_SIWA_PRIVATE_KEY` |
| Key ID | detalhe da Key | `APPLE_SIWA_KEY_ID` |

Configurar no terminal do responsável (o `.p8` não entra no Git):

```bash
supabase secrets set --project-ref vhxwujoymxkxyiognual APPLE_SIWA_TEAM_ID=<team> APPLE_SIWA_KEY_ID=<key-id> APPLE_SIWA_CLIENT_ID=com.bldr-fitness.app
```

```bash
supabase secrets set --project-ref vhxwujoymxkxyiognual APPLE_SIWA_PRIVATE_KEY="$(cat ~/Downloads/AuthKey_XXXX.p8)"
```

Depois apague o `.p8` de Downloads (guarde em cofre).

## Validação (sem excluir conta real)

- Sem secrets: a função responde 503 `not_configured` (estado atual).
- Com secrets: em conta Apple **de teste**, reautenticar e excluir; no log da
  função deve aparecer `apple-revoke-token: revoked`; em Ajustes do iPhone →
  ID Apple → Iniciar sessão com a Apple, o BLDR some da lista.
- Não declarar operacional antes desse teste.

## Rollback

`supabase secrets unset ...APPLE_SIWA_*` (volta a 503) ou remover a função.
A exclusão continua funcionando em qualquer caso.


## Atualização — Final Remediation (25/12/2026)

- **Identidade (BL-35 / C3.1):** antes de revogar, o servidor valida o
  `id_token` devolvido por `/auth/token` (assinatura RS256 com o JWKS de
  `https://appleid.apple.com/auth/keys`, `iss`, `aud` = Client ID, `exp`) e
  exige `sub` = Apple ID vinculado à conta (identidades do Supabase, lidas
  no servidor). Divergência → `409 identity_mismatch`, nada revogado.
- **Código no app (C3.2):** ligado ao UID que o obteve; descartado no
  logout, na troca de conta (UID diferente), em falha de login, após uso e
  após 4 min. Nunca logado.
- **Apple vinculado a conta e-mail/Google (C3.3):** depois da reautenticação
  normal (senha/Google, inalterada), o app pede uma autorização Apple só
  para revogar (sem trocar a sessão). Pular/cancelar não impede a exclusão.
- **Sem revogação automática** (sem código, sem secrets, divergência, falha
  da Apple): a exclusão segue e o app mostra a orientação oficial da TN3194
  (Ajustes > nome > Iniciar Sessão com a Apple > BLDR > Parar de usar).
- **Deploy (26/12/2026):** nova versão **publicada** em produção; sem sessão
  → 401. Secrets `APPLE_SIWA_*` ainda não configurados (o responsável
  renova o Apple Developer em jan/2027): a função responde
  `503 not_configured` e a exclusão segue com a orientação manual.
