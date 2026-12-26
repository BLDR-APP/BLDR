import 'package:bldr_fitness/features/onboarding/domain/entities/onboarding_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_template.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_session.dart';

/// Resolve o treino explicitamente atribuído em `weekly_plan_days` pelo ID.
/// Não usa nome do split nem escolhe um template default.
abstract final class TodayWorkoutResolver {
  /// BL-39 — referência de treino indisponível CONFIRMADA: dia de treino
  /// cuja linha (já lida do backend) guarda só o nome, sem ID de template —
  /// o template foi excluído (FK `ON DELETE SET NULL`) ou é um plano legado
  /// sem ID. Não é iniciável. Regra única para Home, Hub, Minha Semana e
  /// widget. Falha de rede nunca chega aqui (o plano não é lido).
  static bool isUnavailable(PlanDay? day) {
    if (day == null || day.isRestDay) return false;
    final t = day.treino;
    if (t == null) return false;
    final id = t.id;
    return (id == null || id.isEmpty) && t.name.trim().isNotEmpty;
  }

  /// Linha do dia [weekday] (1–7) no plano efetivo, se houver.
  static PlanDay? dayOf(Iterable<PlanDay> plan, int weekday) {
    for (final d in plan) {
      if (d.diaSemana == weekday) return d;
    }
    return null;
  }

  static WorkoutSession? completedOnDate({
    required Iterable<WorkoutSession> sessions,
    required DateTime date,
  }) {
    for (final session in sessions) {
      final completedAt = session.completedAt?.toLocal();
      if (completedAt != null &&
          completedAt.year == date.year &&
          completedAt.month == date.month &&
          completedAt.day == date.day) {
        return session;
      }
    }
    return null;
  }

  static WorkoutTemplate? resolve({
    required Iterable<PlanDay> plan,
    required Iterable<WorkoutTemplate> templates,
    required int weekday,
  }) {
    PlanDay? today;
    for (final day in plan) {
      if (day.diaSemana == weekday) {
        today = day;
        break;
      }
    }
    // Dia de descanso pode guardar o template para quando voltar a treino;
    // enquanto for descanso, não há treino do dia.
    if (today?.isRestDay ?? false) return null;
    final assigned = today?.treino;
    final assignedId = assigned?.id;
    if (assignedId == null || assignedId.isEmpty) return null;
    for (final template in templates) {
      if (template.id == assignedId) return template;
    }
    return null;
  }
}
