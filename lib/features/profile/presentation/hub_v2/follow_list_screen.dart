import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/community/presentation/hub_v2/community_social_profile_screen.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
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
        _error = null;
      },
      onError: (f, had) {
        if (!had) setState(() => _error = f.message);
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
                userId: '$i', username: 'atleta_bldr', fullName: 'Atleta BLDR'));
    return BldrRedacted(
      loading: items == null,
      child: RefreshIndicator(
        color: BldrColorsV2.gold,
        backgroundColor: BldrColorsV2.avatarBg,
        onRefresh: () async => _load(force: true),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          itemCount: shown.length,
          separatorBuilder: (_, __) => const Divider(
              height: 1, thickness: 0.6, color: BldrProfileColorsV2.rowBorder),
          itemBuilder: (context, i) {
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
