// Equivalência BAE (referência) × espelho TypeScript do HAVOK (Fase 12).
// Mesmas fixtures: test/fixtures/analytics_equivalence/*.json, também lidas
// por supabase/functions/gerar-resposta-havok/analytics/equivalence_test.ts.
import 'dart:convert';
import 'dart:io';

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/analytics/domain/entities/ai_tool_contracts.dart';
import 'package:bldr_fitness/features/analytics/domain/services/ai_analytics_tools.dart';
import 'package:bldr_fitness/features/analytics/domain/services/analytics_queries.dart';
import 'package:bldr_fitness/features/analytics/domain/services/havok_context_engine.dart';
import 'package:bldr_fitness/features/integrations/data/mappers/canonical_health_mapper.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/canonical_health.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/canonical_health_reader.dart';
import 'package:bldr_fitness/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:bldr_fitness/features/progress/domain/entities/body_measurement.dart';
import 'package:bldr_fitness/features/progress/domain/repositories/progress_repository.dart';
import 'package:bldr_fitness/services/progress_service.dart';
import 'package:bldr_fitness/features/workouts/data/mappers/canonical_workout_mapper.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/canonical_workout.dart';
import 'package:bldr_fitness/features/workouts/domain/repositories/canonical_workout_reader.dart';
import 'package:flutter_test/flutter_test.dart';

const _dir = 'test/fixtures/analytics_equivalence';
List<Map<String, dynamic>> _load(String name) =>
    (jsonDecode(File('$_dir/$name').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();

AiToolPeriod _period(Map<String, dynamic> r) => AiToolPeriod(
    start: DateTime.parse(r['start'] as String),
    end: DateTime.parse(r['end'] as String));

void _deepEquals(Object? actual, Object? expected, String path) {
  if (expected is num && actual is num) {
    expect((actual - expected).abs() < 1e-9, isTrue,
        reason: '$path: $actual != $expected');
  } else if (expected is Map) {
    expect(actual, isA<Map>(), reason: path);
    final a = (actual as Map).map((k, v) => MapEntry('$k', v));
    expect(a.keys.toSet(), expected.keys.map((k) => '$k').toSet(),
        reason: '$path keys');
    for (final k in expected.keys) {
      _deepEquals(a['$k'], expected[k], '$path.$k');
    }
  } else if (expected is List) {
    expect(actual, isA<List>(), reason: path);
    final a = actual as List;
    expect(a.length, expected.length, reason: '$path length');
    for (var i = 0; i < expected.length; i++) {
      _deepEquals(a[i], expected[i], '$path[$i]');
    }
  } else {
    expect(actual, expected, reason: path);
  }
}

void main() {
  group('workout', () {
    for (final f in _load('workout.json')) {
      test(f['name'], () async {
        final exercises = (f['exercises'] as Map)
            .map((k, v) => MapEntry('$k', Map<String, dynamic>.from(v as Map)));
        final sessions = [
          for (final s in (f['sessions'] as List).cast<Map>())
            (s['source'] == 'personal'
                ? CanonicalWorkoutMapper.personal
                : CanonicalWorkoutMapper.club)(
              session: Map<String, dynamic>.from(s['session'] as Map),
              sets: (s['sets'] as List)
                  .map((x) => Map<String, dynamic>.from(x as Map))
                  .toList(),
              exercisesById: exercises,
            ),
        ];
        final period = _period(f['range'] as Map<String, dynamic>);
        final result = await WorkoutAnalyticsTool(
                WorkoutAnalyticsQuery(_WorkoutReader(sessions)))
            .execute(
                const AiToolExecutionContext(userId: 'u1'),
                AiToolArguments(
                  period: period,
                  comparePreviousPeriod: f['comparePreviousPeriod'] as bool,
                  pageSize: f['pageSize'] as int,
                  maxPages: f['maxPages'] as int,
                ));
        final expected = f['expected'] as Map<String, dynamic>;
        expect(result.status.name, expected['status']);
        if (expected['metrics'] != null) {
          _deepEquals(result.metrics, expected['metrics'], 'metrics');
        }
        if (expected['failure'] != null) {
          _deepEquals(result.failure!.toJson(), expected['failure'], 'failure');
        }
      });
    }
  });

  group('health (WHOOP)', () {
    for (final f in _load('health.json')) {
      test(f['name'], () async {
        final rows = (f['rows'] as List)
            .map((x) => Map<String, dynamic>.from(x as Map))
            .toList();
        final result = await HealthRecoveryAnalyticsTool(
                HealthRecoveryAnalyticsQuery(
                    _HealthReader(rows, connected: f['connected'] as bool)))
            .execute(
                const AiToolExecutionContext(userId: 'u1'),
                AiToolArguments(
                  period: _period(f['range'] as Map<String, dynamic>),
                  pageSize: f['pageSize'] as int,
                  maxPages: f['maxPages'] as int,
                ));
        final expected = f['expected'] as Map<String, dynamic>;
        expect(result.status.name, expected['status']);
        _deepEquals(result.metrics['whoop'], expected['whoop'], 'whoop');
      });
    }
  });

  group('progress', () {
    for (final f in _load('progress.json')) {
      test(f['name'], () async {
        // Linhas cruas passam pelo repositório operacional real, como no app.
        final rows = (await ProgressRepositoryImpl(_RawService(
                    (f['rows'] as List)
                        .map((x) => Map<String, dynamic>.from(x as Map))
                        .toList()))
                .measurements(limit: f['limit'] as int))
            .valueOrNull!;
        final result = await ProgressAnalyticsTool(
                ProgressAnalyticsQuery(_ProgressRepo(rows)))
            .execute(
                const AiToolExecutionContext(userId: 'u1'),
                AiToolArguments(
                    period: _period(f['range'] as Map<String, dynamic>),
                    limit: f['limit'] as int));
        final expected = f['expected'] as Map<String, dynamic>;
        expect(result.status.name, expected['status']);
        expect(result.metrics['completeness'], expected['completeness']);
        _deepEquals(result.limitations, expected['limitations'], 'limitations');
        _deepEquals(
            result.metrics['measurements'], expected['measurements'], 'm');
      });
    }
  });

  group('context aggregate', () {
    for (final f in _load('context_aggregate.json')) {
      final statuses = (f['statuses'] as List).cast<String>();
      test(statuses.join('+'), () {
        final period = AiToolPeriod(
            start: DateTime.utc(2026, 1, 1), end: DateTime.utc(2026, 1, 2));
        final results = [
          for (var i = 0; i < statuses.length; i++)
            AiToolResult(
                toolId: 't$i', status: AiToolStatus.values.byName(statuses[i])),
        ];
        final built = const HavokContextBuilder(HavokContextPolicies())
            .build(period, results);
        expect(built.valueOrNull!.status.name, f['expected']);
      });
    }
  });
}

/// Paginação compartilhada com o teste TS: ordem desc por completedAt ??
/// startedAt; cursor "p<i>".
class _WorkoutReader implements CanonicalWorkoutReader {
  final List<CanonicalWorkoutSession> _sorted;
  _WorkoutReader(List<CanonicalWorkoutSession> sessions)
      : _sorted = [...sessions]..sort((a, b) {
            final ta = a.completedAt ?? a.startedAt;
            final tb = b.completedAt ?? b.startedAt;
            if (ta == null && tb == null) return a.id.compareTo(b.id);
            if (ta == null) return 1;
            if (tb == null) return -1;
            final c = tb.compareTo(ta);
            return c != 0 ? c : a.id.compareTo(b.id);
          });

  @override
  Future<Result<CanonicalWorkoutPage>> history({
    required String userId,
    CanonicalWorkoutCursor? cursor,
    int limit = 20,
  }) async {
    final offset = cursor == null ? 0 : int.parse('$cursor'.substring(1));
    final page = _sorted.skip(offset).take(limit).toList();
    final next = offset + page.length;
    final hasMore = next < _sorted.length;
    return Result.success(CanonicalWorkoutPage(
      sessions: page,
      hasMore: hasMore,
      nextCursor: hasMore ? CanonicalWorkoutCursor('p$next') : null,
    ));
  }
}

class _HealthReader implements CanonicalHealthReader {
  final List<Map<String, dynamic>> rows;
  final bool connected;
  _HealthReader(this.rows, {required this.connected});

  @override
  Future<Result<CanonicalHealthDailyPage>> whoopDailySnapshots({
    required String userId,
    required DateTime start,
    required DateTime end,
    DateTime? beforeDate,
    int limit = 30,
  }) async {
    if (!connected) {
      return const Result.success(CanonicalHealthDailyPage(
          availability: CanonicalHealthAvailability.disconnected,
          snapshots: []));
    }
    String day(DateTime d) => d.toIso8601String().split('T').first;
    final filtered = rows.where((r) {
      final d = r['date'] as String;
      return d.compareTo(day(start)) >= 0 &&
          d.compareTo(day(end)) < 0 &&
          (beforeDate == null || d.compareTo(day(beforeDate)) < 0);
    }).toList()
      ..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    final hasMore = filtered.length > limit;
    final page = hasMore ? filtered.take(limit).toList() : filtered;
    return Result.success(CanonicalHealthDailyPage(
      availability: page.isEmpty
          ? CanonicalHealthAvailability.empty
          : CanonicalHealthAvailability.data,
      snapshots: page.map(CanonicalHealthMapper.whoop).toList(),
      nextBeforeDate:
          hasMore ? DateTime.parse(page.last['date'] as String) : null,
    ));
  }

  @override
  Future<Result<List<CanonicalHealthActivity>>> appleHealthActivities({
    required String userId,
    Duration lookback = const Duration(days: 7),
    int limit = 20,
  }) async =>
      const Result.success([]);
}

class _ProgressRepo implements ProgressRepository {
  final List<BodyMeasurement> rows;
  _ProgressRepo(this.rows);
  @override
  Future<Result<List<BodyMeasurement>>> measurements({
    String? measurementType,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async =>
      Result.success(rows.take(limit).toList());
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _RawService implements ProgressService {
  final List<Map<String, dynamic>> rows;
  _RawService(this.rows);
  @override
  Future<List<Map<String, dynamic>>> getUserMeasurements({
    String? userId,
    String? measurementType,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async =>
      rows.take(limit).toList();
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
