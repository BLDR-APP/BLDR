# Feedback → Central de Feedbacks (novo BLDR Admin)

Atualizado em 25/12/2026 (BL-02, BL-24).

## Decisões do responsável (26/12/2026)

- Linha "Anexar captura de tela (opcional)" no sheet 158:128: **aprovada**
  (adaptação além do frame).
- Opção **Ajuda** (e-mail `suporte@bldrapp.com.br`), ausente no Figma
  158:125: **mantida**.

## Fluxo

1. Configurações › Suporte › Relatar problema / Sugerir funcionalidade /
   Enviar feedback abrem o sheet v2 (`report_problem_sheet.dart`, Figma
   Profile 158:128) com a categoria pré-selecionada.
2. O app chama `send-feedback` (JWT do usuário) com `tipo`, `mensagem`,
   `app_version`, `platform` e, opcionalmente, `screenshot_base64`.
3. A função valida a sessão no Supabase do app (`auth.getUser`), pega
   e-mail e nome **do usuário autenticado** e grava em `public.feedback`
   do Admin novo (`weaqnuktoyhvfcwzgnav`).
4. Resposta `{ protocolo }` (gerado pelo banco, `FB-000001`). O app só
   mostra sucesso com protocolo.

Categorias do app → `tipo`: Relatar problema → `bug`, Enviar sugestão →
`sugestao`, Feedback geral → `outro`. `reclamacao` existe no banco, mas não
é oferecido no app.

## Causa raiz da falha anterior

`GESTAO_SUPABASE_URL` aponta para o Admin antigo (`rfrfrpvswiczabioaofz`),
que não resolve mais (DNS). Como `GESTAO_SUPABASE_URL`/`_SERVICE_KEY`
também são usados por `get-whats-new` (tabelas `whats_new` e
`whats_new_seen`, que **não existem** no Admin novo), os secrets
compartilhados **não** foram alterados. O feedback usa secrets próprios:

| Secret | Uso |
|---|---|
| `ADMIN_FEEDBACK_SUPABASE_URL` | URL do Admin novo |
| `ADMIN_FEEDBACK_SERVICE_KEY` | chave secreta do mesmo projeto |

Consumidores dos `GESTAO_*`: `send-feedback` (não usa mais), `get-whats-new`
(`URL`/`SERVICE_KEY`, segue quebrado — Admin antigo fora do ar e Admin novo
sem as tabelas), `send-push` (`GESTAO_WEBHOOK_SECRET`, sem relação).

## Contrato validado (read-only, Admin novo)

`public.feedback`: `id uuid`, `protocolo text` (default `'FB-'||lpad(seq,6)`,
único), `tipo` (CHECK bug|sugestao|reclamacao|outro, default `outro`),
`mensagem` (1–5000 após trim), `screenshot_url` (≤1000), `user_name` (≤200),
`user_email` (≤320), `app_version` (≤40), `platform` (≤40), `status`
(default `novo`), `prioridade` (default `media`), `resolved_at`,
`created_at`, `updated_at`. RLS ativa; policy `feedback_insert_app`
(insert anon/authenticated só com status/prioridade padrão). Sem coluna de
user id: o remetente é identificado pelo e-mail vindo da sessão.

Bucket do Admin `feedback`: **privado**, 10 MB, PNG/JPEG/WebP/HEIC.

## Segurança

- Sessão validada no servidor; `user_email`/`user_name` do payload são
  ignorados (builds antigos ainda enviam — sem efeito).
- `tipo` validado; mensagem obrigatória, truncada em 5000 (builds antigos
  juntavam a conversa).
- Limite: 5 envios por usuário em 10 min (429). Reenvio idêntico em 2 min
  devolve o mesmo protocolo (toque duplo / nova tentativa).
- Erros genéricos em pt-BR; logs sem dados do usuário nem valores de secret.
- `verify_jwt = true` (antes publicado como `false`; builds antigos já
  enviam o JWT pelo `functions.invoke`).

## Anexos

- Antes: o app enviava para `feedback-screenshots` no Supabase do app —
  **bucket inexistente**; o upload falhava em silêncio e nenhum anexo
  chegava (0 objetos, nenhum arquivo órfão).
- Agora: imagem em base64 no corpo (≤5 MB, tipo pelos bytes: PNG, JPEG,
  WebP). A função grava em `feedback/app/<user_id>/<uuid>.<ext>` no Admin
  (bucket privado) e salva em `screenshot_url` uma URL assinada de 1 ano.
- `screenshot_url` legado de builds antigos é ignorado.
- Central exibe a URL assinada normalmente (confirmado em 26/12/2026).

## Implantação e rollback

Deploy: `supabase functions deploy send-feedback --project-ref
vhxwujoymxkxyiognual` (v17 em 25/12/2026). Secrets definidos via
`supabase secrets set --env-file` (arquivo temporário, apagado).

Rollback: `git show d1482e4~1:supabase/functions/send-feedback/index.ts`
→ restaurar e publicar só essa função; opcionalmente `supabase secrets
unset ADMIN_FEEDBACK_SUPABASE_URL ADMIN_FEEDBACK_SERVICE_KEY` (com
autorização). A versão antiga continuaria falhando (DNS).

## Falha no primeiro envio real (25/12/2026)

`service_role` não tinha USAGE em `public.feedback_protocolo_seq` (default
do `protocolo`) → todo insert falhava. Correção: `admin_sql/20261225_feedback_protocolo_seq_grant.sql`,
aplicada pelo responsável no SQL Editor do Admin. Observação: a policy
`feedback_insert_app` não tem efeito (anon/authenticated sem INSERT na
tabela); o app não depende dela.

## Evidências

- Deno: 5 testes (`_shared/feedback_test.ts`). Flutter: 6 testes
  (`report_problem_sheet_test.dart`); suíte 886 passando.
- Produção: sem token → 401; token inválido → 401.
- 26/12/2026, após o GRANT: teste técnico pelo app (iOS, 2.0) gravado como
  `FB-000001` (tipo `outro`, status `novo`, prioridade `media`, e-mail da
  sessão). Sem anexo e sem `user_name` (metadados do Auth sem nome).
- Responsável confirmou FB-000001 na Central de Feedbacks.
- Nome do remetente: Auth (`full_name` → `name`) e, se vazio, perfil do app
  (`public.user_profiles.full_name` → `display_name`), lidos no servidor.
- 26/12/2026: `FB-000002` (tipo `bug`) com nome do remetente e anexo — JPEG
  de 143 KB em `feedback/app/<user>/<uuid>.jpg` (bucket privado),
  `screenshot_url` = URL assinada.
- Responsável confirmou que a imagem do FB-000002 abre na Central.
- Estado: integração operacional ponta a ponta. QA físico do sheet (BL-14)
  segue pendente.
