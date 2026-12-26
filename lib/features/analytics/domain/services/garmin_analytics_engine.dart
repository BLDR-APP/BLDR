import 'dart:math' as math;

import 'package:bldr_fitness/features/analytics/domain/entities/workout_analytics.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';

/// Atividade Garmin normalizada (`wearable_activities`, provider garmin).
class GarminActivitySample {
  final DateTime startedAt;
  final int? durationSeconds;
  final double? distanceKm;
  final double? averageHeartRate;
  final String? activityType;
  const GarminActivitySample(
      {required this.startedAt,
      this.durationSeconds,
      this.distanceKm,
      this.averageHeartRate,
      this.activityType});
}

/// Garmin Rev 2.5 — análises DETERMINÍSTICAS do BAE sobre dados Garmin
/// (médias, mín/máx, tendência, correlação descritiva, atividades).
/// Referência do espelho TS `garminMetrics` (gerar-resposta-havok/analytics/
/// garmin.ts); equivalência em test/fixtures/analytics_equivalence/garmin.json.
///
/// Não envolve IA: é usável pelo app independentemente do HAVOK. Chaves com
/// prefixo `garmin_` — nunca somadas ou equiparadas a métricas WHOOP.
class GarminAnalyticsEngine {
  const GarminAnalyticsEngine();

  static final series =
      <(String, String, int? Function(GarminDailyMetrics d))>[
    ('garmin_resting_heart_rate', 'bpm', (d) => d.restingHeartRateBpm),
    ('garmin_sleep_score', 'score_0_100', (d) => d.sleepScore),
    ('garmin_sleep_duration', 'minutes', (d) => d.sleepDurationMinutes),
    ('garmin_body_battery', 'level_0_100', (d) => d.bodyBattery),
    ('garmin_average_stress', 'level_0_100', (d) => d.averageStressLevel),
    ('garmin_max_stress', 'level_0_100', (d) => d.maxStressLevel),
    ('garmin_steps', 'steps', (d) => d.steps),
  ];

  static double _r2(num v) => (v * 100).round() / 100;

  static Map<String, Object?> seriesStats(List<num> values) {
    if (values.isEmpty) {
      return {
        'count': 0,
        'average': null,
        'min': null,
        'max': null,
        'trend': null
      };
    }
    double avg(Iterable<num> xs) =>
        xs.fold<num>(0, (a, b) => a + b) / xs.length;
    final half = values.length ~/ 2;
    final trend = values.length >= 4
        ? _r2(avg(values.sublist(values.length - half)) -
            avg(values.sublist(0, half)))
        : null;
    return {
      'count': values.length,
      'average': _r2(avg(values)),
      'min': values.fold<num>(values.first, (a, b) => a < b ? a : b),
      'max': values.fold<num>(values.first, (a, b) => a > b ? a : b),
      'trend': trend,
    };
  }

  static Map<String, Object?>? pearson(List<GarminDailyMetrics> days,
      int? Function(GarminDailyMetrics) a, int? Function(GarminDailyMetrics) b) {
    final pairs = [
      for (final d in days)
        if (a(d) != null && b(d) != null) (a(d)!, b(d)!)
    ];
    if (pairs.length < 5) return null;
    final mx = pairs.fold<num>(0, (s, p) => s + p.$1) / pairs.length;
    final my = pairs.fold<num>(0, (s, p) => s + p.$2) / pairs.length;
    double sxy = 0, sxx = 0, syy = 0;
    for (final (x, y) in pairs) {
      sxy += (x - mx) * (y - my);
      sxx += (x - mx) * (x - mx);
      syy += (y - my) * (y - my);
    }
    if (sxx == 0 || syy == 0) return null;
    return {'pairs': pairs.length, 'r': _r2(sxy / math.sqrt(sxx * syy))};
  }

  Map<String, Object?> summarize({
    required WorkoutAnalyticsRange range,
    required List<GarminDailyMetrics> days,
    required List<GarminActivitySample> activities,
  }) {
    final inRange = days
        .where((d) => range.contains(DateTime.parse('${d.date}T00:00:00Z')))
        .toList()
      ..sort((x, y) => x.date.compareTo(y.date));
    final metrics = <String, Object?>{};
    for (final (key, unit, pick) in series) {
      final values = [
        for (final d in inRange)
          if (pick(d) != null) pick(d)!
      ];
      metrics[key] = {
        'unit': unit,
        'values': values,
        'stats': seriesStats(values)
      };
    }
    final acts =
        activities.where((a) => range.contains(a.startedAt)).toList();
    final hr = [
      for (final a in acts)
        if (a.averageHeartRate != null) a.averageHeartRate!
    ];
    final types = {
      for (final a in acts)
        if (a.activityType != null && a.activityType!.isNotEmpty)
          a.activityType!
    }.toList()
      ..sort();
    return {
      'days': inRange.length,
      'metrics': metrics,
      'correlations': {
        'sleep_score_vs_body_battery':
            pearson(inRange, (d) => d.sleepScore, (d) => d.bodyBattery),
        'average_stress_vs_sleep_score':
            pearson(inRange, (d) => d.averageStressLevel, (d) => d.sleepScore),
      },
      'activities': {
        'count': acts.length,
        'durationMinutes': _r2(
            acts.fold<int>(0, (s, a) => s + (a.durationSeconds ?? 0)) / 60),
        'distanceKm':
            _r2(acts.fold<double>(0, (s, a) => s + (a.distanceKm ?? 0))),
        'averageHeartRate': hr.isEmpty
            ? null
            : _r2(hr.reduce((a, b) => a + b) / hr.length),
        'types': types.take(8).toList(),
      },
    };
  }
}
