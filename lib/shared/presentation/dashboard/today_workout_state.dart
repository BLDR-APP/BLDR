/// Estado do card "Treino de hoje" (Home v2). Função pura — testada.
/// Aplica, na ordem, as regras que o app já tinha:
/// treino não concluído → concluído hoje → template no plano de hoje →
/// `PlanDay.isRestDay` → sem plano.
/// `unavailable` (BL-39): o dia tem treino planejado só pelo nome, sem
/// template — "Treino indisponível", com acesso à Minha Semana.
enum TodayWorkoutState { inProgress, done, planned, rest, unavailable, noPlan }

TodayWorkoutState resolveTodayWorkoutState({
  required bool hasUnfinishedWorkout,
  required bool completedToday,
  required bool hasTodayTemplate,
  required bool todayIsRestDay,
  bool todayIsUnavailable = false,
}) {
  if (hasUnfinishedWorkout) return TodayWorkoutState.inProgress;
  if (completedToday) return TodayWorkoutState.done;
  if (hasTodayTemplate) return TodayWorkoutState.planned;
  if (todayIsRestDay) return TodayWorkoutState.rest;
  if (todayIsUnavailable) return TodayWorkoutState.unavailable;
  return TodayWorkoutState.noPlan;
}
