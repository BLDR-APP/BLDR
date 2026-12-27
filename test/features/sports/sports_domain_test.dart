import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/features/sports/data/repositories/sports_repository_impl.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_evolution.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_schedule.dart';
import 'package:bldr_fitness/features/sports/domain/repositories/sports_repository.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/run_tracking.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';

import 'fake_sports_repository.dart';

SportActivity act(String id, SportKind k, DateTime at,
        {double? m, int? s, String? modality}) =>
    SportActivity(
        id: id, kind: k, startedAt: at, distanceMeters: m, durationSec: s, modality: modality);

void main() {
  final now = DateTime(2026, 9, 20, 12);

  group('SportMetrics', () {
    test('pace só com distância confiável; nunca 0 inventado', () {
      expect(SportMetrics.paceSecPerKm(5000, 1530), 306);
      expect(SportMetrics.paceSecPerKm(30, 60), isNull);
      expect(SportMetrics.paceSecPerKm(null, 60), isNull);
    });
    test('pedalada usa velocidade; corrida e caminhada, pace', () {
      expect(SportMetrics.usesSpeed(SportKind.ride), isTrue);
      expect(SportMetrics.usesSpeed(SportKind.run), isFalse);
      expect(SportMetrics.usesSpeed(SportKind.walk), isFalse);
      expect(SportMetrics.speedKmh(20000, 3600), closeTo(20, 0.001));
      expect(SportMetrics.speedKmh(0, 3600), isNull);
    });
  });

  group('RunTrack', () {
    const a = LatLng(-23.55, -46.63);
    final t0 = DateTime(2026, 1, 1, 7);
    LatLng north(double m) => const Distance().offset(a, m, 0);

    test('soma passos válidos e ignora ruído parado', () {
      final r = RunTrack();
      expect(r.add(a, at: t0), isTrue);
      expect(r.add(north(1), at: t0.add(const Duration(seconds: 2))), isFalse);
      expect(r.add(north(10), at: t0.add(const Duration(seconds: 4))), isTrue);
      expect(r.distanceMeters, closeTo(10, 0.5));
    });
    test('descarta leitura imprecisa e salto impossível', () {
      final r = RunTrack()..add(a, at: t0);
      expect(r.add(north(10), accuracyM: 80, at: t0.add(const Duration(seconds: 3))), isFalse);
      expect(r.add(north(500), at: t0.add(const Duration(seconds: 2))), isFalse);
      expect(r.distanceMeters, 0);
    });
    test('pausa não soma o trecho até a retomada', () {
      final r = RunTrack()..add(a, at: t0);
      r.add(north(20), at: t0.add(const Duration(seconds: 6)));
      r.breakSegment();
      r.add(north(400), at: t0.add(const Duration(minutes: 5)));
      expect(r.distanceMeters, closeTo(20, 0.5));
      expect(r.points.length, 3);
    });
  });

  group('EvolutionCalculator', () {
    test('totais com métricas ausentes ficam nulos (sem zero inventado)', () {
      final t = EvolutionCalculator.totals([act('1', SportKind.match, now, s: null)]);
      expect(t.sessions, 1);
      expect(t.distanceMeters, isNull);
      expect(t.activeSec, isNull);
      expect(t.avgPaceSecPerKm, isNull);
    });
    test('pace médio ponderado só de corrida/caminhada (pedalada fora)', () {
      final t = EvolutionCalculator.totals([
        act('1', SportKind.run, now, m: 5000, s: 1500),
        act('2', SportKind.walk, now, m: 5000, s: 3000),
        act('3', SportKind.ride, now, m: 20000, s: 2400),
      ]);
      expect(t.avgPaceSecPerKm, 450);
      expect(t.distanceMeters, 30000);
    });
    test('compara com o período anterior e divide por esporte', () {
      final list = [
        act('1', SportKind.run, now.subtract(const Duration(days: 1)), m: 5000, s: 1500),
        act('2', SportKind.rounds, now.subtract(const Duration(days: 2)), s: 900),
        act('3', SportKind.run, now.subtract(const Duration(days: 9)), m: 3000, s: 1000),
      ];
      final e = EvolutionCalculator.compute(list, EvolutionPeriod.d7, now);
      expect(e.current.sessions, 2);
      expect(e.previous.sessions, 1);
      expect(e.sessionsDeltaPct, 100);
      expect(e.runSessions, 1);
      expect(e.timerSessions, 1);
      expect(e.unit, BucketUnit.day);
      expect(e.buckets.length, 7);
    });
    test('período vazio', () {
      expect(EvolutionCalculator.compute(const [], EvolutionPeriod.y1, now).isEmpty, isTrue);
    });
  });

  group('ScheduleInput', () {
    test('passado (com tolerância) e meta só para GPS', () {
      expect(ScheduleInput(kind: SportKind.run, scheduledAt: now.subtract(const Duration(minutes: 3))).validate(now), isNull);
      expect(ScheduleInput(kind: SportKind.run, scheduledAt: now.subtract(const Duration(hours: 1))).validate(now), ScheduleInputError.past);
      expect(ScheduleInput(kind: SportKind.match, scheduledAt: now, goalMeters: 5000).validate(now), ScheduleInputError.goal);
      expect(ScheduleInput(kind: SportKind.run, scheduledAt: now, goalMeters: 50).validate(now), ScheduleInputError.goal);
      expect(ScheduleInput(kind: SportKind.run, scheduledAt: now, notes: 'x' * 281).validate(now), ScheduleInputError.notesTooLong);
    });
  });

  group('casos de uso (repositório fake)', () {
    late FakeSportsRepository repo;
    setUp(() => repo = FakeSportsRepository());

    test('histórico unificado sem duplicidade e do mais recente', () async {
      final a = act('1', SportKind.run, now);
      repo.stored = [a, a, act('1', SportKind.match, now.add(const Duration(hours: 1)))];
      final r = await GetSportActivities(repo)(now: now.add(const Duration(days: 1)));
      final list = r.valueOrNull!;
      expect(list.length, 2, reason: 'mesmo id em tabelas diferentes não colide');
      expect(list.first.kind, SportKind.match);
    });
    test('janela limitada a 730 dias', () async {
      await GetSportActivities(repo)(days: 5000, now: now);
      expect(now.difference(repo.lastSince!).inDays, 730);
    });
    test('GPS: modalidade e duração validadas', () async {
      GpsActivityInput gps(SportKind k, int s) => GpsActivityInput(
          kind: k, distanceMeters: 100, durationSeconds: s, route: const [], earnedXp: 0, startedAt: now, title: 't');
      expect((await SaveGpsActivity(repo)(gps(SportKind.match, 10))).isFailure, isTrue);
      expect((await SaveGpsActivity(repo)(gps(SportKind.ride, 0))).isFailure, isTrue);
      expect((await SaveGpsActivity(repo)(gps(SportKind.ride, 60))).isFailure, isFalse);
      expect(repo.savedGps.single.kind, SportKind.ride);
    });
    test('Round Timer: mesmo clientId não duplica', () async {
      final id = RoundSessionInput.newClientId();
      expect(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(id), isTrue);
      final i = RoundSessionInput(clientId: id, modality: 'Boxe', roundsPlanned: 3, roundsCompleted: 3, roundSec: 180, restSec: 60, workSec: 540, totalSec: 660, playedAt: now);
      await SaveRoundSession(repo)(i);
      await SaveRoundSession(repo)(i);
      expect(repo.rounds.length, 1);
      final bad = RoundSessionInput(clientId: id, modality: 'Boxe', roundsPlanned: 3, roundsCompleted: 4, roundSec: 180, restSec: 60, workSec: 540, totalSec: 660, playedAt: now);
      expect((await SaveRoundSession(repo)(bad)).isFailure, isTrue);
    });
    test('Agenda: validação vira ValidationFailure com o código', () async {
      final r = await SaveSportSchedule(repo)(
          ScheduleInput(kind: SportKind.run, scheduledAt: now.subtract(const Duration(days: 1))),
          now: now);
      expect(r.failureOrNull, isA<ValidationFailure>());
      expect(r.failureOrNull!.cause, ScheduleInputError.past);
      final ok = await SaveSportSchedule(repo)(
          ScheduleInput(kind: SportKind.run, scheduledAt: now.add(const Duration(hours: 2)), goalMeters: 5000, notes: '  '),
          now: now);
      expect(ok.valueOrNull!.notes, isNull);
      expect(repo.sched.values.single.goalMeters, 5000);
    });
    test('Agenda do mês e exclusão', () async {
      await SaveSportSchedule(repo)(ScheduleInput(kind: SportKind.match, scheduledAt: DateTime(2026, 9, 25, 18)), now: now);
      await SaveSportSchedule(repo)(ScheduleInput(kind: SportKind.run, scheduledAt: DateTime(2026, 10, 2, 7)), now: now);
      final sep = (await GetSportSchedule(repo)(DateTime(2026, 9))).valueOrNull!;
      expect(sep.length, 1);
      await DeleteSportSchedule(repo)(sep.single.id);
      expect((await GetSportSchedule(repo)(DateTime(2026, 9))).valueOrNull, isEmpty);
    });
    test('Favoritas: adicionar/remover sem duplicar; some ao excluir a atividade', () async {
      final a = act('r1', SportKind.run, now, m: 5000, s: 1500);
      repo.stored = [a];
      await SetRouteFavorite(repo)('r1', true);
      await SetRouteFavorite(repo)('r1', true);
      expect((await GetFavoriteRouteIds(repo)()).valueOrNull, {'r1'});
      await DeleteSportActivity(repo)(a);
      expect((await GetFavoriteRouteIds(repo)()).valueOrNull, isEmpty);
    });
  });

  group('SportsMapper', () {
    test('GPS: tipo, percurso e linha corrompida descartada', () {
      final g = SportsMapper.gps({
        'id': 7, 'created_at': '2026-09-20T10:00:00Z', 'activity_type': 'ride',
        'distance_meters': 12000, 'duration_seconds': 2400,
        'route_data': [{'lat': 1, 'lng': 2}, {'lat': 'x'}],
      })!;
      expect(g.kind, SportKind.ride);
      expect(g.route.length, 1);
      expect(SportsMapper.gps({'id': 1}), isNull);
    });
    test('linha antiga sem activity_type vira corrida', () {
      expect(SportsMapper.gps({'id': 1, 'created_at': '2026-01-01T00:00:00Z'})!.kind, SportKind.run);
    });
    test('partida conta sets; rounds e agenda', () {
      final m = SportsMapper.match({
        'id': 'm', 'played_at': '2026-09-20T10:00:00Z', 'result': 'win',
        'sets': [{'me': 6, 'opp': 3}, {'me': 4, 'opp': 6}, {'me': 7, 'opp': 5}],
      })!;
      expect((m.setsWon, m.setsLost, m.matchResult), (2, 1, MatchResult.win));
      final r = SportsMapper.rounds({'id': 'r', 'played_at': '2026-09-20T10:00:00Z', 'rounds_completed': 3, 'rounds_planned': 6, 'work_sec': 540, 'total_sec': 720})!;
      expect(r.roundsCompleted, 3);
      final s = SportsMapper.schedule({'id': 's', 'kind': 'run', 'scheduled_at': '2026-09-20T21:30:00Z', 'goal_meters': 5000, 'status': 'planned'})!;
      expect(s.goalMeters, 5000);
      expect(SportsMapper.schedule({'id': 's', 'kind': 'yoga', 'scheduled_at': '2026-09-20T21:30:00Z'}), isNull);
      expect(SportsMapper.paceText(306), "5'06\"");
    });
  });
}
