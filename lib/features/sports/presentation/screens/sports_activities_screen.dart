import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_evolution.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activity_detail_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Chaves SWR de Esportes. Toda escrita chama [SportsCacheKeys.invalidate].
abstract final class SportsCacheKeys {
  static const prefix = 'sports/';
  static const activities = 'sports/activities';
  static const favorites = 'sports/favorites';
  static String schedule(DateTime m) =>
      'sports/schedule/${m.year}-${m.month.toString().padLeft(2, '0')}';

  static void invalidate() => getIt<SwrCache>().markStalePrefix(prefix);
}

/// Suas atividades (Figma 27:1997): histórico unificado de BLDR RUN,
/// Round Timer e Match Tracker, com resumo de 30 dias, filtro e busca.
class SportsActivitiesScreen extends StatefulWidget {
  final bool openSearch;
  const SportsActivitiesScreen({super.key, this.openSearch = false});

  @override
  State<SportsActivitiesScreen> createState() => _SportsActivitiesScreenState();
}

class _SportsActivitiesScreenState extends State<SportsActivitiesScreen>
    with SwrStateMixin {
  static const int _page = 20;

  List<SportActivity>? _all;
  bool _error = false;
  SportFilter _filter = SportFilter.all;
  int _visible = 4; // "RECENTES" mostra 4; "Ver tudo" pagina de 20 em 20
  bool _expanded = false;
  late bool _searchOpen = widget.openSearch;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (_searchOpen) _expand();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
      onError: (f, hadData) {
        if (!mounted) return;
        if (hadData) {
          context.toast.error(SportsFormat(context).l10n.sport2_load_error,
              dedupeKey: 'sports.activities');
        } else {
          setState(() => _error = true);
        }
      },
    );
  }

  void _expand() {
    _expanded = true;
    _visible = _page;
  }

  List<SportActivity> get _filtered {
    final q = _search.text.trim().toLowerCase();
    final f = SportsFormat(context);
    return (_all ?? const <SportActivity>[]).where((a) {
      if (!_filter.accepts(a.kind)) return false;
      if (q.isEmpty) return true;
      return '${f.title(a)} ${f.kind(a.kind)} ${a.modality ?? ''}'
          .toLowerCase()
          .contains(q);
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
    final l10n = f.l10n;
    final loading = _all == null && !_error;
    final now = DateTime.now();
    final list = loading ? _placeholders : _filtered;
    final last30 = EvolutionCalculator.totals((loading ? _placeholders : (_all ?? const <SportActivity>[]))
        .where((a) => a.startedAt.isAfter(now.subtract(const Duration(days: 30))))
        .toList());
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: BldrSportsColorsV2.gold,
          onRefresh: () async => _load(force: true),
          child: CustomScrollView(
            key: const PageStorageKey('sports-activities'),
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(27, 8, 27, 0),
                sliver: SliverToBoxAdapter(
                  child: BldrSportsScreenHeader(
                    title: l10n.sport2_activities_title,
                    subtitle: l10n.sport2_activities_subtitle,
                    backSemantics: l10n.sport2_back,
                    trailing: Semantics(
                      button: true,
                      label: l10n.sport2_search_hint,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() {
                          _searchOpen = !_searchOpen;
                          if (_searchOpen) {
                            _expand();
                          } else {
                            _search.clear();
                          }
                        }),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                              _searchOpen ? TablerIcons.x : TablerIcons.search,
                              size: 22,
                              color: BldrSportsColorsV2.text),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_searchOpen)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(27, 14, 27, 0),
                  sliver: SliverToBoxAdapter(
                    child: BldrSportPanel(
                      radius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextField(
                        controller: _search,
                        autofocus: widget.openSearch,
                        onChanged: (_) => setState(() {}),
                        style: BldrSportsTextV2.cardTitle,
                        cursorColor: BldrSportsColorsV2.gold,
                        decoration: BldrInputDecoration.bare(InputDecoration(
                          hintText: l10n.sport2_search_hint,
                          hintStyle: BldrSportsTextV2.screenSubtitle,
                          prefixIcon: const Icon(TablerIcons.search,
                              size: 18, color: BldrSportsColorsV2.muted),
                        )),
                      ),
                    ),
                  ),
                ),
              if (_error)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(27, 24, 27, 0),
                  sliver: SliverToBoxAdapter(
                    child: BldrSportEmptyState(
                      icon: TablerIcons.alert_circle,
                      message: l10n.sport2_load_error,
                      actionLabel: l10n.sport2_retry,
                      onAction: () {
                        setState(() => _error = false);
                        _load(force: true);
                      },
                    ),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(27, 18, 27, 0),
                  sliver: SliverToBoxAdapter(
                    child: BldrRedacted(
                      loading: loading,
                      child: BldrSportPanel(
                        color: BldrSportsColorsV2.summaryBg,
                        border: BldrSportsColorsV2.listBorder,
                        padding: const EdgeInsets.fromLTRB(17, 16, 11, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.sport2_last_30_days.toUpperCase(),
                                style: BldrSportsTextV2.kicker),
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                  child: BldrSportMetric(
                                      label: l10n.sport2_sessions,
                                      value: '${last30.sessions}')),
                              Expanded(
                                  child: BldrSportMetric(
                                      label: l10n.sport2_distance,
                                      value: f.distance(last30.distanceMeters))),
                              Expanded(
                                  child: BldrSportMetric(
                                      label: l10n.sport2_time,
                                      value: f.duration(last30.activeSec))),
                            ]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(27, 26, 27, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.sport2_filter_by.toUpperCase(),
                            style: BldrSportsTextV2.filterLabel),
                        const SizedBox(height: 6),
                        BldrSportPillRow(flex: const [75, 104, 79, 107], pills: [
                          _pill(SportFilter.all, label: l10n.sport2_filter_all),
                          _pill(SportFilter.run,
                              child: BldrRunWordmark(
                                  height: 10,
                                  color: _filter == SportFilter.run
                                      ? BldrSportsColorsV2.goldBright
                                      : BldrSportsColorsV2.mutedLight)),
                          _pill(SportFilter.timer, label: l10n.sport2_filter_timer),
                          _pill(SportFilter.match, label: l10n.sport2_filter_match),
                        ]),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(27, 22, 27, 10),
                  sliver: SliverToBoxAdapter(
                    child: Row(children: [
                      Expanded(
                        child: Text(l10n.sport2_recent.toUpperCase(),
                            style: BldrSportsTextV2.listHeader),
                      ),
                      if (!loading && list.length > 4)
                        Semantics(
                          button: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() {
                              if (_expanded) {
                                _expanded = false;
                                _visible = 4;
                              } else {
                                _expand();
                              }
                            }),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: Center(
                                child: Text(
                                    '${(_expanded ? l10n.sport2_show_less : l10n.sport2_see_all).toUpperCase()}  ›',
                                    style: BldrSportsTextV2.listAction),
                              ),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
                if (!loading && list.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    sliver: SliverToBoxAdapter(
                      child: BldrSportEmptyState(
                        icon: TablerIcons.run,
                        message: (_all?.isEmpty ?? true)
                            ? l10n.sport2_activities_empty
                            : l10n.sport2_activities_filter_empty,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    sliver: SliverList.separated(
                      itemCount: list.length.clamp(0, _visible),
                      separatorBuilder: (_, __) => const SizedBox(height: 11),
                      itemBuilder: (_, i) {
                        final a = list[i];
                        return BldrRedacted(
                          loading: loading,
                          child: BldrSportActivityCard(
                            key: ValueKey(a.key),
                            meta: f.when(a.startedAt, now),
                            status: f.status(a),
                            kind: f.kindLabel(a),
                            title: f.title(a),
                            detail: f.detail(a),
                            onTap: loading ? null : () => _open(a),
                          ),
                        );
                      },
                    ),
                  ),
                if (!loading && _expanded && list.length > _visible)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(27, 14, 27, 0),
                    sliver: SliverToBoxAdapter(
                      child: BldrSportsOutlineCta(
                        label: l10n.sport2_load_more,
                        onTap: () => setState(() => _visible += _page),
                      ),
                    ),
                  ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(SportFilter v, {String? label, Widget? child}) => BldrSportPill(
        label: label,
        selected: _filter == v,
        onTap: () => setState(() {
          _filter = v;
          if (!_expanded) _visible = 4;
        }),
        child: child,
      );
}

/// Placeholder constante e inerte do Redacted (formato do card real).
final List<SportActivity> _placeholders = [
  for (var i = 0; i < 4; i++)
    SportActivity(
      id: 'placeholder-$i',
      kind: SportKind.run,
      startedAt: DateTime(2026),
      durationSec: 1800,
      distanceMeters: 5000,
    ),
];
