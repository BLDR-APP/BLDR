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
        'Authorization', <o mesmo valor de Authorization que o job usa hoje, lido do Vault>,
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
`Authorization: Bearer <BLDR_CLUB_WEBHOOK_SECRET>`. Nenhuma alteração no
webhook ou no secret. Teste: §5, item 4.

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
