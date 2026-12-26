import 'package:bldr_fitness/features/onboarding/domain/entities/onboarding_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/today_workout_resolver.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/week_override.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_template.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/today_workout_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Today's Workout Consistency Audit (TODAYS_WORKOUT_CONSISTENCY_AUDIT.md).
/// Fixa o contrato atual: Home e Hub só tratam como "treino do dia" uma linha
/// com ID de template; linha só com nome (template excluído → FK SET NULL)
/// não é iniciável. Minha Semana mostra o nome (MINHA_SEMANA.md D4).
void main() {
  const tpl = WorkoutTemplate(id: 't1', name: 'Push A', isPublic: false);

  PlanDay day(int d, {String tipo = 'treino', WorkoutTemplate? treino}) =>
      PlanDay(diaSemana: d, tipo: tipo, treino: treino);

  // Mesma regra do card da Home (active_workout_card_widget.dart).
  bool homeHasTodayTemplate(List<PlanDay> plan, int weekday) {
    final row = plan.where((d) => d.diaSemana == weekday).firstOrNull;
    return row?.treino?.id != null && !row!.isRestDay;
  }

  test('treino planejado hoje: Home e Hub resolvem o mesmo template', () {
    final plan = [day(6, treino: tpl)];
    expect(TodayWorkoutResolver.resolve(plan: plan, templates: [tpl], weekday: 6),
        tpl);
    expect(homeHasTodayTemplate(plan, 6), isTrue);
  });

  test('linha órfã (só nome, sem ID): nenhuma superfície a torna iniciável',
      () {
    final orphan = const WorkoutTemplate(name: 'Teste 2', isPublic: false);
    final plan = [day(6, treino: orphan)];
    expect(
        TodayWorkoutResolver.resolve(plan: plan, templates: [tpl], weekday: 6),
        isNull);
    expect(homeHasTodayTemplate(plan, 6), isFalse);
    // Causa raiz documentada: o card cai em "Sem treino planejado".
    expect(
        resolveTodayWorkoutState(
          hasUnfinishedWorkout: false,
          completedToday: false,
          hasTodayTemplate: homeHasTodayTemplate(plan, 6),
          todayIsRestDay: false,
        ),
        TodayWorkoutState.noPlan);
  });

  test('descanso com template guardado não é treino do dia', () {
    final plan = [day(6, tipo: 'descanso', treino: tpl)];
    expect(TodayWorkoutResolver.resolve(plan: plan, templates: [tpl], weekday: 6),
        isNull);
    expect(homeHasTodayTemplate(plan, 6), isFalse);
  });

  test('sem linha para hoje: sem treino', () {
    final plan = [day(5, treino: tpl)];
    expect(TodayWorkoutResolver.resolve(plan: plan, templates: [tpl], weekday: 6),
        isNull);
  });

  test('ajuste da semana substitui o recorrente para todas as superfícies', () {
    const other = WorkoutTemplate(id: 't2', name: 'Pull B', isPublic: false);
    final merged = WeekPlanMerger.merge([day(6, treino: tpl)], [
      WeekOverride(weekStart: DateTime(2026, 12, 21), diaSemana: 6, tipo: 'treino', treino: other),
    ]);
    expect(
        TodayWorkoutResolver.resolve(
            plan: merged, templates: [tpl, other], weekday: 6),
        other);
    expect(homeHasTodayTemplate(merged, 6), isTrue);
  });

  test('virada da semana: sábado e domingo ficam na semana da segunda', () {
    final sat = DateTime(2026, 12, 26, 23, 59);
    final sun = DateTime(2026, 12, 27, 0, 1);
    final mon = DateTime(2026, 12, 28, 0, 1);
    expect(WeekCalendar.weekStartFor(sat), DateTime(2026, 12, 21));
    expect(WeekCalendar.weekStartFor(sun), DateTime(2026, 12, 21));
    expect(WeekCalendar.weekStartFor(mon), DateTime(2026, 12, 28));
  });
}
