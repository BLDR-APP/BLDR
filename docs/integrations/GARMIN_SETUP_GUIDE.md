# Garmin — Guia de configuração (BLDR)

Criado em 25/12/2026 (Profile V2, P5). Não contém valores de credenciais.

## 0. Estado em uma tabela

| Item | Estado |
|---|---|
| Código (app + Edge Functions + migration 043) | **Implementado** (commit `13aa288`) |
| `bldr_club.garmin_tokens`, `bldr_club.garmin_oauth_states`, `garmin_connection_status()` | **Implantado** (migration 043 aplicada em 25/12/2026) |
| Edge Functions `garmin-auth` (JWT) e `garmin-activities` (PUSH, sem JWT) | **Implantadas**; respondem 503 "não configurada" até os secrets do §3 |
| Secret `GARMIN_WEBHOOK_TOKEN` | **Criado** (Edge + Vault) |
| `GARMIN_CLIENT_ID`, `GARMIN_CLIENT_SECRET`, `GARMIN_REDIRECT_URI` | **Aguardando configuração externa** (portal Garmin) |
| Normalização das atividades (`GARMIN_NORMALIZE_ACTIVITIES`) | **Desligada** — aguarda confirmação do formato do PUSH com conta real |
| Conexão real, PUSH real, desconexão real | **Aguardando teste com conta Garmin real** |
| App | Linha "Garmin" em Integrações mostra **Em breve** enquanto a função não estiver configurada. Nunca simula conexão. |

A integração **não está operacional** até concluir os §3–§7.

> **Atualização 2026-12-26 (auditoria oficial, read-only):** secrets
> `GARMIN_CLIENT_ID/SECRET/REDIRECT_URI` e `GARMIN_WEBHOOK_TOKEN` presentes;
> 1 conexão real concluída; **0 PUSH recebidos**. A documentação da Activity
> API 2.1 e da Health API 2.1 já foi lida: os campos usados pelo normalizador
> conferem; a validação com payload real (§7) continua necessária. Achados e
> plano: [GARMIN_TECHNICAL_AUDIT.md](GARMIN_TECHNICAL_AUDIT.md) e
> [GARMIN_REMEDIATION_PLAN.md](GARMIN_REMEDIATION_PLAN.md).

## 1. Fontes oficiais consultadas (25/12/2026)

- Programa: https://developer.garmin.com/gc-developer-program/overview/ —
  tiers Starter ("Push only", sem histórico, capacidade limitada) e
  Enterprise ("Push or Ping/Pull", histórico 1 mês+).
- OAuth: *OAuth2.0 PKCE Specification* —
  https://developerportal.garmin.com/sites/default/files/OAuth2PKCE_1.pdf
- Marca: https://developer.garmin.com/brand-guidelines/overview/ (não lida
  nesta etapa — revisar antes do go-live; o card `BldrGarminCard` já usa as
  cores do manual).
- As páginas públicas da Activity API, Health API e FAQ retornaram 404; a
  documentação detalhada fica no portal autenticado. Por isso os itens
  marcados **A CONFIRMAR** abaixo.

### Confirmado no documento PKCE

| O quê | Valor |
|---|---|
| Autorização | `GET https://connect.garmin.com/oauth2Confirm` — `response_type=code`, `client_id`, `code_challenge` (S256), `code_challenge_method=S256`, `redirect_uri` (opcional), `state` |
| Token | `POST https://diauth.garmin.com/di-oauth2-service/oauth/token` — `grant_type=authorization_code`, `client_id`, `client_secret`, `code`, `code_verifier`, `redirect_uri` |
| Refresh | mesmo endpoint, `grant_type=refresh_token`; **cada refresh devolve um refresh token novo**; renovar com margem ≥ 600 s |
| Validade (exemplo do doc) | `expires_in` 86400 s; `refresh_token_expires_in` ≈ 90 dias |
| Escopo | padrão, não modificável; APIs definidas na criação do app; o usuário escolhe as permissões |
| User ID | `GET https://apis.garmin.com/wellness-api/rest/user/id` → `{"userId": …}` (estável entre tokens) |
| Permissões | `GET …/wellness-api/rest/user/permissions` (ex.: `ACTIVITY_EXPORT`, `HEALTH_EXPORT`); mudanças chegam pelo webhook *User_Permission* |
| Desconexão | `DELETE …/wellness-api/rest/user/registration` — **obrigatório** quando o app oferece "Desconectar" ou "Excluir conta" |
| CORS | preflight não suportado → todo o OAuth roda no servidor (como fazemos) |

### A CONFIRMAR no portal / com conta real

- Nomes dos tipos de PUSH (`activities`, `activityDetails`, `deregistrations`,
  `userPermissionsChange`) e campos (`summaryId`, `userId`,
  `startTimeInSeconds`, `durationInSeconds`, `activityType`,
  `averageHeartRateInBeatsPerMinute`, `maxHeartRateInBeatsPerMinute`,
  `activeKilocalories`, `distanceInMeters`). O código usa esses nomes só
  com `GARMIN_NORMALIZE_ACTIVITIES=true`.
- Se o PUSH entrega o corpo completo ou só um callback URL ("ping").
- Assinatura/autenticação do PUSH (o BLDR usa token na URL).
- Limites de taxa, backfill, requisitos de aprovação para produção.

## 2. Portal Garmin — o que fazer

1. Entrar no Developer Portal com a conta aceita no programa.
2. Criar o app (ou "consumer") **BLDR** e habilitar: **Activity API**
   (obrigatória). **Health API** só se for usar sono/FC/Body Battery no card
   da Home (`BldrGarminCard`) — fora do escopo atual. Courses/Training/Women's
   Health: não necessários.
3. Permissões a solicitar: `ACTIVITY_EXPORT` (obrigatória).
4. **Redirect URI:**
   `https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-oauth-callback`
   (o portal recusou `bldr://garmin/callback` em 25/12/2026: "The OAuth
   redirect URL must start with http:// or https://"). Ver §2.1.
5. **Endpoint de PUSH** (para cada tipo habilitado, inclusive Deregistration
   e User Permission):
   `https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-activities?token=<GARMIN_WEBHOOK_TOKEN>`
   Ler o valor pelo **SQL Editor** do Dashboard (a CLI não decifra o Vault):
   `select decrypted_secret from vault.decrypted_secrets where name = 'GARMIN_WEBHOOK_TOKEN';`
   Não copiar o valor para arquivos, chat ou tickets.
6. Anotar Client ID e Client Secret (consumer key/secret) — só para o §3.
7. Ambiente: usar o ambiente de avaliação/teste que o portal oferecer para a
   primeira conexão; pedir produção conforme o processo do programa.

### 2.1 Fluxo do callback HTTPS (25/12/2026)

1. App → `garmin-auth` `start` (JWT): cria `state` (32 bytes, uso único,
   10 min) ligado ao usuário e o `code_verifier` em
   `bldr_club.garmin_oauth_states`; devolve a URL de autorização.
2. `FlutterWebAuth2` abre a Garmin (`callbackUrlScheme: 'bldr'`).
3. Garmin → `GET garmin-oauth-callback?code=…&state=…` (sem JWT,
   `verify_jwt = false`). A função apaga o `state` numa só operação
   (replay → `expired`), confere a validade, troca o código com o
   `code_verifier` do servidor e salva os tokens
   (`_shared/garmin_connect.ts`, mesma lógica do `exchange` de
   `garmin-auth`, mantido por compatibilidade).
4. Resposta: sempre `302` para o endereço **fixo**
   `bldr://garmin/callback?result=<connected|denied|expired|conflict|failed|invalid>&state=…`
   — sem open redirect, sem code/token na URL, `Cache-Control: no-store`.
5. O app confere o `state` (CSRF) e mostra o resultado; cancelar a janela
   não gera erro.

**Android:** `com.linusu.flutter_web_auth_2.CallbackActivity` no
`AndroidManifest.xml` com `bldr://garmin/callback` e `bldr://whoop/callback`
(path exato), separada dos deep links da MainActivity. Ver Deep Link
Registry em `ARCHITECTURE.md`.

## 3. Supabase — secrets

| Nome (exato) | Finalidade | Origem |
|---|---|---|
| `GARMIN_CLIENT_ID` | client_id OAuth | portal |
| `GARMIN_CLIENT_SECRET` | client_secret OAuth | portal |
| `GARMIN_REDIRECT_URI` | `https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-oauth-callback` (idêntico ao portal) | fixo |
| `GARMIN_WEBHOOK_TOKEN` | autentica o PUSH | **já criado** |
| `GARMIN_NORMALIZE_ACTIVITIES` | `true` após §7 | manual |

Comando (arquivo temporário fora do repo, apagado depois):

```bash
supabase secrets set --env-file /caminho/fora/do/repo/garmin.env --project-ref vhxwujoymxkxyiognual
```

Secrets antigos `GARMIN_TOKEN_URL` / `GARMIN_ACTIVITIES_URL` não são mais
usados (endpoints fixos do documento oficial).

## 4. Componentes

- `supabase/functions/_shared/garmin.ts` — PKCE, token, refresh, user id,
  permissões, DELETE registration.
- `supabase/functions/_shared/garmin_push.ts` — leitura do PUSH, trace_id,
  normalização, deduplicação entre provedores (≥ 50% de sobreposição com
  WHOOP/Apple Health → não duplica).
- `garmin-auth` — ações `start`, `exchange`, `status`, `disconnect`.
- `garmin-activities` — PUSH → `wearable_webhook_events` (sempre) →
  `wearable_activities` (`pending`, com a flag) → confirmação do usuário no
  fluxo existente (`confirm_wearable_activity`) → streak/XP/semana.
- App: `GarminRepository` (`lib/features/integrations/`), linha Garmin em
  `integrations_screen.dart`.

## 5. Ativação (ordem)

1. §2 no portal. 2. §3 secrets. 3. Abrir Integrações no app → "Garmin"
deixa de mostrar "Em breve". 4. Conectar com uma conta real (§6).
5. Fazer uma atividade curta no relógio e sincronizar. 6. §7. 7. Ligar
`GARMIN_NORMALIZE_ACTIVITIES=true`.

## 6. Testes

| Teste | Esperado |
|---|---|
| Conectar | janela Garmin → consentimento → toast "Garmin conectado"; `select status, permissions from bldr_club.garmin_tokens` tem a linha |
| Conta Garmin já ligada a outro usuário | 409 com mensagem |
| Cancelar a janela | nada muda, sem erro |
| PUSH | `select event_type, status, error_message from wearable_webhook_events where provider='garmin' order by received_at desc` |
| Reenvio do mesmo PUSH | contado em `duplicates`, sem nova linha |
| Desconectar | confirmação → DELETE na Garmin → linha removida. Falha da Garmin → 502 e o token fica para nova tentativa |
| Revogar no Garmin Connect | PUSH de deregistration remove a linha |

## 7. Validação do formato do PUSH (antes de ligar a normalização)

Com `GARMIN_NORMALIZE_ACTIVITIES` desligado, os eventos ficam registrados
(`stored_raw`). Conferir no portal (ou nos logs da função) os nomes reais do
tipo e dos campos e comparar com `_shared/garmin_push.ts`. Divergência →
ajustar `normalizeGarminActivity` + teste em `_shared/garmin_test.ts` antes
de ligar a flag. Se o tier for "ping", implementar a busca do callback URL
antes (não implementado — não confirmado).

## 8. Troubleshooting

- 503 em `garmin-auth`: faltam `GARMIN_CLIENT_ID/SECRET/REDIRECT_URI`.
- 503 em `garmin-activities`: falta `GARMIN_WEBHOOK_TOKEN` (≥ 32 chars).
- 401 no PUSH: token da URL do portal diferente do secret.
- 502 "A Garmin recusou": redirect URI diferente do cadastrado, code
  expirado (state vale 10 min) ou client errado.
- `unknown_user` nos eventos: PUSH de usuário sem conexão no BLDR.

## 9. Revogação e rollback

- Usuário: "Desconectar" no app ou revogação no Garmin Connect.
- Exclusão de conta BLDR: a P7 chama a revogação Garmin antes de apagar.
- Desligar a integração: remover `GARMIN_CLIENT_ID` → app volta a "Em
  breve"; tokens ficam guardados.
- Rollback da função: redeploy do commit `13aa288~1`. Rollback do banco:
  bloco no fim da migration 043 (apaga conexões — só antes do go-live).

## 10. Antes de produção

- Revisar o Brand Guidelines (atribuição "Garmin" nos dados exibidos).
- Confirmar requisitos de aprovação do programa para sair da avaliação.
- QA físico: conexão, atividade real, dedupe com Apple Watch/WHOOP.

## Interface (rev. 1.1, 25/12/2026)

A Garmin usa a Universal Connected Wearable Screen (158:131). Estados vindos
de `garmin-auth status`: sem credenciais → "Configuração pendente" (sem botão
de conectar); conectado sem `ACTIVITY_EXPORT` → "Permissões parciais";
`reauth_required` → "Autorização expirada" + Reconectar. Não há "Sincronizar
agora" nem horário de última sincronização (PUSH). Nenhum requisito novo de
portal ou secret.


## Rev 2.1 — configuração do portal e ordem de publicação (2026-12-26)

Siga [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md) §Plano de publicação:

1. Endpoints em On Hold.
2. Aplicar a migration 046.
3. Deploy de `garmin-auth`, `garmin-oauth-callback` e `garmin-activities`, uma função por vez.
4. Cadastrar e habilitar, no API Configuration Tool, os tipos em escopo: Activities, Manually Updated Activities, Dailies, Sleeps, Stress Details, Deregistrations e User Permissions Change.
5. Tirar do On Hold.

A URL leva o parâmetro `token` com o valor do secret `GARMIN_WEBHOOK_TOKEN`. Esse valor é digitado só no portal e nunca vai para documento ou chat.

Novos secrets opcionais (todos desligados por padrão):

- `GARMIN_NORMALIZE_HEALTH`;
- `GARMIN_ENFORCE_IP_ALLOWLIST`: só depois de confirmar que o IP de origem chega correto pelo `x-forwarded-for`.


## Rev 2.2 — Pre-Deployment Gate (2026-12-26)

A tabela definitiva dos endpoints (prioritários, futuros e fora do escopo) e a ordem de ativação estão no §S8 do log. O modo dreno usa o secret existente `CRON_SECRET`; o agendamento depende de autorização. Detalhes, parecer GO/HOLD por etapa e sequência de publicação: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md) §Rev 2.2.
