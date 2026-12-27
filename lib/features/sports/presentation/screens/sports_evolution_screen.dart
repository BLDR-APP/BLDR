import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_evolution.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Evolução (Figma 27:1991): período 7/30/90 dias e 1 ano, resumo,
/// comparação com o período anterior, gráfico de distância e divisão por
/// esporte. Sem dado → "—" (nunca zero inventado).
class SportsEvolutionScreen extends StatefulWidget {
  const SportsEvolutionScreen({super.key});

  @override
  State<SportsEvolutionScreen> createState() => _SportsEvolutionScreenState();
}

class _SportsEvolutionScreenState extends State<SportsEvolutionScreen>
    with SwrStateMixin {
  EvolutionPeriod _period = EvolutionPeriod.d30;
  final Map<EvolutionPeriod, SportEvolution> _data = {};
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({bool force = false}) {
    final p = _period;
    swrLoad<SportEvolution>(
      section: 'evolution-${p.name}',
      key: 'sports/evolution/${p.name}',
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetSportEvolution>()(p),
      onData: (v) {
        _data[p] = v;
        _error = false;
      },
      onError: (f, hadData) {
        if (!mounted) return;
        if (hadData || _data[p] != null) {
          context.toast.error(SportsFormat(context).l10n.sport2_load_error,
              dedupeKey: 'sports.evolution');
        } else {
          setState(() => _error = true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final e = _data[_period];
    final loading = e == null && !_error;
    final ev = e ?? _placeholder;
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: BldrSportsColorsV2.gold,
          onRefresh: () async => _load(force: true),
          child: ListView(
            key: const PageStorageKey('sports-evolution'),
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(27, 8, 27, 48),
            children: [
              BldrSportsScreenHeader(
                title: l.sport2_evolution_title,
                subtitle: l.sport2_evolution_subtitle,
                backSemantics: l.sport2_back,
              ),
              const SizedBox(height: 22),
              BldrSportPillRow(flex: const [1, 1, 1, 1], pills: [
                for (final p in EvolutionPeriod.values)
                  BldrSportPill(
                    label: switch (p) {
                      EvolutionPeriod.d7 => l.sport2_period_7d,
                      EvolutionPeriod.d30 => l.sport2_period_30d,
                      EvolutionPeriod.d90 => l.sport2_period_90d,
                      EvolutionPeriod.y1 => l.sport2_period_1y,
                    },
                    selected: p == _period,
                    onTap: () {
                      if (p == _period) return;
                      setState(() {
                        _period = p;
                        _error = false;
                      });
                      _load();
                    },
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
              else if (!loading && ev.isEmpty)
                BldrSportEmptyState(
                    icon: TablerIcons.chart_bar, message: l.sport2_evolution_empty)
              else
                BldrRedacted(
                  loading: loading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BldrSportPanel(
                        padding: const EdgeInsets.fromLTRB(17, 16, 11, 16),
                        child: Column(children: [
                          Row(children: [
                            Expanded(
                                child: BldrSportMetric(
                                    label: l.sport2_distance,
                                    value: f.distance(ev.current.distanceMeters))),
                            Expanded(
                                child: BldrSportMetric(
                                    label: l.sport2_active_time,
                                    value: f.duration(ev.current.activeSec))),
                          ]),
                          const SizedBox(height: 16),
                          Row(children: [
                            Expanded(
                                child: BldrSportMetric(
                                    label: l.sport2_sessions,
                                    value: '${ev.current.sessions}')),
                            Expanded(
                                child: BldrSportMetric(
                                    label: l.sport2_avg_pace,
                                    value: f.pace(ev.current.avgPaceSecPerKm))),
                          ]),
                        ]),
                      ),
                      if (ev.sessionsDeltaPct != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          l.sport2_vs_previous(
                              '${ev.sessionsDeltaPct! >= 0 ? '+' : ''}${ev.sessionsDeltaPct}%'),
                          style: BldrSportsTextV2.screenSubtitle,
                        ),
                      ],
                      const SizedBox(height: 26),
                      Text(l.sport2_distance_chart.toUpperCase(),
                          style: BldrSportsTextV2.listHeader),
                      const SizedBox(height: 4),
                      Text(_chartCaption(f, ev), style: BldrSportsTextV2.screenSubtitle),
                      const SizedBox(height: 14),
                      BldrSportBarChart(
                        values: [for (final b in ev.buckets) b.distanceMeters / 1000],
                        labels: [for (final b in ev.buckets) _bucketLabel(f, ev, b)],
                        highlight: ev.buckets.isEmpty ? null : ev.buckets.length - 1,
                        semantics: _chartCaption(f, ev),
                      ),
                      const SizedBox(height: 22),
                      const BldrOfficialDivider(),
                      const SizedBox(height: 22),
                      Text(l.sport2_by_sport.toUpperCase(), style: BldrSportsTextV2.listHeader),
                      const SizedBox(height: 12),
                      _row(const BldrRunWordmark(height: 11), l.sport2_sessions_count(ev.runSessions)),
                      _row(Text(l.sport2_kind_rounds.toUpperCase(), style: BldrSportsTextV2.cardTitle),
                          l.sport2_sessions_count(ev.timerSessions)),
                      _row(Text(l.sport2_kind_match.toUpperCase(), style: BldrSportsTextV2.cardTitle),
                          l.sport2_sessions_count(ev.matchSessions)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(Widget leading, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: BldrSportPanel(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
          child: Row(children: [
            Expanded(child: Align(alignment: Alignment.centerLeft, child: leading)),
            Text(value, style: BldrSportsTextV2.screenSubtitle),
          ]),
        ),
      );

  String _chartCaption(SportsFormat f, SportEvolution e) => switch (e.unit) {
        BucketUnit.day => f.l10n.sport2_chart_last_days(e.buckets.length),
        BucketUnit.week => f.l10n.sport2_chart_last_weeks(e.buckets.length),
        BucketUnit.month => f.l10n.sport2_chart_last_months(e.buckets.length),
      };

  String _bucketLabel(SportsFormat f, SportEvolution e, EvolutionBucket b) {
    final loc = Localizations.localeOf(context).toLanguageTag();
    return switch (e.unit) {
      BucketUnit.day => DateFormat.E(loc).format(b.start).toUpperCase(),
      BucketUnit.week => f.l10n.sport2_week_short(e.buckets.indexOf(b) + 1),
      BucketUnit.month => DateFormat.MMM(loc).format(b.start).toUpperCase(),
    };
  }
}

/// Placeholder constante e inerte (formato do conteúdo real).
final SportEvolution _placeholder =
    EvolutionCalculator.compute(const [], EvolutionPeriod.d30, DateTime(2026, 1, 31));
