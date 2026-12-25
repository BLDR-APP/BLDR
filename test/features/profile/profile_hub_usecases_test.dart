import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart';

import 'profile_fakes.dart';

void main() {
  DateTime day(int y, int m, int d) => DateTime(y, m, d);

  group('StreakRules', () {
    final today = day(2026, 12, 25);

    test('sem treinos: atual 0, melhor 0', () {
      final s = StreakRules.summarize({}, today);
      expect(s.current, 0);
      expect(s.best, 0);
      expect(s.lastSevenDays, everyElement(isFalse));
    });

    test('atual conta de hoje para trás e para no primeiro buraco', () {
      final s = StreakRules.summarize(
          {day(2026, 12, 25), day(2026, 12, 24), day(2026, 12, 22)}, today);
      expect(s.current, 2);
      expect(s.best, 2);
    });

    test('hoje sem treino zera a atual (mesma regra do GetCurrentStreak)', () {
      final s = StreakRules.summarize({day(2026, 12, 24), day(2026, 12, 23)}, today);
      expect(s.current, 0);
      expect(s.best, 2);
    });

    test('melhor sequência histórica maior que a atual', () {
      final days = {
        for (var i = 1; i <= 21; i++) day(2026, 10, i),
        day(2026, 12, 25),
      };
      final s = StreakRules.summarize(days, today);
      expect(s.current, 1);
      expect(s.best, 21);
    });

    test('atravessa virada de mês e de ano', () {
      final s = StreakRules.summarize(
          {day(2026, 12, 31), day(2027, 1, 1), day(2027, 1, 2)}, day(2027, 1, 2));
      expect(s.current, 3);
      expect(s.best, 3);
    });

    test('últimos 7 dias em ordem, com o dia da semana', () {
      final s = StreakRules.summarize({today, day(2026, 12, 19)}, today);
      expect(s.lastSevenDays, [true, false, false, false, false, false, true]);
      expect(s.lastSevenWeekdays.last, DateTime.friday);
    });
  });

  group('GetStreakSummary', () {
    DateTime ago(int n, {int hour = 12}) {
      final now = DateTime.now().toUtc();
      return DateTime.utc(now.year, now.month, now.day - n, hour);
    }

    test('atual idêntica ao GetCurrentStreak para o mesmo histórico', () async {
      final personal = FakePersonal([
        sessionAt('a', ago(0)),
        sessionAt('b', ago(1)),
        sessionAt('c', ago(2)),
        sessionAt('d', ago(5)),
        sessionAt('e', ago(6)),
        sessionAt('f', ago(7)),
        sessionAt('g', ago(8)),
      ]);
      final club = FakeClub([sessionAt('h', ago(9))]);
      final current = await GetCurrentStreak(personal, club)();
      final summary = await GetStreakSummary(personal, club)();
      expect(summary.valueOrNull!.current, current.valueOrNull);
      expect(summary.valueOrNull!.current, 3);
      expect(summary.valueOrNull!.best, 5); // dias 5..9
      expect(summary.valueOrNull!.bestIsLowerBound, isFalse);
    });

    test('usa o fuso do usuário como o GetCurrentStreak', () async {
      // 02:00 UTC de hoje ainda é "ontem" em São Paulo (UTC-3).
      final now = DateTime.now().toUtc();
      final early = DateTime.utc(now.year, now.month, now.day, 2);
      final personal = FakePersonal([sessionAt('a', early)]);
      final club = FakeClub([]);
      final tz = FakeTimezone('America/Sao_Paulo');
      final current = await GetCurrentStreak(personal, club,
          timezoneRepository: tz, userId: () => 'u1')();
      final summary = await GetStreakSummary(personal, club,
          timezoneRepository: tz, userId: () => 'u1', now: () => now)();
      expect(summary.valueOrNull!.current, current.valueOrNull);
    });

    test('histórico no limite marca o melhor como "pelo menos"', () async {
      final many = [
        for (var i = 0; i < GetStreakSummary.historyLimit; i++)
          sessionAt('s$i', ago(i % 3)),
      ];
      final summary =
          await GetStreakSummary(FakePersonal(many), FakeClub([]))();
      expect(summary.valueOrNull!.bestIsLowerBound, isTrue);
    });

    test('falha do repositório vira Failure', () async {
      final personal = FakePersonal([])
        ..failure = const ServerFailure('Sem histórico');
      final r = await GetStreakSummary(personal, FakeClub([]))();
      expect(r.failureOrNull?.message, 'Sem histórico');
    });
  });

  group('UpdateProfileIdentity', () {
    late FakeProfileHubRepository repo;
    late UpdateProfileIdentity update;
    setUp(() {
      repo = FakeProfileHubRepository();
      update = UpdateProfileIdentity(repo);
    });

    test('nome curto é recusado sem chamar o repositório', () async {
      final r = await update(fullName: ' a ');
      expect(r.failureOrNull, isA<ValidationFailure>());
      expect(repo.updates, isEmpty);
    });

    test('username inválido é recusado', () async {
      final r = await update(fullName: 'Ana', username: 'Ana Souza!');
      expect(r.failureOrNull, isA<ValidationFailure>());
    });

    test('bio acima de 160 é recusada; 160 exatos passam', () async {
      final over = await update(fullName: 'Ana', bio: 'x' * 161);
      expect(over.failureOrNull, isA<ValidationFailure>());
      final ok = await update(fullName: 'Ana', bio: 'x' * 160);
      expect(ok.isSuccess, isTrue);
    });

    test('normaliza username e apara textos', () async {
      await update(fullName: '  Ana  ', username: ' Ana.S ', bio: ' oi ');
      expect(repo.updates.single,
          {'fullName': 'Ana', 'username': 'ana.s', 'bio': 'oi'});
    });

    test('username vazio não altera o atual', () async {
      await update(fullName: 'Ana', username: '');
      expect(repo.updates.single['username'], isNull);
    });
  });

  group('ProfileProgression', () {
    test('limiares iguais à tela anterior', () {
      expect(const ProfileProgression(xpTotal: 0).level, 1);
      expect(const ProfileProgression(xpTotal: 999).level, 1);
      expect(const ProfileProgression(xpTotal: 1000).level, 2);
      expect(const ProfileProgression(xpTotal: 2500).level, 3);
      expect(const ProfileProgression(xpTotal: 5000).level, 4);
      expect(const ProfileProgression(xpTotal: 12666).level, 5);
    });

    test('nível máximo usa +10.000 XP como meta (como antes)', () {
      const p = ProfileProgression(xpTotal: 12666);
      expect(p.nextLevelXp, 20000);
      expect(p.progress, closeTo(0.2666, 0.001));
    });
  });

  test('FollowEntry usa username quando não há nome', () {
    expect(const FollowEntry(userId: 'x', username: 'ana').displayName, 'ana');
  });
}
