import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/analytics/domain/entities/workout_analytics.dart';
import 'package:bldr_fitness/features/analytics/domain/services/garmin_analytics_engine.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';

/// Equivalência Dart ↔ TS (Garmin Rev 2.5): mesma fixture usada por
/// supabase/functions/gerar-resposta-havok/analytics/equivalence_test.ts.
void main() {
  final fixtures = (jsonDecode(
          File('test/fixtures/analytics_equivalence/garmin.json')
              .readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  void deepEq(Object? actual, Object? expected, String path) {
    if (expected is num && actual is num) {
      expect((actual - expected).abs() < 1e-9, isTrue,
          reason: '$path: $actual != $expected');
    } else if (expected is List) {
      expect(actual, isA<List>(), reason: path);
      final a = actual as List;
      expect(a.length, expected.length, reason: '$path length');
      for (var i = 0; i < expected.length; i++) {
        deepEq(a[i], expected[i], '$path[$i]');
      }
    } else if (expected is Map) {
      expect(actual, isA<Map>(), reason: path);
      final a = actual as Map;
      expect(a.keys.toSet(), expected.keys.toSet(), reason: '$path keys');
      for (final k in expected.keys) {
        deepEq(a[k], expected[k], '$path.$k');
      }
    } else {
      expect(actual, expected, reason: path);
    }
  }

  for (final f in fixtures) {
    test('equivalência Garmin: ${f['name']}', () {
      final days = garminDaysFromRows(
          (f['rows'] as List).cast<Map<String, dynamic>>(),
          f['userId'] as String);
      final acts = [
        for (final a in (f['activities'] as List).cast<Map<String, dynamic>>())
          GarminActivitySample(
            startedAt: DateTime.parse(a['startedAt'] as String),
            durationSeconds: (a['durationSeconds'] as num?)?.toInt(),
            distanceKm: (a['distanceKm'] as num?)?.toDouble(),
            averageHeartRate: (a['averageHeartRate'] as num?)?.toDouble(),
            activityType: a['activityType'] as String?,
          ),
      ];
      final range = f['range'] as Map<String, dynamic>;
      final got = const GarminAnalyticsEngine().summarize(
        range: WorkoutAnalyticsRange(
            start: DateTime.parse(range['start'] as String),
            end: DateTime.parse(range['end'] as String)),
        days: days,
        activities: acts,
      );
      deepEq(jsonDecode(jsonEncode(got)), f['expected'], f['name'] as String);
    });
  }

  test('outro usuário é descartado; ausente nunca vira zero', () {
    final days = garminDaysFromRows([
      {
        'user_id': 'u2',
        'summary_type': 'sleeps',
        'calendar_date': '2026-12-01',
        'metrics': {'overallSleepScore': 1},
      },
      {
        'user_id': 'u1',
        'summary_type': 'dailies',
        'calendar_date': '2026-12-01',
        'metrics': <String, dynamic>{},
      },
    ], 'u1');
    expect(days.single.isEmpty, isTrue);
    expect(GarminLatestMetrics.from(days).isEmpty, isTrue);
  });
}
