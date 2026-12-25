# Profile & Settings V2: guia de aplicação manual (Rodada 1)

> **Dev = Prod.** `dart_defines.dev.json` e `dart_defines.release.json` apontam
> para o mesmo projeto Supabase. Toda etapa abaixo altera **produção**. Nada aqui
> foi aplicado pelo Claude Code: cada passo espera a execução e a confirmação do
> responsável.
>
> Nenhum arquivo deste guia contém chave ou token. Os secrets são citados só
> pelo nome.

## Ordem de execução

| # | Item | Onde | Depende de | Pode esperar? |
|---|---|---|---|---|
| 1 | `20261118000035_user_profiles_bio_city.sql` | SQL Editor | — | Sim. Enquanto isso a bio fica desabilitada no Editar Perfil, com aviso. |
| 2 | `20261225000040_follow_list.sql` | SQL Editor | `follows`, `user_blocks` (já existem) | Sim. Enquanto isso as listas mostram "ainda não disponível". |
| 3 | `20261225000041_notification_preferences.sql` | SQL Editor | `user_profiles.notifications_enabled` | Sim. Enquanto isso as categorias aparecem desabilitadas; o controle geral funciona. |
| 4 | Deploy das Edge Functions alteradas | `supabase functions deploy <nome>` | 3 (sem 3, o filtro não bloqueia nada) | Sim. |

Não aplicar `20261117000032`. Não tocar na policy "Permitir Leitura CRM".

---

## 1. Bio (migration existente 035)

**Antes:** confirme se a coluna já existe.

```sql
select column_name from information_schema.columns
 where table_schema = 'public' and table_name = 'user_profiles'
   and column_name in ('bio', 'city');
```

- Se a consulta devolver as duas linhas, **pule** este passo.
- Se não, execute o arquivo inteiro.

**Resultado esperado:** as colunas `bio` e `city` passam a existir, com os checks `<= 160` e `<= 80` marcados `NOT VALID`.

**Validação:** repita a consulta acima e confirme que devolve as duas linhas. Depois:
- abra Editar Perfil no app;
- confirme que o campo Bio está habilitado e mostra o contador "n / 160".

**Rollback** (perde as bios gravadas):

```sql
alter table public.user_profiles
  drop constraint if exists user_profiles_bio_length,
  drop constraint if exists user_profiles_city_length,
  drop column if exists bio, drop column if exists city;
```

**Risco:** baixo. A operação é aditiva.

## 2. Lista de seguidores/seguindo (`follow_list`)

**Execute:** `supabase/migrations/20261225000040_follow_list.sql`.

**O que faz:**
- Cria a RPC `security definer` com `search_path` fixo.
- Aplica a mesma regra de bloqueio de `follow_counts`.
- Limita o resultado a 1..200 linhas.
- Só a role `authenticated` pode executar.

**Validação:**

```sql
select proname, prosecdef from pg_proc where proname = 'follow_list';      -- 1 linha, prosecdef = true
select has_function_privilege('anon', 'public.follow_list(uuid,text,int)', 'execute'); -- false
```

No app, toque em Seguidores no HUB e confirme que a lista aparece.

**Rollback:** `drop function if exists public.follow_list(uuid, text, int);`

**Risco:** baixo.
- A função expõe só username, nome, avatar e data do follow, dados que já são públicos no perfil social.
- Respeita bloqueios nos dois sentidos.

## 3. Preferências de notificação

**Execute:** `supabase/migrations/20261225000041_notification_preferences.sql`.

**O que faz:**
- Cria a tabela `notification_preferences` com uma linha por usuário e 6 colunas booleanas (padrão `true`).
- Ativa RLS: o dono pode select, insert e update. Não há policy de delete.
- Cria `notification_allowed(uid, category)`, executável só pela role `service_role`.

**Validação:**

```sql
select relrowsecurity from pg_class where relname = 'notification_preferences'; -- true
select policyname from pg_policies where tablename = 'notification_preferences'; -- 3 policies
select public.notification_allowed('<uid de teste>', 'workout');               -- igual a notifications_enabled
```

No app, em Configurações > Notificações:
- as 6 categorias ficam habilitadas;
- desligue Hidratação, feche e reabra o sheet, e confirme que continua desligada.

**Rollback:**

```sql
drop function if exists public.notification_allowed(uuid, text);
drop table if exists public.notification_preferences;
```

O app volta sozinho ao modo "categorias indisponíveis".

**Risco:** baixo. Sem linha na tabela, o comportamento é o atual (tudo ligado).

## 4. Edge Functions (filtro por categoria)

Arquivos alterados só no repositório:

| Função | Categoria | Mudança |
|---|---|---|
| `enviar-lembrete` | workout | `select id, fcm_token`, depois `filterByCategory` |
| `enviar-hidratacao` | hydration | idem |
| `bldr-club-notifier` | por tipo (`categoryForClubType`) | Respeita também `notifications_enabled` (antes ignorava). A notificação continua salva na central; só o push deixa de sair. |
| `send-push` | parâmetro `category` (opcional) | Sem `category`, nada muda. Com `category`, remove quem desligou a categoria; no modo `user`, respeita também o controle geral. |
| `_shared/notification_preferences.ts` | — | Novo helper. Se a tabela não existir ou a consulta falhar, **não bloqueia** (fail-open, mantém o comportamento atual). |

**Deploy:**

```bash
supabase functions deploy enviar-lembrete
supabase functions deploy enviar-hidratacao
supabase functions deploy bldr-club-notifier
supabase functions deploy send-push
```

O CLI inclui `_shared/` no bundle automaticamente.

**Secrets usados** (já existentes; nenhum novo):
- `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`
- `FCM_PROJECT_ID`, `FCM_CLIENT_EMAIL`, `FCM_PRIVATE_KEY`
- `FIREBASE_*` (send-push)
- `BLDR_CLUB_WEBHOOK_SECRET`, `GESTAO_WEBHOOK_SECRET`

> **B13:** essas funções usam `SUPABASE_SERVICE_ROLE_KEY`, a chave comprometida.
> Depois da rotação (fim do rebranding), basta atualizar o secret; o código não
> muda. Ver `B13_DEPENDENCY_REGISTER.md`.

**Validação:**
1. Com um usuário de teste, desligue Hidratação no app.
2. Rode `enviar-hidratacao` manualmente.
3. Confirme que esse usuário não recebe e os demais recebem.
4. Nos logs da função, `notification_preferences indisponível` **não** deve aparecer.

**Rollback:** fazer o deploy da versão anterior de cada função (`git show 61ecfe6~1:supabase/functions/<nome>/index.ts`).

**Riscos conhecidos, não alterados nesta rodada:**
- `enviar-lembrete` e `enviar-hidratacao` não validam quem as chama: qualquer pessoa com a URL dispara push para todos. A correção recomendada é exigir um secret de cron no header; ela depende de alterar o Cron (ação reservada ao responsável).
- `send-feedback` só verifica se o header Authorization está presente.
- `send-push` no modo `segment` com `category` consulta a tabela inteira de quem desligou a categoria, o que é aceitável no volume atual.

## Notificação local (Descanso)

Não depende de servidor.
- `NotificationService.scheduleRestNotification` passa a consultar um espelho local (`SharedPreferences`, chave `bldr.notifications.rest_allowed`).
- O espelho é gravado sempre que as preferências são lidas ou alteradas.
- O padrão é liberado.
- `active_workout_screen.dart` não foi alterado.

## Transacional vs. opcional

- **Opcionais** (respeitam o controle geral e a categoria): lembretes de treino, descanso e timers, progresso e conquistas, comunidade, hidratação, HAVOK.
- **Transacionais** (não passam pelo filtro): Live Activity do treino em andamento, e-mails de autenticação e segurança, avisos de assinatura das lojas.
- O BLDR Admin decide por envio: sem `category`, o envio é tratado como antes.
