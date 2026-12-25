import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/community/presentation/hub_v2/community_social_profile_screen.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/profile_hub_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Lista de seguidores / seguindo. Cada linha abre o perfil social da
/// Comunidade (reaproveita `CommunitySocialProfileScreen`, que já trata
/// seguir/bloquear). Bloqueios são filtrados no servidor (`follow_list`).
class FollowListScreen extends StatefulWidget {
  final String userId;
  final FollowListKind kind;
  const FollowListScreen({super.key, required this.userId, required this.kind});

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen>
    with SwrStateMixin {
  List<FollowEntry>? _items;
  String? _error;
  bool _hasMore = false;
  bool _loadingMore = false;

  String get _key => 'profile/follow_list/${widget.userId}/${widget.kind.name}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load({bool force = false}) {
    swrLoad<List<FollowEntry>>(
      section: 'list',
      key: _key,
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetFollowList>()(widget.userId, widget.kind),
      onData: (v) {
        _items = v;
        _hasMore = v.length >= kFollowPageSize;
        _error = null;
      },
      onError: (f, had) {
        if (!had) setState(() => _error = f.message);
      },
    );
  }

  /// Próxima página por cursor (última linha). Falha mantém a lista e mostra
  /// toast; o usuário tenta de novo rolando até o fim.
  Future<void> _loadMore() async {
    final items = _items;
    if (!_hasMore || _loadingMore || items == null || items.isEmpty) return;
    setState(() => _loadingMore = true);
    final result = await getIt<GetFollowList>()(widget.userId, widget.kind,
        after: items.last);
    if (!mounted) return;
    result.fold(
      onFailure: (f) {
        setState(() => _loadingMore = false);
        context.toast.error(f.message, dedupeKey: 'follow_list_more');
      },
      onSuccess: (page) {
        final seen = {for (final e in items) e.userId};
        setState(() {
          _items = [...items, ...page.where((e) => seen.add(e.userId))];
          _hasMore = page.length >= kFollowPageSize;
          _loadingMore = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final followers = widget.kind == FollowListKind.followers;
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    BldrCommunityBackButton(
                        onTap: () => Navigator.maybePop(context)),
                    Expanded(
                      child: Text(
                        followers
                            ? l10n.pv2_followers_title
                            : l10n.pv2_following_title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BldrProfileTextV2.level,
                      ),
                    ),
                    const SizedBox(width: 54),
                  ],
                ),
              ),
              Expanded(child: _body(l10n, followers)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, bool followers) {
    if (_error != null && _items == null) {
      return _Message(
        icon: TablerIcons.users,
        text: l10n.pv2_follow_unavailable,
        action: l10n.common_retry,
        onAction: () {
          setState(() => _error = null);
          _load(force: true);
        },
      );
    }
    final items = _items;
    if (items != null && items.isEmpty) {
      return _Message(
        icon: TablerIcons.users,
        text: followers
            ? l10n.pv2_follow_empty_followers
            : l10n.pv2_follow_empty_following,
      );
    }
    final shown = items ??
        List.generate(
            6,
            (i) => FollowEntry(
                userId: '$i',
                username: 'atleta_bldr',
                fullName: 'Atleta BLDR'));
    return BldrRedacted(
      loading: items == null,
      child: RefreshIndicator(
        color: BldrColorsV2.gold,
        backgroundColor: BldrColorsV2.avatarBg,
        onRefresh: () async => _load(force: true),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 400) _loadMore();
            return false;
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            itemCount: shown.length + (_loadingMore ? 1 : 0),
            separatorBuilder: (_, __) => const BldrOfficialDivider(height: 1),
            itemBuilder: (context, i) {
              if (i >= shown.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: BldrColorsV2.gold),
                    ),
                  ),
                );
              }
              final e = shown[i];
              return InkWell(
                onTap: items == null
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              CommunitySocialProfileScreen(userId: e.userId),
                        )),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Row(
                    children: [
                      BldrCommunityAvatar(
                          name: e.displayName, imageUrl: e.avatarUrl, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(e.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BldrProfileTextV2.rowTitle),
                            if ((e.username ?? '').isNotEmpty)
                              Text('@${e.username}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BldrProfileTextV2.rowSub),
                          ],
                        ),
                      ),
                      const Icon(TablerIcons.chevron_right,
                          size: 18, color: BldrProfileColorsV2.muted),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const _Message(
      {required this.icon, required this.text, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: BldrProfileColorsV2.muted),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center, style: BldrProfileTextV2.empty),
            if (action != null)
              TextButton(
                onPressed: onAction,
                child: Text(action!, style: BldrProfileTextV2.link),
              ),
          ],
        ),
      ),
    );
  }
}
