# Profile & Settings V2: guia de aplicação manual (revisão 2 — estabilização)

> **Dev = prod.** Tudo aqui altera produção. Aplicação manual pelo responsável.
> O Claude Code não aplicou nada. Nenhum valor de secret aparece neste guia.
> Substitui a revisão da Rodada 1 (commit `da4eb8f`).

Código integral (sempre a versão do último commit registrado no log):

| Item | Arquivo |
|---|---|
| Migration 040 | `supabase/migrations/20261225000040_follow_list.sql` |
| Migration 041 | `supabase/migrations/20261225000041_notification_preferences.sql` |
| Helper de preferências | `supabase/functions/_shared/notification_preferences.ts` |
| Auth dos Crons | `supabase/functions/_shared/cron_auth.ts` |
| FCM compartilhado | `supabase/functions/_shared/fcm.ts` |
| Corpo dos Crons | `supabase/functions/_shared/reminder_cron.ts` |
| Streak oficial (Admin) | `supabase/functions/_shared/streak.ts` |
| Funções | `enviar-lembrete`, `enviar-hidratacao`, `bldr-club-notifier`, `send-push` (`index.ts`) |
| Testes Deno | `supabase/functions/_shared/notifications_test.ts` (17 testes) |

Diffs: `git diff 61ecfe6~1 -- supabase/functions/<nome>` (produção anterior à
Rodada 1) e `git diff da4eb8f -- supabase/` (Rodada 1 → estabilização).

## Ordem de execução

1. **Migration 035:** não aplicar (já existe em produção; ver §1).
2. Migration **040** (`follow_list`) — SQL Editor.
3. Migration **041** (`notification_preferences`) — SQL Editor.
4. Secrets novos: `CRON_SECRET` e, só durante a transição,
   `CRON_AUTH_TRANSITION=true`. `NOTIFICATION_PREFS_COMPAT` **não** é
   necessário se a 041 já estiver aplicada.
5. Deploy das 4 funções (CLI, §5).
6. Atualizar os 2 Crons para enviar `x-cron-secret` (§6), validar, remover
   `CRON_AUTH_TRANSITION`.
7. Handoff do BLDR Admin (§8) — sem mudança obrigatória de contrato.

Cada passo tem rollback próprio. O app publicado continua funcionando em
qualquer ponto da sequência (com estados "indisponível").

## 1. Migration 035 (bio e cidade) — não reaplicar

Confirmado pelo responsável em produção: colunas `bio` e `city` existem, com
constraints de 160 e 80 caracteres em estado `NOT VALID`, como na migration
original. Não reaplicar e não validar as constraints antigas (`VALIDATE
CONSTRAINT` exigiria analisar as linhas existentes antes). O app limita a bio
a 160 (`kProfileBioMaxLength`), coerente com a constraint.

Validação pelo app: Editar Perfil → bio → Salvar → reabrir o HUB.

## 2. Migration 040 — `follow_list` (revisão 2)

**Finalidade:** listas de seguidores/seguindo do Profile HUB com bloqueios,
privacidade e paginação.

**Dependências (confirmadas no repositório):**
`public.community_follows(follower_id, followed_id, created_at)` (migration
`20260829000009`), `public.community_blocks(blocker_id, blocked_id)`
(`20260830000019`), `user_profiles.display_name/photo_visibility`
(`20260805120000`). Compatível com `follow_counts` (`20261118000034`), que não
muda. A revisão 1 deste guia citava `follows`/`user_blocks`: nomes errados,
corrigidos.

**Segurança:** `SECURITY DEFINER` porque a RLS de `community_blocks` só mostra
os bloqueios do próprio usuário, e a lista precisa considerar bloqueios feitos
por terceiros contra quem consulta. `search_path = pg_catalog, public`. Exige
`auth.uid()`; `EXECUTE` revogado de `PUBLIC` e `anon`, concedido só a
`authenticated`. Devolve apenas `user_id, username, display_name` (nome
público: apelido quando definido, senão nome completo), `avatar_url` (só com
foto pública) e `followed_at`.

**Bloqueios:** solicitante × titular (lista vazia); titular × cada usuário e
solicitante × cada usuário (o usuário some da lista).

**Paginação:** keyset em `(created_at desc, user_id desc)`; `p_before_at` e
`p_before_id` = última linha recebida; limite 1–100 (padrão 50). Índice novo
`community_follows_follower_created_idx` (o de `followed_id` já existe).

**Onde:** Dashboard → SQL Editor → colar o arquivo inteiro → Run.

**Impacto em dados:** nenhum. Cria um índice (bloqueio breve de escrita em
`community_follows`) e substitui a função (a assinatura da Rodada 1 é
removida; ela nunca foi aplicada).

**Verificação (resultado esperado ao lado):**

```sql
select proname, prosecdef, proconfig from pg_proc where proname = 'follow_list';
-- 1 linha; prosecdef = true; proconfig = {search_path=pg_catalog, public}
select has_function_privilege('anon','public.follow_list(uuid,text,int,timestamptz,uuid)','execute');          -- false
select has_function_privilege('authenticated','public.follow_list(uuid,text,int,timestamptz,uuid)','execute'); -- true
select indexname from pg_indexes where indexname = 'community_follows_follower_created_idx';                   -- 1 linha
select count(*) from public.follow_list('<uid>', 'followers');  -- 0 no SQL Editor (sem JWT)
```

No app (logado): HUB → Seguidores → a lista carrega; com mais de 50
seguidores, rolar até o fim carrega a página seguinte.

**Rollback:** `drop function if exists public.follow_list(uuid, text, int,
timestamptz, uuid); drop index if exists
public.community_follows_follower_created_idx;` — o app volta a mostrar
"Lista indisponível".

**Diferença com `follow_counts` (proposta, não aplicada):** o contador não
desconta usuários com bloqueio com **quem consulta**; a lista desconta. Para o
dono do perfil os números batem. Ajuste proposto: o mesmo `viewer_blocks` em
`follow_counts`. Impacto: o visitante veria contadores menores em perfis onde
bloqueou ou foi bloqueado por seguidores; nenhuma tela depende do valor exato.
Aguardando decisão.

## 3. Migration 041 — `notification_preferences` (revisão 2)

**Finalidade:** 6 categorias (Treino, Descanso, Progresso, Comunidade,
Hidratação, HAVOK). O controle geral continua em
`user_profiles.notifications_enabled`; desligá-lo não apaga as categorias.

**Segurança:** RLS; select/insert/update só da própria linha; `revoke all …
from public, anon, authenticated` seguido de `grant select, insert, update …
to authenticated` (sem `DELETE`/`TRUNCATE`). `notification_allowed` tem
`search_path` fixo e `EXECUTE` só para `service_role`. Categoria inválida →
`false`; sem linha → padrão ligado; controle geral aplicado. `updated_at`
mantido por trigger.

**Impacto em dados:** só cria objetos; nenhum dado existente muda.

**Verificação:**

```sql
select count(*) from public.notification_preferences;                                         -- 0
select public.notification_allowed('<uid>', 'workout');   -- = notifications_enabled do usuário
select public.notification_allowed('<uid>', 'marketing'); -- false
select has_table_privilege('anon','public.notification_preferences','select');               -- false
select has_table_privilege('authenticated','public.notification_preferences','delete');      -- false
select has_table_privilege('authenticated','public.notification_preferences','truncate');    -- false
select has_function_privilege('authenticated','public.notification_allowed(uuid,text)','execute'); -- false
select tgname from pg_trigger where tgname = 'notification_preferences_touch';               -- 1 linha
```

No app: Configurações → Notificações → as 6 categorias ficam ativas e
persistem ao reabrir.

**Rollback (preserva dados):** voltar as funções (§5) → `drop function
notification_allowed` → manter a tabela, ou renomeá-la para
`notification_preferences_backup_<data>` e revogar de `authenticated`. Usar
`drop table` só se `count(*) = 0`.

## 4. Comportamento definitivo das notificações

| Estado | Comportamento | Onde |
|---|---|---|
| Infra ainda não implantada (tabela ausente) | Só com `NOTIFICATION_PREFS_COMPAT=true`: envia pelo controle geral, com aviso no log. Sem a flag: suspende o envio opcional | `_shared/notification_preferences.ts` |
| Usuário sem linha | Todas as categorias ligadas | helper + `notification_allowed` |
| Categoria desligada | Não envia | helper |
| Controle geral desligado | Não envia opcionais; categorias preservadas | helper + app (o token FCM é apagado ao desligar) |
| Falha de consulta com a tabela existente | Suspende só o lote afetado (nunca libera todos) | helper |
| Categoria inválida | Erro explícito (`InvalidCategoryError`; 400 no `send-push`; `false` no SQL) | helper |
| Essencial/transacional (auth, segurança, Live Activity) | Não passa pelo filtro | — |

**Descanso (local):** preferência espelhada por usuário em `SharedPreferences`
(`bldr.notifications.rest_allowed.<uid>`). É relida a cada login ou troca de
conta (`NotificationPreferencesSync`), sem precisar abrir o sheet. Desligar
cancela o descanso já agendado. A chave global da Rodada 1 é removida na
primeira escrita. Active Workout, Rest Timer e Live Activities não foram
alterados.

**HAVOK:** não existe emissor de push HAVOK hoje (nenhuma função envia FCM
com essa categoria; `gerar-insight-havok` só grava dados). A preferência é
salva e respeitada pelo `send-push` quando o Admin enviar `category: "havok"`.
Integração futura: o emissor chama `filterByCategory(…, 'havok')`.

## 5. Edge Functions — deploy

**Recomendado: CLI** (empacota `../_shared/` automaticamente):

```bash
supabase functions deploy enviar-lembrete --project-ref <ref>
```

```bash
supabase functions deploy enviar-hidratacao --project-ref <ref>
```

```bash
supabase functions deploy bldr-club-notifier --project-ref <ref>
```

```bash
supabase functions deploy send-push --project-ref <ref>
```

**Dashboard:** o editor não resolve imports `../_shared/…` entre funções.
Alternativa sem duplicar regra: no editor da função, criar `_shared/` com
cópia exata dos arquivos usados e trocar `../_shared/` por `./_shared/` só
nessa cópia. A fonte da verdade continua sendo o repositório; reimplantar pela
CLI assim que possível.

**Autenticação:**

| Função | verify_jwt do gateway | Auth no handler |
|---|---|---|
| `enviar-lembrete`, `enviar-hidratacao` | manter como hoje | `x-cron-secret` = `CRON_SECRET` |
| `bldr-club-notifier` | manter | `Authorization: Bearer <BLDR_CLUB_WEBHOOK_SECRET>` (tempo constante) |
| `send-push` | manter | `Authorization: Bearer <GESTAO_WEBHOOK_SECRET>` (tempo constante) |

**Secrets por nome (sem valores):** `FCM_PROJECT_ID`, `FCM_CLIENT_EMAIL`,
`FCM_PRIVATE_KEY` (Crons e club-notifier); `FIREBASE_PROJECT_ID`,
`FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY` (send-push, nomes
preservados); `BLDR_CLUB_WEBHOOK_SECRET`; `GESTAO_WEBHOOK_SECRET`;
`CRON_SECRET` (novo, ≥ 16 caracteres); `CRON_AUTH_TRANSITION` (temporário);
`NOTIFICATION_PREFS_COMPAT` (opcional, temporário); `SUPABASE_URL` e
`SUPABASE_SERVICE_ROLE_KEY` (padrão da plataforma — ver B13).

**Mudanças por função (vs. produção anterior):**

- **Crons:** autenticação obrigatória; leitura paginada (antes parava nos
  1.000 primeiros perfis do PostgREST); categoria; dedupe de token;
  concorrência 25; remoção só de tokens com evidência (`UNREGISTERED` ou
  token inválido); status 502 quando todos os envios falham; erros sem vazar o
  corpo do FCM. Payload e textos idênticos.
- **bldr-club-notifier:** classificação pelos tipos reais (`action_type`
  primeiro, `type` depois; tabela no helper); JSON inválido → 400; falha do
  FCM → `success:false` (502) e token inválido removido; registro interno
  intocado; `data.type`, `notification_type` e `action_data` iguais.
- **send-push:** contrato preservado (resposta ganha `muted` e `suspended`);
  validação de `title`/`body`/`target`, de JSON e de categoria (400);
  paginação; dedupe; concorrência 50; controle geral também no modo `user`
  (mudança comunicada no §8); falha de autenticação do FCM → 502; log em
  `push_notifications_log` mantido. **`min_streak` corrigido:** antes contava
  registros de treino em 60 dias (bug preexistente, confirmado em
  `61ecfe6~1`); agora usa a regra oficial (dias consecutivos até hoje, no fuso
  do usuário, pessoal + Club).

**Validação após deploy** (sem disparo em massa):

1. `send-push` modo `user` para a própria conta de teste → `sent: 1`.
2. A mesma chamada com `category: "workout"` depois de desligar Treino no app
   → `sent: 0, muted: 1`.
3. `category: "xyz"` → 400.
4. Inserir uma notificação de teste em `bldr_club.notifications` para a conta
   de teste → o push chega e o toque abre o destino.
5. Crons: §6.

**Rollback:** `git show 61ecfe6~1:supabase/functions/<nome>/index.ts` e
redeploy. As versões antigas dos Crons não exigem secret, então o rollback é
seguro em qualquer momento.

## 6. Crons — autenticação

A periodicidade atual está no Dashboard (não versionada no repositório).
**Não alterar o horário.** Sequência segura:

1. Gerar `CRON_SECRET` e cadastrá-lo em Edge Functions → Secrets, junto com
   `CRON_AUTH_TRANSITION=true`.
2. Deploy das funções (§5). Com a flag, o Cron atual (sem header) continua
   funcionando; um header errado já é recusado.
3. Guardar o mesmo valor no Vault, pelo SQL Editor:
   `select vault.create_secret('<valor>', 'cron_secret');` (não registrar o
   valor em arquivo algum).
4. Atualizar cada job mantendo o horário e acrescentando o header:

```sql
-- Job atual: select jobid, jobname, schedule, command from cron.job;
select cron.alter_job(
  job_id := <jobid>,
  command := $cmd$
    select net.http_post(
      url := '<SUPABASE_URL>/functions/v1/enviar-lembrete',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-cron-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')
      ),
      body := '{}'::jsonb
    );
  $cmd$
);
```

   Repetir para `enviar-hidratacao`. Se o job atual tiver a chave de serviço
   comprometida escrita no comando, ver B13: movê-la para o Vault, sem
   copiá-la para outro lugar.
5. Teste manual: rodar o mesmo `net.http_post` → 200 com `total`/`sucessos`.
6. Remover `CRON_AUTH_TRANSITION`. Chamada sem header passa a receber 401.
   Estado definitivo.

**Desativação/rollback:** `select cron.unschedule(<jobid>)` pausa o envio;
recolocar `CRON_AUTH_TRANSITION=true` reabre a transição.

## 7. Webhook do Club

`bldr_club.notifications` → Database Webhook (migration
`20260829000016_proposal_secure_notification_webhook.sql`) com
`Authorization: Bearer <BLDR_CLUB_WEBHOOK_SECRET>`. Teste: §5, item 4.

> **Correção (rev. 3, consulta somente leitura de 25/12/2026):** em produção o
> trigger `send-bldr-push` é um Database Webhook do Dashboard
> (`supabase_functions.http_request`) com header `Authorization: Bearer …`
> estático; a função `bldr_club.send_notification_webhook` (migration 016) e o
> secret `BLDR_CLUB_WEBHOOK_SECRET` (Edge e Vault) **não existem**. Ver §9.

## 8. Handoff — BLDR Admin (Gerenciador de Notificações)

Nenhuma alteração obrigatória no repositório do Admin.

- Entrada inalterada: `{ title, body, type?, category?, action_data?, target }`.
- Saída: mesmos campos + `muted` e `suspended` (podem ser ignorados).
- **Mudanças de comportamento a comunicar:**
  1. o modo `user` agora respeita o controle geral do usuário (antes ignorava);
  2. `category` inválida retorna 400 (antes era ignorada);
  3. `min_streak` passa a significar dias consecutivos até hoje (antes contava
     treinos em 60 dias): segmentos com `min_streak` vão encolher;
  4. HTTP 502 quando todos os envios falham.
- Recomendado no Admin (opcional): seletor com as 6 categorias e exibição de
  `muted`/`suspended`.
- Transição: as mudanças valem a partir do deploy do `send-push`; o Admin
  atual continua compatível.
- Validação: itens 1–3 do §5, feitos pelo próprio Admin.

## Riscos

- `send-feedback` (DNS do Admin antigo): pendência adiada por decisão do
  responsável; não alterada.
- A chave de serviço comprometida (B13) continua sendo o
  `SUPABASE_SERVICE_ROLE_KEY` das funções até a rotação; o código lê só do
  ambiente e não precisa mudar na rotação.
- Remoção de token só com evidência; erros genéricos de payload não removem.

## 9. Implantação pela Supabase CLI (rev. 3 — método preferencial)

A CLI passa a ser o método preferencial de deploy das Edge Functions. O
Dashboard Bundle (ZIP da estabilização) fica como contingência.

### 9.1 Estado verificado (25/12/2026, somente leitura)

| Item | Estado |
|---|---|
| CLI | v3.2.0 (há v3.8.0). `--project-ref` emite aviso de depreciação (v4 usa `--remote`). |
| Autenticação / vínculo | OK — `BLDR APP` `vhxwujoymxkxyiognual` (não confundir com `CRM`/`SISTEMA`). |
| Histórico de migrations | Só 6 entradas remotas antigas; tudo de 2026 foi aplicado à mão. **Não usar** `db push` / `migration up` / `repair`. |
| 040 / 041 / 042 | Não aplicadas (`follow_list`, `notification_preferences`, `public_identity` ausentes). |
| Crons | `1` "Lembrete diário de treino" `0 9 * * *`; `2` "Hidrate-se!" `0 0,12,14,16,18,20,22 * * *`. Sem `Authorization` e sem `x-cron-secret`. |
| `verify_jwt` remoto | `enviar-lembrete`/`enviar-hidratacao` = **false** (o `config.toml` dizia true — corrigido para false nesta revisão, senão o deploy pela CLI quebraria os jobs). `bldr-club-notifier`/`send-push` = false. |
| Secrets existentes (nomes) | `FCM_*`, `FIREBASE_*`, `GESTAO_WEBHOOK_SECRET`, `SUPABASE_*`. **Faltam:** `CRON_SECRET`, `CRON_AUTH_TRANSITION`, `BLDR_CLUB_WEBHOOK_SECRET`. |
| CLI x `timeout_seconds` | v3.2 ignora a chave (`send-push` 120 s). Atualizar a CLI antes do deploy de `send-push` ou aceitar o timeout padrão. |

### 9.2 Ordem definitiva

1. **SQL Editor, uma por vez:** 040 → 041 → 042. Rodar as verificações do fim
   de cada arquivo. (Nenhuma depende de outra; a ordem só facilita o rollback.)
2. **Secrets** (valores fortes, ≥ 32 bytes, gerados localmente; nunca em
   chat, documento ou commit): arquivo temporário **fora do repositório**,
   apagado logo depois.
   ```bash
   supabase secrets set --env-file /caminho/fora/do/repo/novos.env --project-ref vhxwujoymxkxyiognual
   ```
   Conteúdo do arquivo: `CRON_SECRET`, `CRON_AUTH_TRANSITION=true`,
   `BLDR_CLUB_WEBHOOK_SECRET`. Conferir só os nomes com `supabase secrets list`.
3. **Webhook do Club** (Dashboard → Database → Webhooks → `send-bldr-push`):
   trocar o header para `Authorization: Bearer <BLDR_CLUB_WEBHOOK_SECRET>`.
   Fazer antes do deploy: a versão nova recusa qualquer outro valor.
4. **Deploy, uma função por vez** (o `config.toml` define o `verify_jwt`;
   nunca `--no-verify-jwt` global, nunca deploy sem nome):
   ```bash
   supabase functions deploy enviar-lembrete --project-ref vhxwujoymxkxyiognual
   supabase functions deploy enviar-hidratacao --project-ref vhxwujoymxkxyiognual
   supabase functions deploy bldr-club-notifier --project-ref vhxwujoymxkxyiognual
   supabase functions deploy send-push --project-ref vhxwujoymxkxyiognual
   ```
   Conferir `supabase functions list` → `verify_jwt` = false nas quatro.
5. **Crons:** `cron.alter_job` (§6) só acrescentando `x-cron-secret` lido do
   Vault (`vault.create_secret(<valor>, 'cron_secret')`). Horários inalterados.
6. **Validação** (§9.3). Após uma execução agendada bem-sucedida de cada job:
   `supabase secrets unset CRON_AUTH_TRANSITION --project-ref vhxwujoymxkxyiognual`.

### 9.3 Validação sem disparo em massa

- Crons: chamada sem header → 200 durante a transição; header errado → 401;
  após remover a flag, sem header → 401. Não chamar com o header correto à mão
  (enviaria a todos) — aguardar a execução agendada e ler os logs.
- `bldr-club-notifier`: POST sem `Authorization` → 401; evento real do Club
  (uma notificação de teste para a conta do responsável) → push entregue.
- `send-push`: pelo Admin, envio para um único usuário de teste; categoria
  inválida → 400; resposta com `muted`/`suspended`.
- 042: `public_identity`/`search_public_profiles` como usuário logado;
  feed com `feed_visible=false` numa conta de teste.

### 9.4 Rollback

- Função: redeploy da versão anterior a partir do commit `61ecfe6~1`
  (`git worktree` temporário + `supabase functions deploy <nome>`), ou o
  Dashboard Bundle anterior.
- Crons: recolocar `CRON_AUTH_TRANSITION=true` (efeito imediato) ou
  `cron.alter_job` com o comando anotado antes.
- Webhook: restaurar o header anterior no Dashboard (anotar antes de trocar).
- Migrations: blocos de rollback no fim de cada arquivo (não destrutivos).

### 9.5 Execução (25/12/2026)

Passos 1–5 do §9.2 **executados** (detalhe e comandos em
`IMPLEMENTATION_LOG.md`, rev. 1.2 + adendo). Pendente: passo 6 — remover
`CRON_AUTH_TRANSITION` depois de uma execução agendada bem-sucedida de cada
job (BL-17). Também publicadas: `garmin-auth`, `garmin-activities` (043) e
`delete-user-account` (P7). Rollback do webhook: header anterior guardado
fora do repositório até a validação; depois disso, restaurar = gerar novo
secret.

Passo 6 executado em 25/12/2026: execução agendada validada nos logs (200, sem aviso de transição); `CRON_AUTH_TRANSITION` removida; sem header → 401 em `enviar-lembrete` e `enviar-hidratacao`. Rollback: `supabase secrets set CRON_AUTH_TRANSITION=true`.

## Suporte — Feedback no Admin novo (25/12/2026)

Sheet v2 Relatar problema (158:128) nas três opções de Suporte; `send-feedback`
v17 grava em `public.feedback` do Admin novo com secrets próprios
(`ADMIN_FEEDBACK_*`), sessão validada no servidor e anexo no bucket privado
do Admin. Detalhes: `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md`.
Pendente: teste ponta a ponta autenticado e exibição na Central (BL-02).
