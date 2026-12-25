-- Profile & Settings V2 (P1): listas de seguidores / seguindo do Profile HUB.
-- APLICAÇÃO MANUAL pelo responsável (dev = prod). Não aplicar automaticamente.
--
-- Mesma regra de bloqueio de public.follow_counts (20261118000034):
--   * ignora perfis com bloqueio em qualquer direção com p_user;
--   * se quem consulta e p_user têm bloqueio entre si, devolve vazio.
-- Só leitura, sem alteração de tabelas, RLS ou triggers.
-- Rollback: drop function if exists public.follow_list(uuid, text, int);

create or replace function public.follow_list(
  p_user uuid,
  p_kind text,
  p_limit int default 100
)
returns table (user_id uuid, username text, full_name text, avatar_url text,
               followed_at timestamptz)
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  with blocked as (
    select blocked_id as user_id from public.community_blocks where blocker_id = p_user
    union
    select blocker_id from public.community_blocks where blocked_id = p_user
  ),
  viewer_ok as (
    select auth.uid() is not null
       and (auth.uid() = p_user
            or not exists (select 1 from blocked b where b.user_id = auth.uid())) as ok
  ),
  edges as (
    select case when p_kind = 'followers' then f.follower_id else f.followed_id end as other_id,
           f.created_at
    from public.community_follows f
    where (p_kind = 'followers' and f.followed_id = p_user)
       or (p_kind = 'following' and f.follower_id = p_user)
  )
  select p.id, p.username, p.full_name, p.avatar_url, e.created_at
  from edges e
  join public.user_profiles p on p.id = e.other_id
  cross join viewer_ok v
  where v.ok
    and p_kind in ('followers', 'following')
    and not exists (select 1 from blocked b where b.user_id = e.other_id)
  order by e.created_at desc nulls last
  limit least(greatest(coalesce(p_limit, 100), 1), 200);
$$;

revoke all on function public.follow_list(uuid, text, int) from public, anon;
grant execute on function public.follow_list(uuid, text, int) to authenticated;

-- Validação (como usuário autenticado, no app ou via SQL editor com JWT):
--   select count(*) from public.follow_list('<uid>', 'followers', 200);
--   -- deve bater com (select followers from public.follow_counts('<uid>'))
--   -- quando o total for ≤ 200.
