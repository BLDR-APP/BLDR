import 'package:bldr_fitness/design_system/redacted/bldr_redacted_placeholders.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/design_system/bldr_nav_bar_v3.dart';
import 'package:flutter/material.dart';
import 'package:bldr_fitness/design_system/bldr_challenge_v2_components.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/features/club/domain/repositories/arena_repository.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/challenges_v2/challenges_hub_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/notifications_screen.dart';
import 'package:bldr_fitness/features/community/domain/entities/community_post.dart';
import 'package:bldr_fitness/features/community/domain/repositories/community_feed_repository.dart';
import 'package:bldr_fitness/features/community/presentation/community_profile_search_screen.dart';
import 'package:bldr_fitness/features/community/presentation/hub_v2/community_create_post_sheet_v2.dart';
import 'package:bldr_fitness/features/community/presentation/hub_v2/community_post_tile_v2.dart';
import 'package:bldr_fitness/features/community/presentation/hub_v2/community_squads_tab_v2.dart';
import 'package:bldr_fitness/features/community/presentation/ranking_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Hub da Comunidade v2 (Figma UAUhuDakeseJsEfb8ynv5h — 4:2, 4:57, 4:108).
class ComunidadeScreen extends StatefulWidget {
  /// Mantido por compatibilidade com o dashboard; o mockup não tem "voltar".
  final VoidCallback? onBack;

  const ComunidadeScreen({super.key, this.onBack});

  @override
  State<ComunidadeScreen> createState() => _ComunidadeScreenState();
}

class _ComunidadeScreenState extends State<ComunidadeScreen> {
  late final CommunityFeedRepository _repo;

  // ── Tab state ──────────────────────────────────────────────────────────────
  int _activeTab = 0;

  // ── Explorar / Seguindo: feed compartilhado ────────────────────────────────
  List<CommunityPost> _posts = [];
  static const _feedKey = 'community/feed_first_page';
  bool _loading = true;
  bool _loadingMore = false;
  Failure? _feedError;
  DateTime? _cursor;
  bool _hasMore = true;

  List<CommunityPost> _followingPosts = [];
  bool _followingLoading = true;
  Failure? _followingError;

  // ── Squads ─────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _squads = [];
  bool _squadsLoading = true;
  Failure? _squadsError;
  int _unreadNotifications = 0;

  // ── New posts realtime ──────────────────────────────────────────────────────
  RealtimeChannel? _feedChannel;
  bool _hasNewPosts = false;

  @override
  void initState() {
    super.initState();
    _repo = getIt<CommunityFeedRepository>();
    // Redacted Loading v1.0: revisita mostra a última 1ª página e revalida.
    final cached = getIt<SwrCache>().peek<List<CommunityPost>>(_feedKey);
    if (cached != null && cached.isNotEmpty) {
      _posts = [...cached];
      _loading = false;
    }
    _loadFeed();
    _loadFollowingFeed();
    _loadSquads();
    _loadUnreadNotifications();
    _subscribeFeedRealtime();
  }

  void _subscribeFeedRealtime() {
    final currentUid = Supabase.instance.client.auth.currentUser?.id;
    _feedChannel?.unsubscribe();
    _feedChannel = Supabase.instance.client.channel('community_feed_new_posts')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'community_feed',
        callback: (payload) {
          if (!mounted) return;
          // Only indicate new posts from other users
          final postUserId = payload.newRecord['user_id'] as String?;
          if (postUserId != null &&
              postUserId != currentUid &&
              _activeTab == 0) {
            setState(() => _hasNewPosts = true);
          }
        },
      )
      ..subscribe();
  }

  @override
  void dispose() {
    _feedChannel?.unsubscribe();
    _feedChannel = null;
    super.dispose();
  }

  // ── Feed ───────────────────────────────────────────────────────────────────

  Future<void> _loadFeed({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _posts = [];
        _cursor = null;
        _hasMore = true;
        _feedError = null;
        _loading = true;
        _hasNewPosts = false;
      });
    }
    final firstPage = _cursor == null;
    final result = await _repo.fetchFeed(limit: 20, before: _cursor);
    if (!mounted) return;
    result.fold(
      onSuccess: (posts) => setState(() {
        // 1ª página substitui o snapshot do cache (SWR); as demais anexam.
        if (firstPage) {
          _posts = [...posts];
          getIt<SwrCache>().put(_feedKey, List<CommunityPost>.of(posts),
              ttl: SwrTtl.short);
        } else {
          _posts.addAll(posts);
        }
        if (posts.isNotEmpty) _cursor = posts.last.createdAt;
        _hasMore = posts.length == 20;
        _feedError = null;
        _loading = false;
        _loadingMore = false;
      }),
      onFailure: (failure) => setState(() {
        _feedError = failure;
        _loading = false;
        _loadingMore = false;
      }),
    );
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    await _loadFeed();
  }

  Future<void> _loadFollowingFeed() async {
    setState(() {
      _followingLoading = true;
      _followingError = null;
    });
    final result = await _repo.fetchFollowingFeed();
    if (!mounted) return;
    result.fold(
      onSuccess: (posts) => setState(() {
        _followingPosts = posts;
        _followingLoading = false;
      }),
      onFailure: (failure) => setState(() {
        _followingError = failure;
        _followingLoading = false;
      }),
    );
  }

  void _onScroll(ScrollNotification n) {
    if (n is ScrollUpdateNotification) {
      final m = n.metrics;
      if (m.pixels >= m.maxScrollExtent * 0.85) _loadMore();
    }
  }

  // ── Squads ─────────────────────────────────────────────────────────────────

  Future<void> _loadSquads() async {
    setState(() {
      _squadsLoading = true;
      _squadsError = null;
    });
    final result = await getIt<ArenaRepository>().mySquads();
    if (!mounted) return;
    result.fold(
      onSuccess: (squads) => setState(() {
        _squads = squads;
        _squadsLoading = false;
      }),
      onFailure: (failure) => setState(() {
        _squadsError = failure;
        _squadsLoading = false;
      }),
    );
  }

  Future<void> _loadUnreadNotifications() async {
    final result = await getIt<GetClubNotifications>()(limit: 50);
    if (!mounted) return;
    final notifications = result.valueOrNull;
    if (notifications == null) return;
    setState(() {
      _unreadNotifications = notifications.where((item) => !item.isRead).length;
    });
  }

  // ── Posts ──────────────────────────────────────────────────────────────────

  void _replacePost(CommunityPost post) {
    setState(() {
      for (final list in [_posts, _followingPosts]) {
        final idx = list.indexWhere((p) => p.id == post.id);
        if (idx != -1) list[idx] = post;
      }
    });
  }

  void _removeWhere(bool Function(CommunityPost) test) {
    setState(() {
      _posts.removeWhere(test);
      _followingPosts.removeWhere(test);
    });
  }

  void _followChanged(String userId, bool following) {
    setState(() {
      _posts = [
        for (final p in _posts)
          p.userId == userId ? p.copyWith(isFollowing: following) : p
      ];
      _followingPosts = following
          ? _followingPosts
          : _followingPosts.where((p) => p.userId != userId).toList();
    });
    if (following) _loadFollowingFeed();
  }

  void _openSearch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CommunityProfileSearchScreen()),
    );
    _loadFollowingFeed();
  }

  // ── Build (4:2 / 4:57 / 4:108) ─────────────────────────────────────────────

  Widget _card(CommunityPost post) => CommunityPostTileV2(
        key: ValueKey(post.id),
        post: post,
        onUpdated: _replacePost,
        onDeleted: (p) => _removeWhere((item) => item.id == p.id),
        onAuthorBlocked: (id) => _removeWhere((item) => item.userId == id),
        onFollowChanged: _followChanged,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        floatingActionButton: Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 72, right: 4),
          child: BldrCommunityFab(
            semanticLabel: l10n.comm_create_post,
            onTap: () async {
              final created = await CommunityCreatePostSheetV2.show(context);
              if (created) _loadFeed(refresh: true);
            },
          ),
        ),
        body: Column(
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top),
            _buildHeader(l10n),
            _buildTabRow(l10n),
            if (_hasNewPosts && _activeTab == 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: GestureDetector(
                  onTap: () => _loadFeed(refresh: true),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: BldrCommunityColorsV2.surface,
                      border: Border.all(color: BldrCommunityColorsV2.gold),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(l10n.comm_new_posts,
                        style: BldrCommunityTextV2.cta),
                  ),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: _activeTab,
                children: [
                  _FeedList(
                    storageKey: 'feed',
                    posts: _posts,
                    loading: _loading,
                    loadingMore: _loadingMore,
                    error: _feedError,
                    onScroll: _onScroll,
                    onRefresh: () => _loadFeed(refresh: true),
                    cardBuilder: _card,
                    empty: _FeedMessage(
                      title: l10n.comm_empty_title,
                      body: l10n.comm_empty_body,
                    ),
                  ),
                  _FeedList(
                    storageKey: 'following',
                    posts: _followingPosts,
                    loading: _followingLoading,
                    loadingMore: false,
                    error: _followingError,
                    onRefresh: _loadFollowingFeed,
                    cardBuilder: _card,
                    empty: _FeedMessage(
                      title: l10n.comm_following_empty_title,
                      body: l10n.comm_following_empty_body,
                      action: l10n.comm_following_empty_cta,
                      onAction: _openSearch,
                    ),
                  ),
                  CommunitySquadsTabV2(
                    squads: _squads,
                    loading: _squadsLoading,
                    error: _squadsError,
                    onRefresh: _loadSquads,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          BldrCommunityV2.pageX, 20, BldrCommunityV2.pageX - 4, 0),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(l10n.club_community_title,
                  maxLines: 1, style: BldrCommunityTextV2.title),
            ),
          ),
          BldrCommunityShortcut(
            icon: TablerIcons.search,
            semanticLabel: l10n.comm_shortcut_search,
            onTap: _openSearch,
          ),
          BldrCommunityShortcut(
            icon: TablerIcons.lock,
            semanticLabel: l10n.comm_shortcut_private,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CommunityPrivatePostsScreen(repository: _repo),
              ),
            ),
          ),
          BldrCommunityShortcut(
            icon: TablerIcons.target_arrow,
            semanticLabel: l10n.comm_shortcut_challenges,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChallengesHubScreen()),
            ),
          ),
          BldrCommunityShortcut(
            icon: TablerIcons.trophy,
            semanticLabel: l10n.comm_shortcut_ranking,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RankingScreen())),
          ),
          BldrCommunityShortcut(
            icon: TablerIcons.bell,
            semanticLabel: l10n.comm_shortcut_notifications,
            badge: _unreadNotifications,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
              _loadUnreadNotifications();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabRow(AppLocalizations l10n) {
    final tabs = [
      l10n.comm_tab_explore,
      l10n.comm_tab_following,
      l10n.comm_tab_squads,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          BldrCommunityV2.pageX, 12, BldrCommunityV2.pageX, 0),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: _activeTab == i,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _activeTab = i),
                      child: SizedBox(
                        height: 36,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(tabs[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _activeTab == i
                                    ? BldrCommunityTextV2.tabOn
                                    : BldrCommunityTextV2.tabOff),
                            const SizedBox(height: 8),
                            Container(
                              width: 60,
                              height: 2,
                              decoration: BoxDecoration(
                                color: _activeTab == i
                                    ? BldrCommunityColorsV2.gold
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Container(height: 1, color: BldrCommunityColorsV2.divider),
        ],
      ),
    );
  }
}

typedef _CardBuilder = Widget Function(CommunityPost post);

// ── Lista de posts (Explorar / Seguindo) ─────────────────────────────────────

/// Posts de forma para o redacted (nunca exibidos como dado).
final _placeholderPosts = List.generate(
  3,
  (i) => CommunityPost(
    id: '__placeholder_$i',
    userId: '__placeholder',
    userFullName: 'Atleta BLDR',
    username: 'atleta',
    eventType: CommunityEventType.manual,
    payload: const {'text': 'Treino concluído hoje, foco total na execução.'},
    visibility: 'public',
    createdAt: DateTime(2026),
  ),
);

class _FeedList extends StatelessWidget {
  final List<CommunityPost> posts;
  final bool loading;
  final bool loadingMore;
  final Failure? error;
  final void Function(ScrollNotification)? onScroll;
  final Future<void> Function() onRefresh;
  final _CardBuilder cardBuilder;
  final Widget empty;
  final String storageKey;

  const _FeedList({
    required this.storageKey,
    required this.posts,
    required this.loading,
    required this.loadingMore,
    required this.error,
    required this.onRefresh,
    required this.cardBuilder,
    required this.empty,
    this.onScroll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final err = error;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        onScroll?.call(n);
        return false;
      },
      child: RefreshIndicator(
        color: BldrCommunityColorsV2.gold,
        backgroundColor: BldrCommunityColorsV2.surface,
        onRefresh: onRefresh,
        child: BldrNavScrollSource(child: CustomScrollView(
          key: PageStorageKey('tab_community_$storageKey'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: 22)),
            // Redacted Loading v1.0: 1ª carga mostra posts-placeholder com a
            // forma real do card (inertes: sem toque, sem requisição).
            if (loading && posts.isEmpty)
              SliverToBoxAdapter(
                child: BldrRedacted(
                  loading: true,
                  child: Column(
                    children: [
                      for (final p in _placeholderPosts) cardBuilder(p),
                    ],
                  ),
                ),
              )
            else if (err != null && posts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _FeedMessage(
                  title: l10n.comm_error_title,
                  body: err.message,
                  action: l10n.comm_retry,
                  onAction: onRefresh,
                ),
              )
            else if (posts.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: empty)
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => cardBuilder(posts[i]),
                  childCount: posts.length,
                ),
              ),
            if (loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: BldrCommunityColorsV2.gold, strokeWidth: 2),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(
                child: SizedBox(height: BldrSpacing.navClearance + 40)),
          ],
        )),
      ),
    );
  }
}

/// Estado vazio/erro do feed no visual v2.
class _FeedMessage extends StatelessWidget {
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  const _FeedMessage({
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              textAlign: TextAlign.center,
              style: BldrCommunityTextV2.discoverTitle),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: BldrCommunityTextV2.discoverSub),
          if (action != null) ...[
            const SizedBox(height: 18),
            GestureDetector(
              onTap: onAction,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(BldrCommunityV2.ctaRadius),
                  border:
                      Border.all(color: BldrCommunityColorsV2.gold, width: 0.8),
                ),
                child: Text(action!, style: BldrCommunityTextV2.cta),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Posts privados (tela atual; 121:827 fora do escopo — D12) ────────────────

class CommunityPrivatePostsScreen extends StatefulWidget {
  final CommunityFeedRepository repository;

  const CommunityPrivatePostsScreen({required this.repository});

  @override
  State<CommunityPrivatePostsScreen> createState() => CommunityPrivatePostsScreenState();
}

class CommunityPrivatePostsScreenState extends State<CommunityPrivatePostsScreen> {
  List<CommunityPost> _posts = [];
  bool _loading = true;
  Failure? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.repository.fetchPrivatePosts();
    if (!mounted) return;
    result.fold(
      onSuccess: (posts) => setState(() {
        _posts = posts;
        _loading = false;
      }),
      onFailure: (failure) => setState(() {
        _error = failure;
        _loading = false;
      }),
    );
  }

  void _replace(CommunityPost p) => setState(
      () => _posts = [for (final item in _posts) item.id == p.id ? p : item]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget body;
    if (_loading) {
      body = const BldrRedacted(loading: true, child: BldrRedactedCards(count: 3, height: 220, padding: EdgeInsets.all(BldrCommunityV2.pageX), scrollable: true));
    } else if (_error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(BldrCommunityV2.pageX),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!.message,
                  textAlign: TextAlign.center,
                  style: BldrRankingTextV2.subtitle),
              const SizedBox(height: 16),
              BldrChallengeCta(label: l10n.chal_retry, onTap: _load),
            ],
          ),
        ),
      );
    } else {
      body = RefreshIndicator(
        color: BldrCommunityColorsV2.gold,
        backgroundColor: BldrCommunityColorsV2.surface,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 48),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  BldrCommunityV2.pageX, 20, BldrCommunityV2.pageX, 4),
              child:
                  Text(l10n.priv_recent, style: BldrNotificationTextV2.group),
            ),
            if (_posts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: BldrCommunityV2.pageX, vertical: 32),
                child: Text(l10n.priv_empty,
                    textAlign: TextAlign.center,
                    style: BldrRankingTextV2.subtitle),
              ),
            for (final post in _posts)
              CommunityPostTileV2(
                key: ValueKey(post.id),
                post: post,
                onUpdated: _replace,
                onDeleted: (_) => _load(),
                onAuthorBlocked: (_) => _load(),
                onFollowChanged: (_, __) {},
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  BldrCommunityV2.pageX, 28, BldrCommunityV2.pageX, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.priv_about, style: BldrNotificationTextV2.group),
                  const SizedBox(height: 8),
                  Text(l10n.priv_about_body,
                      style: BldrNotificationTextV2.subtitle),
                ],
              ),
            ),
          ],
        ),
      );
    }
    // Privado continua "Só eu" (D12): sem abas Recebidos/Enviados.
    return BldrBackground(
      v2: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(4, 8, BldrCommunityV2.pageX, 0),
                child: Row(
                  children: [
                    BldrCommunityBackButton(
                        onTap: () => Navigator.maybePop(context)),
                    Expanded(
                      child: Text(l10n.priv_title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrChallengeTextV2.heading),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: BldrCommunityV2.pageX),
                child: Text(l10n.priv_subtitle,
                    style: BldrNotificationTextV2.subtitle),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
