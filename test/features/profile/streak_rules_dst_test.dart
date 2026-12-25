import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';

/// Rodar também com `TZ=America/New_York` (horário de verão real):
///   TZ=America/New_York flutter test test/features/profile/streak_rules_dst_test.dart
void main() {
  Set<DateTime> days(List<List<int>> ymd) =>
      {for (final d in ymd) DateTime(d[0], d[1], d[2])};

  group('StreakRules — calendário, não Duration', () {
    test('atravessa o início do horário de verão (dia de 23 h)', () {
      final s = StreakRules.summarize(
          days([[2026, 3, 7], [2026, 3, 8], [2026, 3, 9]]),
          DateTime(2026, 3, 9));
      expect(s.current, 3);
      expect(s.best, 3);
    });

    test('atravessa o fim do horário de verão (dia de 25 h)', () {
      final s = StreakRules.summarize(
          days([[2026, 10, 31], [2026, 11, 1], [2026, 11, 2]]),
          DateTime(2026, 11, 2));
      expect(s.current, 3);
    });

    test('Brasil (sem DST desde 2019) e virada de mês/ano', () {
      final s = StreakRules.summarize(
          days([[2026, 12, 30], [2026, 12, 31], [2027, 1, 1]]),
          DateTime(2027, 1, 1));
      expect(s.current, 3);
    });

    test('melhor nunca é menor que a atual', () {
      final s = StreakRules.summarize(
          days([[2026, 12, 23], [2026, 12, 24], [2026, 12, 25]]),
          DateTime(2026, 12, 25));
      expect(s.best, greaterThanOrEqualTo(s.current));
    });

    test('melhor sequência antiga maior que a atual', () {
      final s = StreakRules.summarize(
          days([
            [2026, 1, 1], [2026, 1, 2], [2026, 1, 3], [2026, 1, 4],
            [2026, 12, 25],
          ]),
          DateTime(2026, 12, 25));
      expect(s.current, 1);
      expect(s.best, 4);
    });

    test('sem treino hoje: atual 0 (mesma regra de GetCurrentStreak)', () {
      final s = StreakRules.summarize(
          days([[2026, 12, 23], [2026, 12, 24]]), DateTime(2026, 12, 25));
      expect(s.current, 0);
      expect(s.best, 2);
    });

    test('horas dentro do dia são ignoradas (vários treinos = 1 dia)', () {
      final s = StreakRules.summarize({
        DateTime(2026, 12, 25, 6),
        DateTime(2026, 12, 25, 19),
        DateTime(2026, 12, 24, 23, 59),
      }, DateTime(2026, 12, 25, 12));
      expect(s.current, 2);
    });
  });
}
