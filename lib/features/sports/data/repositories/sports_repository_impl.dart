import 'dart:async';
import 'dart:io';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/sports/data/datasources/supabase_sports_datasource.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_schedule.dart';
import 'package:bldr_fitness/features/sports/domain/repositories/sports_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class SportsRepositoryImpl implements SportsRepository {
  final SupabaseSportsDatasource _ds;
  SportsRepositoryImpl(this._ds);

  String _uid() {
    final u = _ds.currentUserId;
    if (u == null) throw const AuthFailure('Usuário não autenticado.');
    return u;
  }

  Future<Result<T>> _guard<T>(Future<T> Function() f) async {
    try {
      return Result.success(await f());
    } on Failure catch (e) {
      return Result.failure(e);
    } on supabase.PostgrestException catch (e) {
      return Result.failure(ServerFailure('Não foi possível acessar seus dados esportivos.', cause: e));
    } on SocketException catch (e) {
      return Result.failure(NetworkFailure('Sem conexão com a internet.', e));
    } on TimeoutException catch (e) {
      return Result.failure(NetworkFailure('Tempo de conexão esgotado.', e));
    } catch (e) {
      return Result.failure(UnexpectedFailure('Ocorreu um erro inesperado.', e));
    }
  }

  @override
  Future<Result<List<SportActivity>>> activities({required DateTime since}) =>
      _guard(() async {
        final uid = _uid();
        final r = await Future.wait([
          _ds.gpsActivities(uid, since),
          _ds.matchSessions(uid, since),
          _ds.roundSessions(uid, since),
        ]);
        return [
          ...r[0].map(SportsMapper.gps).whereType<SportActivity>(),
          ...r[1].map(SportsMapper.match).whereType<SportActivity>(),
          ...r[2].map(SportsMapper.rounds).whereType<SportActivity>(),
        ];
      });

  @override
  Future<Result<void>> saveGpsActivity(GpsActivityInput i) => _guard(() async {
        final uid = _uid();
        final pace = SportMetrics.paceSecPerKm(i.distanceMeters, i.durationSeconds);
        await _ds.insertGps({
          'user_id': uid,
          'activity_type': i.kind.db,
          'title': i.title,
          'distance_meters': i.distanceMeters,
          'duration_seconds': i.durationSeconds,
          if (pace != null) 'pace_sec': pace,
          if (pace != null) 'pace_text': SportsMapper.paceText(pace),
          'route_data': i.route.map((p) => {'lat': p.lat, 'lng': p.lng}).toList(),
          'created_at': i.startedAt.toUtc().toIso8601String(),
          'earned_xp': i.earnedXp,
        });
        if (i.earnedXp > 0) {
          await _ds.insertXpEvent(uid, i.earnedXp, 'Atividade BLDR RUN');
          await _ds.addXp(uid, i.earnedXp, 'run_tracker');
        }
      });

  @override
  Future<Result<void>> saveRoundSession(RoundSessionInput i) => _guard(() =>
      _ds.upsertRound({
        'user_id': _uid(),
        'client_id': i.clientId,
        'modality': i.modality,
        'rounds_planned': i.roundsPlanned,
        'rounds_completed': i.roundsCompleted,
        'round_sec': i.roundSec,
        'rest_sec': i.restSec,
        'work_sec': i.workSec,
        'total_sec': i.totalSec,
        'played_at': i.playedAt.toUtc().toIso8601String(),
      }));

  @override
  Future<Result<void>> deleteActivity(SportActivity a) => _guard(() {
        final table = a.kind.isGps
            ? 'user_activities'
            : a.kind == SportKind.match
                ? 'match_sessions'
                : 'round_sessions';
        return _ds.delete(table, _uid(), a.id);
      });

  @override
  Future<Result<List<ScheduledSport>>> schedule(
          {required DateTime from, required DateTime to}) =>
      _guard(() async => (await _ds.schedule(_uid(), from, to))
          .map(SportsMapper.schedule)
          .whereType<ScheduledSport>()
          .toList());

  Map<String, dynamic> _scheduleRow(ScheduleInput i) => {
        'kind': i.kind.db,
        'title': i.title,
        'scheduled_at': i.scheduledAt.toUtc().toIso8601String(),
        'duration_min': i.durationMin,
        'notes': i.notes,
        'goal_meters': i.goalMeters,
      };

  @override
  Future<Result<ScheduledSport>> createSchedule(ScheduleInput i) => _guard(() async {
        final row = await _ds.insertSchedule({'user_id': _uid(), ..._scheduleRow(i)});
        return SportsMapper.schedule(row) ??
            (throw const DataFailure('Resposta inválida da agenda.'));
      });

  @override
  Future<Result<ScheduledSport>> updateSchedule(String id, ScheduleInput i) =>
      _guard(() async {
        final row = await _ds.updateSchedule(_uid(), id, _scheduleRow(i));
        return SportsMapper.schedule(row) ??
            (throw const DataFailure('Resposta inválida da agenda.'));
      });

  @override
  Future<Result<void>> setScheduleStatus(String id, ScheduleStatus s) =>
      _guard(() => _ds.updateSchedule(_uid(), id, {
            'status': s.name,
            'completed_at': s == ScheduleStatus.done
                ? DateTime.now().toUtc().toIso8601String()
                : null,
          }));

  @override
  Future<Result<void>> deleteSchedule(String id) =>
      _guard(() => _ds.delete('sport_schedule', _uid(), id));

  @override
  Future<Result<Set<String>>> favoriteRouteIds() => _guard(() async =>
      (await _ds.favorites(_uid())).map((r) => r['activity_id'].toString()).toSet());

  @override
  Future<Result<void>> setRouteFavorite(String activityId, bool favorite) =>
      _guard(() => favorite
          ? _ds.addFavorite(_uid(), activityId)
          : _ds.removeFavorite(_uid(), activityId));
}

/// Conversão linha → entidade. Linhas corrompidas viram `null` (descartadas)
/// em vez de derrubar a lista inteira.
abstract final class SportsMapper {
  static DateTime? _date(Object? v) =>
      v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
  static int? _int(Object? v) => v is num ? v.toInt() : null;
  static double? _dbl(Object? v) => v is num ? v.toDouble() : null;

  static String paceText(int secPerKm) =>
      "${secPerKm ~/ 60}'${(secPerKm % 60).toString().padLeft(2, '0')}\"";

  static SportActivity? gps(Map<String, dynamic> m) {
    final at = _date(m['created_at']);
    final id = m['id']?.toString();
    if (at == null || id == null) return null;
    final route = <GeoPoint>[];
    final raw = m['route_data'];
    if (raw is List) {
      for (final p in raw) {
        if (p is Map) {
          final lat = _dbl(p['lat']), lng = _dbl(p['lng']);
          if (lat != null && lng != null) route.add(GeoPoint(lat, lng));
        }
      }
    }
    return SportActivity(
      id: id,
      kind: SportKind.fromDb(m['activity_type'] as String?) ?? SportKind.run,
      startedAt: at,
      title: m['title'] as String?,
      durationSec: _int(m['duration_seconds']),
      distanceMeters: _dbl(m['distance_meters']),
      route: route,
    );
  }

  static SportActivity? match(Map<String, dynamic> m) {
    final at = _date(m['played_at']);
    final id = m['id']?.toString();
    if (at == null || id == null) return null;
    var won = 0, lost = 0;
    final sets = m['sets'];
    if (sets is List) {
      for (final s in sets) {
        if (s is Map) {
          final me = _int(s['me']) ?? 0, opp = _int(s['opp']) ?? 0;
          if (me > opp) won++;
          if (opp > me) lost++;
        }
      }
    }
    return SportActivity(
      id: id,
      kind: SportKind.match,
      startedAt: at,
      modality: m['modality'] as String?,
      durationSec: _int(m['duration_sec']),
      matchResult: MatchResult.fromDb(m['result'] as String?),
      setsWon: won,
      setsLost: lost,
      intensity: _int(m['intensity']),
    );
  }

  static SportActivity? rounds(Map<String, dynamic> m) {
    final at = _date(m['played_at']);
    final id = m['id']?.toString();
    if (at == null || id == null) return null;
    return SportActivity(
      id: id,
      kind: SportKind.rounds,
      startedAt: at,
      modality: m['modality'] as String?,
      durationSec: _int(m['total_sec']),
      roundsCompleted: _int(m['rounds_completed']),
      roundsPlanned: _int(m['rounds_planned']),
      workSec: _int(m['work_sec']),
    );
  }

  static ScheduledSport? schedule(Map<String, dynamic> m) {
    final at = _date(m['scheduled_at']);
    final kind = SportKind.fromDb(m['kind'] as String?);
    final id = m['id']?.toString();
    if (at == null || kind == null || id == null) return null;
    return ScheduledSport(
      id: id,
      kind: kind,
      scheduledAt: at,
      title: m['title'] as String?,
      durationMin: _int(m['duration_min']),
      notes: m['notes'] as String?,
      goalMeters: _int(m['goal_meters']),
      status: ScheduleStatus.fromDb(m['status'] as String?),
      completedAt: _date(m['completed_at']),
    );
  }
}
