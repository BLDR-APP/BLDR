import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_schedule.dart';
import 'package:bldr_fitness/features/sports/domain/repositories/sports_repository.dart';

/// Repositório em memória para testes (simula RLS: um único usuário).
class FakeSportsRepository implements SportsRepository {
  List<SportActivity> stored = [];
  final List<GpsActivityInput> savedGps = [];
  final Map<String, RoundSessionInput> rounds = {}; // clientId → sessão
  final Map<String, ScheduledSport> sched = {};
  final Set<String> favs = {};
  DateTime? lastSince;
  bool fail = false;
  int _id = 0;

  Result<T> _ok<T>(T v) =>
      fail ? Result<T>.failure(const ServerFailure('falha')) : Result.success(v);

  @override
  Future<Result<List<SportActivity>>> activities({required DateTime since}) async {
    lastSince = since;
    return _ok(stored.where((a) => !a.startedAt.isBefore(since)).toList());
  }

  @override
  Future<Result<void>> saveGpsActivity(GpsActivityInput input) async {
    if (fail) return const Result.failure(ServerFailure('falha'));
    savedGps.add(input);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> saveRoundSession(RoundSessionInput input) async {
    if (fail) return const Result.failure(ServerFailure('falha'));
    rounds.putIfAbsent(input.clientId, () => input); // upsert idempotente
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteActivity(SportActivity activity) async {
    stored.removeWhere((a) => a.key == activity.key);
    favs.remove(activity.id);
    return _ok(null);
  }

  @override
  Future<Result<List<ScheduledSport>>> schedule(
          {required DateTime from, required DateTime to}) async =>
      _ok(sched.values
          .where((s) => !s.scheduledAt.isBefore(from) && s.scheduledAt.isBefore(to))
          .toList());

  ScheduledSport _from(String id, ScheduleInput i) => ScheduledSport(
        id: id,
        kind: i.kind,
        scheduledAt: i.scheduledAt,
        title: i.title,
        durationMin: i.durationMin,
        notes: i.notes,
        goalMeters: i.goalMeters,
      );

  @override
  Future<Result<ScheduledSport>> createSchedule(ScheduleInput input) async {
    final s = _from('s${_id++}', input);
    sched[s.id] = s;
    return _ok(s);
  }

  @override
  Future<Result<ScheduledSport>> updateSchedule(String id, ScheduleInput input) async {
    final s = _from(id, input);
    sched[id] = s;
    return _ok(s);
  }

  @override
  Future<Result<void>> setScheduleStatus(String id, ScheduleStatus status) async {
    final s = sched[id]!;
    sched[id] = ScheduledSport(
        id: s.id, kind: s.kind, scheduledAt: s.scheduledAt, status: status);
    return _ok(null);
  }

  @override
  Future<Result<void>> deleteSchedule(String id) async {
    sched.remove(id);
    return _ok(null);
  }

  @override
  Future<Result<Set<String>>> favoriteRouteIds() async => _ok({...favs});

  @override
  Future<Result<void>> setRouteFavorite(String activityId, bool favorite) async {
    favorite ? favs.add(activityId) : favs.remove(activityId);
    return _ok(null);
  }
}
