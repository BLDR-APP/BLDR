import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Tipos de sinal que o card "CRUZANDO SEU CONTEXTO BLDR" (56:22) pode
/// mostrar. Cada um só entra se o dado existir no contexto que o app
/// realmente envia ao HAVOK (`_buildContext`) — nunca um sinal inventado.
enum HavokSignalKind { workouts, nutrition, sleep, streak }

class HavokThinkingSignals {
  final List<HavokSignalKind> kinds;
  final List<HavokV2Signal> rows;
  const HavokThinkingSignals(this.kinds, this.rows);

  static const empty = HavokThinkingSignals([], []);
}

num? _num(Object? v) => v is num ? v : null;

/// Monta os sinais a partir do contexto real.
///
/// - Treinos: `workouts.completedThisWeek` (com o plano semanal, se houver).
/// - Nutrição: só com meta de proteína > 0 (mesma regra de `_buildContext`).
/// - Sono: só com wearable conectado e dado de hoje. Hoje o único wearable
///   com dado no app é o WHOOP (`whoop.sleep`); Garmin é processado só no
///   servidor e Apple Health não é lido para o HAVOK — por isso não aparecem.
/// - Sequência: só com pelo menos 1 dia.
HavokThinkingSignals havokThinkingSignals(
    Map<String, dynamic> ctx, AppLocalizations l) {
  final kinds = <HavokSignalKind>[];
  final rows = <HavokV2Signal>[];

  final workouts = ctx['workouts'];
  if (workouts is Map) {
    final done = _num(workouts['completedThisWeek'])?.toInt();
    if (done != null) {
      final plan = ctx['planAdherence'];
      final planned =
          plan is Map ? _num(plan['plannedThisWeek'])?.toInt() ?? 0 : 0;
      kinds.add(HavokSignalKind.workouts);
      rows.add(HavokV2Signal(
          l.havok3_sig_workouts,
          planned > 0
              ? l.havok3_sig_workouts_value(done, planned)
              : l.havok3_sig_workouts_count(done)));
    }
  }

  final nutrition = ctx['nutrition'];
  if (nutrition is Map) {
    final protein = _num(nutrition['protein']);
    final goal = _num(nutrition['proteinGoal']);
    if (protein != null && goal != null && goal > 0) {
      kinds.add(HavokSignalKind.nutrition);
      rows.add(HavokV2Signal(
          l.havok3_sig_nutrition,
          l.havok3_sig_nutrition_value(
              '${protein.round()}', '${goal.round()}')));
    }
  }

  final whoop = ctx['whoop'];
  if (whoop is Map) {
    final sleep = _num(whoop['sleep']);
    if (sleep != null && sleep > 0) {
      kinds.add(HavokSignalKind.sleep);
      rows.add(HavokV2Signal(l.havok3_sig_sleep('WHOOP'), '${sleep.round()}%'));
    }
  }

  final streak = ctx['streak'];
  if (streak is Map) {
    final days = _num(streak['days'])?.toInt() ?? 0;
    if (days > 0) {
      kinds.add(HavokSignalKind.streak);
      rows.add(
          HavokV2Signal(l.havok3_sig_streak, l.havok3_sig_streak_value(days)));
    }
  }

  return HavokThinkingSignals(kinds, rows);
}

/// Texto do selo "Contexto analisado · Treinos, sono e sequência".
String havokContextPillText(List<HavokSignalKind> kinds, AppLocalizations l) {
  if (kinds.isEmpty) return l.havok3_context_done;
  final names = [
    for (final k in kinds)
      switch (k) {
        HavokSignalKind.workouts => l.havok3_short_workouts,
        HavokSignalKind.nutrition => l.havok3_short_nutrition,
        HavokSignalKind.sleep => l.havok3_short_sleep,
        HavokSignalKind.streak => l.havok3_short_streak,
      }
  ];
  final list = names.join(', ');
  return l.havok3_context_done_with(
      list.substring(0, 1).toUpperCase() + list.substring(1));
}
