import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart'
    as club;
import 'package:bldr_fitness/features/onboarding/domain/entities/onboarding_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/paused_workout_summary.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/weekly_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_session.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_template.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/week_plan_usecases.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart'
    as uc;
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/active_workout_card_widget.dart';
import 'package:bldr_fitness/shared/providers/workout_session_provider.dart';

/// BL-39 (C6) — harness localizado do card "Treino de hoje" da Home:
/// use cases falsos via `implements`, sem mudar a tela.
class _Auth implements AuthRepository {
  @override
  bool get isAuthenticated => true;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _History implements uc.GetWorkoutHistory {
  @override
  Future<Result<List<WorkoutSession>>> call(
          {String? userId, bool completedOnly = false, int limit = 20}) async =>
      const Result.success([]);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Consolidated implements club.GetConsolidatedWorkoutHistory {
  @override
  Future<Result<List<WorkoutSession>>> call(
          {String? userId, bool completedOnly = false, int limit = 100}) async =>
      const Result.success([]);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Paused implements uc.GetPausedWorkouts {
  @override
  Future<Result<List<PausedWorkoutSummary>>> call({int limit = 2}) async =>
      const Result.success([]);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _PausedClub implements club.GetPausedClubWorkouts {
  @override
  Future<Result<List<PausedWorkoutSummary>>> call({int limit = 2}) async =>
      const Result.success([]);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Config implements uc.GetWeeklyPlanConfig {
  @override
  Future<Result<WeeklyPlanConfig>> call() async =>
      const Result.success(WeeklyPlanConfig());
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Plan implements GetWeekPlan {
  _Plan(this.result);
  Result<List<PlanDay>> result;
  @override
  Future<Result<List<PlanDay>>> call(DateTime weekStart) async => result;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Details implements uc.GetTemplateWithExercises {
  @override
  Future<Result<WorkoutTemplate?>> call(String id) async =>
      Result.success(WorkoutTemplate(id: id, name: 'Push A', isPublic: false));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  final today = DateTime.now().weekday;
  late _Plan plan;

  setUp(() {
    getIt.reset();
    plan = _Plan(const Result.success([]));
    getIt
      ..registerSingleton<SwrCache>(SwrCache())
      ..registerSingleton<AuthRepository>(_Auth())
      ..registerFactory<uc.GetWorkoutHistory>(() => _History())
      ..registerFactory<club.GetConsolidatedWorkoutHistory>(
          () => _Consolidated())
      ..registerFactory<uc.GetPausedWorkouts>(() => _Paused())
      ..registerFactory<club.GetPausedClubWorkouts>(() => _PausedClub())
      ..registerFactory<uc.GetWeeklyPlanConfig>(() => _Config())
      ..registerFactory<GetWeekPlan>(() => plan)
      ..registerFactory<uc.GetTemplateWithExercises>(() => _Details());
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester t, {String lang = 'pt'}) async {
    await t.pumpWidget(Sizer(
      builder: (_, __, ___) => ChangeNotifierProvider(
        create: (_) => WorkoutSessionProvider(),
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
              body: SingleChildScrollView(
                  child: ActiveWorkoutCardWidget(onStartPressed: () {}))),
        ),
      ),
    ));
    await t.pumpAndSettle();
  }

  PlanDay day({String tipo = 'treino', WorkoutTemplate? t}) =>
      PlanDay(diaSemana: today, tipo: tipo, treino: t);

  testWidgets('treino válido → card planejado (sem "indisponível")', (t) async {
    plan.result = Result.success([
      day(t: const WorkoutTemplate(id: 't1', name: 'Push A', isPublic: false)),
    ]);
    await pump(t);
    expect(find.text('Push A'), findsWidgets);
    expect(find.text('Treino indisponível'), findsNothing);
  });

  testWidgets('linha órfã → "Treino indisponível" + AJUSTAR PLANEJAMENTO',
      (t) async {
    plan.result = Result.success(
        [day(t: const WorkoutTemplate(name: 'Teste 2', isPublic: false))]);
    await pump(t);
    expect(find.text('Treino indisponível'), findsOneWidget);
    expect(find.textContaining('AJUSTAR PLANEJAMENTO'), findsOneWidget);
    expect(find.text('Sem treino planejado'), findsNothing);
  });

  testWidgets('sem treino → "Sem treino planejado"', (t) async {
    await pump(t);
    expect(find.text('Sem treino planejado'), findsOneWidget);
  });

  testWidgets('descanso → não é indisponível nem sem plano', (t) async {
    plan.result = Result.success([
      day(
          tipo: 'descanso',
          t: const WorkoutTemplate(name: 'Teste 2', isPublic: false)),
    ]);
    await pump(t);
    expect(find.text('Treino indisponível'), findsNothing);
    expect(find.text('Sem treino planejado'), findsNothing);
  });

  testWidgets('falha ao ler o plano → erro, nunca "Sem treino planejado"',
      (t) async {
    plan.result = const Result.failure(ServerFailure('Sem conexão.'));
    await pump(t);
    expect(find.text('Sem treino planejado'), findsNothing);
    expect(find.text('Treino indisponível'), findsNothing);
  });

  for (final (lang, title) in [
    ('en', 'Workout unavailable'),
    ('it', 'Allenamento non disponibile'),
  ]) {
    testWidgets('indisponível em $lang', (t) async {
      plan.result = Result.success(
          [day(t: const WorkoutTemplate(name: 'Teste 2', isPublic: false))]);
      await pump(t, lang: lang);
      expect(find.text(title), findsOneWidget);
    });
  }
}
