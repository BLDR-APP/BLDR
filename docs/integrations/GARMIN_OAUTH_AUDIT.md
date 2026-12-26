# Garmin — OAuth 2.0 PKCE e ciclo de vida da conexão (G2)

Read-only, 2026-12-26. Fonte primária: D01 *OAuth2.0 PKCE Specification*
(Garmin, 6 p.) e D07 *OAuth 1 to OAuth 2 Migration* (2 p.).

## Fluxo atual

```
App (FlutterWebAuth2, scheme bldr)
  └─ garmin-auth {action:start} (JWT) ─▶ grava state (32 B) + code_verifier (64 B)
                                         em bldr_club.garmin_oauth_states (10 min)
  └─ abre connect.garmin.com/oauth2Confirm?response_type=code&client_id&
       code_challenge=S256(verifier)&code_challenge_method=S256&redirect_uri&state
Garmin ─▶ GET garmin-oauth-callback?code&state   (redirect_uri HTTPS, sem JWT)
  └─ consome o state (DELETE … RETURNING: uso único) → valida validade
  └─ POST diauth…/oauth/token (client_id, client_secret, code, code_verifier, redirect_uri)
  └─ GET  …/user/id · GET …/user/permissions
  └─ conflito se garmin_user_id já ligado a outro usuário BLDR
  └─ upsert bldr_club.garmin_tokens
  └─ 302 bldr://garmin/callback?result=…&state=…   (endereço fixo, sem code/token)
App ─▶ confere state == o que iniciou (CSRF) → mensagem → invalida wearables
```

## Respostas

| Item | Status | Evidência |
|---|---|---|
| Endpoint de autorização, parâmetros obrigatórios, S256 | COMPLIANT | `_shared/garmin.ts` l. 5, 52–62; D01 §1 |
| code_verifier 43–128 chars do alfabeto permitido | COMPLIANT | 64 B → 86 chars base64url (l. 39–41) |
| state aleatório, uso único, 10 min, ligado ao usuário | COMPLIANT | `garmin_connect.ts` l. 43–49, 80–84; migration 043 |
| Troca de token só no backend, com client_secret | COMPLIANT | D01 §2 exige; feita em Edge Function |
| Client secret fora do app | COMPLIANT | só `GARMIN_CLIENT_SECRET` (secret do Supabase); app nunca vê tokens |
| Callback | COMPLIANT | redirect_uri = `…/functions/v1/garmin-oauth-callback` (HTTPS, exigido pelo portal); `bldr://garmin/callback` é só o retorno ao app, fixo (sem open redirect). Não criar outra função |
| Associação identidade Garmin ↔ BLDR | COMPLIANT | user do state; conflito por `garmin_user_id` (índice único) |
| Replay / CSRF | COMPLIANT | state consumido antes de tudo; app compara state |
| Endpoints de usuário | **PARTIALLY COMPLIANT** | código usa `apis.garmin.com/wellness-api/rest/user/{id,permissions,registration}` (`garmin.ts` l. 8); D01 v. atual documenta `apis.garmin.com/partner-gateway/rest/user/…` (Start Guide rev. 1.2.1 "User endpoints updated", 08/07/2026). Hoje funciona (id e permissões foram salvos), mas é caminho não documentado |
| Persistência | COMPLIANT c/ ressalva | `bldr_club.garmin_tokens`: RLS ligada, 0 policies, sem grant a anon/authenticated (verificado em produção). Tokens em texto puro no banco (sem criptografia em repouso própria) — P2 |
| Exposição em logs/HTTP | COMPLIANT | erros sem corpo; callback não loga code; respostas do app sem tokens |
| **Refresh** | **NOT IMPLEMENTED** | `refreshTokens()`/`needsRefresh()` existem mas **nenhuma função os chama**. Access token: 24 h; refresh: 90 d, e cada refresh devolve um refresh novo (D01 §3) |
| Desconexão iniciada pelo BLDR | **NON-COMPLIANT (na prática)** | `deleteRegistration` trata **401 como sucesso** (`garmin.ts` l. 145). Sem refresh, após 24 h o access token vence → DELETE responde 401 → BLDR apaga os tokens e diz "desconectado", **mas o registro na Garmin continua**. D01 §6: o DELETE "must be called" quando o app oferece Desconectar/Excluir conta. Também usa o caminho `wellness-api` (404 também é tratado como sucesso) |
| Exclusão de conta | **NON-COMPLIANT (mesma causa)** | `delete-user-account` l. 49–54: melhor esforço com o mesmo access token |
| Desconexão pelo Garmin Connect | COMPLIANT | `garmin-activities` trata `deregistrations` (nome igual ao D01 §7) e apaga os tokens |
| Mudança de permissões | COMPLIANT | `userPermissionsChange` atualiza `permissions` (D01 §9) |
| Opt-out de compartilhamento (token válido, sem dados) | PARTIALLY | refletido só se a notificação de permissões estiver habilitada no portal (NOT VERIFIED) |
| D07 (migração OAuth 1→2) | NOT APPLICABLE | BLDR nasceu em OAuth 2.0; sem OAuth 1 no código. Nenhuma migração necessária |

## Proposta (não implementada)

1. `ensureFreshToken(userId)` no backend: se `needsRefresh` (margem 600 s),
   `refreshTokens` e grava **access + refresh novos + validades** num único
   `update … where user_id = … and updated_at = <lido>` (otimista; se 0 linhas,
   reler — evita corrida entre duas renovações). Refresh inválido →
   `status = 'reauth_required'` (estado já existe no app).
2. Chamar antes de `disconnect`, `delete-user-account` e de qualquer GET.
   Opcional: cron diário renovando tokens com < 7 d de refresh, para nunca
   perder a capacidade de desregistrar.
3. `deleteRegistration`: 401 → tentar refresh e repetir; só então tratar como
   falha (não sucesso). Manter 404 = já removido **depois** de migrar o path.
4. Migrar `/user/*` para `https://apis.garmin.com/partner-gateway/rest/user/…`
   (D01 §4–§8).
5. Testes em `_shared/garmin_test.ts` com fetch falso: refresh rotaciona,
   corrida, 401→refresh→DELETE, refresh inválido → reauth.

Deploy: `garmin-auth`, `garmin-oauth-callback`, `garmin-activities`,
`delete-user-account`, uma por vez. Sem migration. Rollback: redeploy da
versão anterior.
