import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:latlong2/latlong.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_sports_map.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activity_detail_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

enum _RouteFilter { all, recent, favorites }

/// Rotas (Figma 27:1992) + Favoritas (E9): percursos GPS reais do usuário.
class SportsRoutesScreen extends StatefulWidget {
  const SportsRoutesScreen({super.key});

  @override
  State<SportsRoutesScreen> createState() => _SportsRoutesScreenState();
}

class _SportsRoutesScreenState extends State<SportsRoutesScreen> with SwrStateMixin {
  List<SportActivity>? _all;
  Set<String> _favs = const {};
  bool _error = false;
  _RouteFilter _filter = _RouteFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({bool force = false}) {
    swrLoad<List<SportActivity>>(
      section: 'activities',
      key: SportsCacheKeys.activities,
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetSportActivities>()(),
      onData: (v) {
        _all = v;
        _error = false;
      },
      onError: _onError,
    );
    swrLoad<Set<String>>(
      section: 'favorites',
      key: SportsCacheKeys.favorites,
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetFavoriteRouteIds>()(),
      onData: (v) => _favs = v,
      onError: _onError,
    );
  }

  void _onError(Object _, bool hadData) {
    if (!mounted) return;
    if (hadData || _all != null) {
      context.toast.error(SportsFormat(context).l10n.sport2_load_error,
          dedupeKey: 'sports.routes');
    } else {
      setState(() => _error = true);
    }
  }

  List<SportActivity> get _routes {
    final now = DateTime.now();
    return (_all ?? const <SportActivity>[]).where((a) {
      if (!a.kind.isGps || !a.hasRoute) return false;
      return switch (_filter) {
        _RouteFilter.all => true,
        _RouteFilter.recent => a.startedAt.isAfter(now.subtract(const Duration(days: 30))),
        _RouteFilter.favorites => _favs.contains(a.id),
      };
    }).toList();
  }

  Future<void> _open(SportActivity a) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => SportsActivityDetailScreen(activity: a)),
    );
    if (changed == true && mounted) _load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final loading = _all == null && !_error;
    final list = loading ? _placeholders : _routes;
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: BldrSportsColorsV2.gold,
          onRefresh: () async => _load(force: true),
          child: ListView(
            key: const PageStorageKey('sports-routes'),
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(27, 8, 27, 48),
            children: [
              BldrSportsScreenHeader(
                title: l.sport2_routes_title,
                subtitle: l.sport2_routes_subtitle,
                backSemantics: l.sport2_back,
              ),
              const SizedBox(height: 22),
              BldrSportPillRow(flex: const [1, 1, 1], pills: [
                for (final v in _RouteFilter.values)
                  BldrSportPill(
                    label: switch (v) {
                      _RouteFilter.all => l.sport2_filter_all,
                      _RouteFilter.recent => l.sport2_routes_recent,
                      _RouteFilter.favorites => l.sport2_routes_favorites,
                    },
                    selected: v == _filter,
                    onTap: () => setState(() => _filter = v),
                  ),
              ]),
              const SizedBox(height: 22),
              if (_error)
                BldrSportEmptyState(
                  icon: TablerIcons.alert_circle,
                  message: l.sport2_load_error,
                  actionLabel: l.sport2_retry,
                  onAction: () {
                    setState(() => _error = false);
                    _load(force: true);
                  },
                )
              else if (!loading && list.isEmpty)
                BldrSportEmptyState(
                  icon: _filter == _RouteFilter.favorites ? TablerIcons.star : TablerIcons.route,
                  message: _filter == _RouteFilter.favorites
                      ? l.sport2_routes_fav_empty
                      : l.sport2_routes_empty,
                )
              else
                for (final a in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: BldrRedacted(
                      loading: loading,
                      child: _RouteCard(
                        key: ValueKey(a.key),
                        title: f.title(a),
                        meta: f.when(a.startedAt, DateTime.now()),
                        distance: f.distance(a.distanceMeters),
                        detail: [
                          if (a.durationSec != null) f.clock(a.durationSec!),
                          SportMetrics.usesSpeed(a.kind) ? f.speed(a.speedKmh) : f.pace(a.paceSecPerKm),
                        ].join('  ·  '),
                        favorite: _favs.contains(a.id),
                        points: [for (final p in a.route) LatLng(p.lat, p.lng)],
                        onTap: loading ? null : () => _open(a),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  final String title, meta, distance, detail;
  final bool favorite;
  final List<LatLng> points;
  final VoidCallback? onTap;
  const _RouteCard({
    super.key,
    required this.title,
    required this.meta,
    required this.distance,
    required this.detail,
    required this.favorite,
    required this.points,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title, $distance',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: BldrSportPanel(
          padding: const EdgeInsets.fromLTRB(14, 14, 18, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              height: 91,
              decoration: BoxDecoration(
                color: BldrSportsColorsV2.routeThumbBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Stack(children: [
                for (final y in const [0.18, 0.43, 0.69])
                  Align(
                    alignment: Alignment(0, y * 2 - 1),
                    child: Container(height: 1, color: BldrSportsColorsV2.routeThumbGrid),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: BldrRouteSketch(points: points),
                ),
                if (favorite)
                  const Positioned(
                    right: 8,
                    top: 8,
                    child: Icon(TablerIcons.star_filled, size: 16, color: BldrSportsColorsV2.goldBright),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: Text(title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.routeTitle),
              ),
              const SizedBox(width: 8),
              Text(distance, maxLines: 1, style: BldrSportsTextV2.routeDistance),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Text(meta.toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.routeMeta),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: BldrSportsTextV2.routeMeta),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

final List<SportActivity> _placeholders = [
  for (var i = 0; i < 3; i++)
    SportActivity(
      id: 'placeholder-$i',
      kind: SportKind.run,
      startedAt: DateTime(2026),
      durationSec: 1800,
      distanceMeters: 5000,
      route: const [GeoPoint(0, 0), GeoPoint(0.001, 0.002), GeoPoint(0, 0.004)],
    ),
];
