-- Profile & Settings V2 — estabilização final: privacidade operacional.
-- APLICAÇÃO MANUAL pelo responsável (dev = prod), individualmente pelo SQL
-- Editor. Não usar `supabase db push` (histórico remoto não reconciliado).
--
-- Depende de:
--   * public.user_profiles: username, full_name, display_name, avatar_url,
--     photo_visibility, feed_visible (20260805120000)
--   * public.community_blocks (20260830000019)
--   * public.community_feed + policies feed_read_visible (20260829000015) e
--     feed_hide_blocked_relationships (20260830000019) — não são alteradas.
--   * bldr_club.arena_participants (arena_id, user_id, status)
--   * Independe de 040 e 041 (pode ser aplicada antes ou depois).
--
-- O que faz (preferências de Privacidade V2):
--   1. public.public_identity(uuid[]): fonte única da identidade pública.
--      * nome = apelido (display_name) quando definido; senão full_name.
--        Com apelido, o full_name NÃO sai.
--      * foto = avatar_url somente se photo_visibility = 'public', se a linha
--        é quem consulta, ou se 'squad' e ambos estão ativos na mesma arena.
--        'private' (ou qualquer outro valor) nunca sai para terceiros.
--      * bloqueio em qualquer direção: o usuário não é devolvido.
--   2. public.search_public_profiles(text, int): busca por username e pelo
--      nome público. Com apelido ativo, o full_name não é pesquisável.
--   3. Policy RESTRICTIVE em community_feed: posts 'public' de quem desligou
--      "Aparecer no feed" ficam invisíveis para terceiros. Os posts NÃO são
--      apagados; o próprio autor continua vendo; 'squad' e 'private' não mudam.
--      Religar a preferência devolve os posts ao feed.
--
-- Não altera: ranking_visible / club_ranking / triggers de ranking,
-- follow_list (040), follow_counts, policy "Permitir Leitura CRM".
--
-- Limite conhecido (registrado em STABILIZATION_R1.md §Privacidade):
-- leituras diretas da tabela user_profiles continuam possíveis conforme a RLS
-- atual da tabela. O app passa a consumir apenas estas funções; o fechamento
-- por coluna (revogar full_name/avatar_url de terceiros) depende da revisão
-- do Admin e não está incluído aqui.

-- ── 1. Regras centrais ──────────────────────────────────────────────────────

create or replace function public.public_display_name(
  p_display_name text, p_full_name text)
returns text
language sql
immutable
set search_path = pg_catalog
as $$
  select coalesce(nullif(btrim(p_display_name), ''), p_full_name);
$$;

create or replace function public.can_view_profile_photo(
  p_owner uuid, p_viewer uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select case
    when p_owner is null or p_viewer is null then false
    when p_owner = p_viewer then true
    else coalesce((
      select case up.photo_visibility
        when 'public' then true
        when 'squad' then exists (
          select 1
          from bldr_club.arena_participants a
          join bldr_club.arena_participants b on b.arena_id = a.arena_id
          where a.user_id = p_owner and a.status = 'active'
            and b.user_id = p_viewer and b.status = 'active')
        else false
      end
      from public.user_profiles up where up.id = p_owner), false)
  end;
$$;

-- ── 2. Identidade pública em lote ───────────────────────────────────────────

create or replace function public.public_identity(p_user_ids uuid[])
returns table (user_id uuid, username text, display_name text,
               avatar_url text)
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select up.id,
         up.username,
         public.public_display_name(up.display_name, up.full_name),
         case when public.can_view_profile_photo(up.id, auth.uid())
              then up.avatar_url end
  from public.user_profiles up
  where auth.uid() is not null
    and up.id = any(coalesce(p_user_ids, array[]::uuid[]))
    and not exists (
      select 1 from public.community_blocks b
      where (b.blocker_id = auth.uid() and b.blocked_id = up.id)
         or (b.blocker_id = up.id and b.blocked_id = auth.uid()))
  limit 500;
$$;

-- ── 3. Busca de perfis ──────────────────────────────────────────────────────

create or replace function public.search_public_profiles(
  p_query text, p_limit int default 30)
returns table (user_id uuid, username text, display_name text,
               avatar_url text)
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  with term as (
    select '%' || replace(replace(replace(btrim(coalesce(p_query, '')),
             '\', '\\'), '%', '\%'), '_', '\_') || '%' as pattern,
           length(btrim(coalesce(p_query, ''))) as len)
  select up.id,
         up.username,
         public.public_display_name(up.display_name, up.full_name),
         case when public.can_view_profile_photo(up.id, auth.uid())
              then up.avatar_url end
  from public.user_profiles up, term
  where auth.uid() is not null
    and term.len >= 2
    and up.id <> auth.uid()
    and (up.username ilike term.pattern
         or public.public_display_name(up.display_name, up.full_name)
              ilike term.pattern)
    and not exists (
      select 1 from public.community_blocks b
      where (b.blocker_id = auth.uid() and b.blocked_id = up.id)
         or (b.blocker_id = up.id and b.blocked_id = auth.uid()))
  order by up.username nulls last
  limit greatest(1, least(coalesce(p_limit, 30), 50));
$$;

-- ── 4. Feed: respeitar "Aparecer no feed da comunidade" ─────────────────────

create or replace function public.feed_author_visible(p_author uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  -- Sem linha de perfil: visível (comportamento anterior preservado).
  select coalesce(
    (select up.feed_visible from public.user_profiles up where up.id = p_author),
    true);
$$;

drop policy if exists feed_respects_feed_visible on public.community_feed;
create policy feed_respects_feed_visible
  on public.community_feed as restrictive for select to authenticated
  using (
    visibility <> 'public'
    or user_id = auth.uid()
    or public.feed_author_visible(user_id)
  );

-- ── Permissões ──────────────────────────────────────────────────────────────

revoke all on function public.public_display_name(text, text) from public, anon;
revoke all on function public.can_view_profile_photo(uuid, uuid) from public, anon, authenticated;
revoke all on function public.public_identity(uuid[]) from public, anon;
revoke all on function public.search_public_profiles(text, int) from public, anon;
revoke all on function public.feed_author_visible(uuid) from public, anon;

grant execute on function public.public_display_name(text, text) to authenticated, service_role;
grant execute on function public.can_view_profile_photo(uuid, uuid) to service_role;
grant execute on function public.public_identity(uuid[]) to authenticated, service_role;
grant execute on function public.search_public_profiles(text, int) to authenticated, service_role;
grant execute on function public.feed_author_visible(uuid) to authenticated, service_role;

-- ── Verificações (rodar após aplicar; somente leitura) ──────────────────────
-- select proname, prosecdef from pg_proc
--  where proname in ('public_display_name','can_view_profile_photo',
--    'public_identity','search_public_profiles','feed_author_visible');
-- select policyname, permissive from pg_policies
--  where tablename = 'community_feed';   -- feed_respects_feed_visible = RESTRICTIVE
-- -- Como usuário autenticado (app):
-- select * from public.public_identity(array['<uuid>']::uuid[]);
-- select * from public.search_public_profiles('ab', 5);

-- ── Rollback (não destrutivo: nenhum dado é alterado por esta migration) ────
-- drop policy if exists feed_respects_feed_visible on public.community_feed;
-- drop function if exists public.feed_author_visible(uuid);
-- drop function if exists public.search_public_profiles(text, int);
-- drop function if exists public.public_identity(uuid[]);
-- drop function if exists public.can_view_profile_photo(uuid, uuid);
-- drop function if exists public.public_display_name(text, text);
-- Obs.: o app trata ausência de public_identity com fallback seguro (sem foto,
-- nome genérico) — ver PublicIdentityDatasource.
