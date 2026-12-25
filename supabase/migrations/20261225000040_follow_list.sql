-- Profile & Settings V2: listas de seguidores / seguindo do Profile HUB.
-- Revisão 2 (estabilização da Rodada 1). Substitui a versão da Rodada 1,
-- que nunca foi aplicada em produção.
-- APLICAÇÃO MANUAL pelo responsável (dev = prod). Não aplicar automaticamente.
--
-- Depende de:
--   * public.community_follows (20260829000009): follower_id, followed_id, created_at
--   * public.community_blocks  (20260830000019): blocker_id, blocked_id
--   * public.user_profiles: username, full_name, avatar_url, display_name,
--     photo_visibility (20260805120000)
--   * compatível com public.follow_counts (20261118000034), que não é alterada.
--
-- Por que SECURITY DEFINER: community_blocks só deixa cada usuário ler os
-- próprios bloqueios (RLS). Para esconder quem bloqueou o titular da lista ou
-- quem consulta, a função precisa ler bloqueios dos dois lados. Ela devolve
-- apenas a identidade pública (abaixo), nunca linhas de community_blocks.
--
-- Regras:
--   * Só usuário autenticado (auth.uid() não nulo). anon e PUBLIC sem EXECUTE.
--   * Bloqueio entre quem consulta e o titular (qualquer direção): lista vazia.
--   * Some da lista quem tem bloqueio (qualquer direção) com o titular.
--   * Some da lista quem tem bloqueio (qualquer direção) com quem consulta.
--   * Identidade pública: se o usuário definiu apelido (display_name), o nome
--     devolvido é o apelido e o nome completo não sai. Sem apelido, sai o
--     full_name (como já acontece na Comunidade).
--   * Foto: só sai com photo_visibility = 'public' ou quando a linha é o
--     próprio usuário que consulta. 'squad' não sai nas listas (elas não são
--     contexto de squad).
--   * Paginação por cursor (keyset): ordem created_at desc, user_id desc.
--     Passe o created_at e o user_id da última linha para a página seguinte.
--     Sem duplicatas nem saltos entre páginas, mesmo com novos follows.
--
-- Diferença conhecida com follow_counts: o contador não desconta quem tem
-- bloqueio com QUEM CONSULTA (só com o titular). Para o próprio dono do
-- perfil os dois batem. Proposta de ajuste em
-- docs/profile/INFRASTRUCTURE_DEPLOYMENT_GUIDE.md (não aplicada aqui).

drop function if exists public.follow_list(uuid, text, int);

create index if not exists community_follows_follower_created_idx
  on public.community_follows (follower_id, created_at desc);
-- (followed_id, created_at desc) já existe: community_follows_followed_created_idx.

create or replace function public.follow_list(
  p_user uuid,
  p_kind text,
  p_limit int default 50,
  p_before_at timestamptz default null,
  p_before_id uuid default null
)
returns table (user_id uuid, username text, display_name text,
               avatar_url text, followed_at timestamptz)
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  with me as (select auth.uid() as id),
  owner_blocks as (
    select blocked_id as user_id from public.community_blocks where blocker_id = p_user
    union
    select blocker_id from public.community_blocks where blocked_id = p_user
  ),
  viewer_blocks as (
    select blocked_id as user_id from public.community_blocks, me where blocker_id = me.id
    union
    select blocker_id from public.community_blocks, me where blocked_id = me.id
  ),
  allowed as (
    select me.id is not null
       and p_kind in ('followers', 'following')
       and (me.id = p_user
            or not exists (select 1 from owner_blocks b where b.user_id = me.id)) as ok
    from me
  ),
  edges as (
    select f.follower_id as other_id, f.created_at
    from public.community_follows f
    where p_kind = 'followers' and f.followed_id = p_user
    union all
    select f.followed_id, f.created_at
    from public.community_follows f
    where p_kind = 'following' and f.follower_id = p_user
  )
  select
    p.id,
    p.username,
    coalesce(nullif(btrim(p.display_name), ''), p.full_name),
    case when p.photo_visibility = 'public' or p.id = (select id from me)
         then p.avatar_url end,
    e.created_at
  from edges e
  join public.user_profiles p on p.id = e.other_id
  cross join allowed a
  where a.ok
    and not exists (select 1 from owner_blocks b where b.user_id = e.other_id)
    and not exists (select 1 from viewer_blocks b where b.user_id = e.other_id)
    and (p_before_at is null
         or (e.created_at, e.other_id) < (p_before_at, coalesce(p_before_id, 'ffffffff-ffff-ffff-ffff-ffffffffffff'::uuid)))
  order by e.created_at desc, e.other_id desc
  limit least(greatest(coalesce(p_limit, 50), 1), 100);
$$;

revoke all on function public.follow_list(uuid, text, int, timestamptz, uuid)
  from public, anon;
grant execute on function public.follow_list(uuid, text, int, timestamptz, uuid)
  to authenticated;

-- Verificação (SQL Editor, como postgres):
--   select proname, prosecdef, proconfig from pg_proc where proname = 'follow_list';
--     -- prosecdef = true; proconfig = {search_path=pg_catalog, public}
--   select has_function_privilege('anon',
--     'public.follow_list(uuid,text,int,timestamptz,uuid)', 'execute');  -- false
--   select has_function_privilege('authenticated',
--     'public.follow_list(uuid,text,int,timestamptz,uuid)', 'execute');  -- true
--   -- Sem JWT (SQL Editor) auth.uid() é nulo → 0 linhas:
--   select count(*) from public.follow_list('<uid>', 'followers');      -- 0
--
-- Rollback (só leitura, sem dados):
--   drop function if exists public.follow_list(uuid, text, int, timestamptz, uuid);
--   drop index if exists public.community_follows_follower_created_idx;
