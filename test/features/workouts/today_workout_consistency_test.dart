import 'package:bldr_fitness/features/onboarding/domain/entities/onboarding_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/today_workout_resolver.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/week_override.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_template.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/today_workout_state.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workouts/domain/repositories/weekly_plan_repository.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/week_plan_usecases.dart';
import 'package:bldr_fitness/features/workouts/presentation/widgets/template_delete_confirmation.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo implements WeeklyPlanRepository {
  List<PlanDay> recurring = [];
  final Map<String, List<WeekOverride>> overrides = {};
  bool failPlan = false;

  @override
  Future<Result<List<PlanDay>>> getWeeklyPlan() async => failPlan
      ? const Result.failure(ServerFailure('Sem conexão.'))
      : Result.success(recurring);

  @override
  Future<Result<List<WeekOverride>>> getOverrides(DateTime weekStart) async =>
      Result.success(overrides[WeekCalendar.toDateString(weekStart)] ?? []);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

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

  // ── BL-39 P2: referência indisponível ─────────────────────────────────
  group('isUnavailable (regra única)', () {
    const orphan = WorkoutTemplate(name: 'Teste 2', isPublic: false);
    test('linha órfã confirmada', () {
      expect(TodayWorkoutResolver.isUnavailable(day(6, treino: orphan)), isTrue);
    });
    test('treino válido, sem treino, descanso e nome vazio não são órfãos', () {
      expect(TodayWorkoutResolver.isUnavailable(day(6, treino: tpl)), isFalse);
      expect(TodayWorkoutResolver.isUnavailable(day(6)), isFalse);
      expect(TodayWorkoutResolver.isUnavailable(null), isFalse);
      expect(
          TodayWorkoutResolver.isUnavailable(
              day(6, tipo: 'descanso', treino: orphan)),
          isFalse);
      expect(
          TodayWorkoutResolver.isUnavailable(day(6,
              treino: const WorkoutTemplate(name: ' ', isPublic: false))),
          isFalse);
    });
    test('estado da Home: indisponível vem depois de descanso, antes de sem plano',
        () {
      TodayWorkoutState st({bool rest = false, bool unav = false,
              bool planned = false, bool done = false, bool active = false}) =>
          resolveTodayWorkoutState(
            hasUnfinishedWorkout: active,
            completedToday: done,
            hasTodayTemplate: planned,
            todayIsRestDay: rest,
            todayIsUnavailable: unav,
          );
      expect(st(unav: true), TodayWorkoutState.unavailable);
      expect(st(unav: true, rest: true), TodayWorkoutState.rest);
      expect(st(unav: true, done: true), TodayWorkoutState.done);
      expect(st(unav: true, active: true), TodayWorkoutState.inProgress);
      expect(st(), TodayWorkoutState.noPlan);
    });
    test('ajuste da semana com treino válido substitui a linha órfã', () {
      final merged = WeekPlanMerger.merge([day(6, treino: orphan)], [
        WeekOverride(
            weekStart: DateTime(2026, 12, 21),
            diaSemana: 6,
            tipo: 'treino',
            treino: tpl),
      ]);
      final today = TodayWorkoutResolver.dayOf(merged, 6);
      expect(TodayWorkoutResolver.isUnavailable(today), isFalse);
      expect(homeHasTodayTemplate(merged, 6), isTrue);
    });
  });

  // ── BL-39 P3: vínculos antes da exclusão ──────────────────────────────
  group('GetTemplatePlanUsage', () {
    final now = DateTime(2026, 12, 26);
    test('sem vínculos → 0', () async {
      final repo = _FakeRepo()..recurring = [day(1, treino: tpl)];
      expect((await GetTemplatePlanUsage(repo)('outro', now: now)).valueOrNull,
          0);
    });
    test('um e vários dias (recorrente + ajustes futuros); descanso não conta',
        () async {
      final repo = _FakeRepo()
        ..recurring = [
          day(1, treino: tpl),
          day(3, treino: tpl),
          day(5, tipo: 'descanso', treino: tpl),
        ];
      repo.overrides['2027-01-04'] = [
        WeekOverride(
            weekStart: DateTime(2027, 1, 4),
            diaSemana: 2,
            tipo: 'treino',
            treino: tpl),
      ];
      expect((await GetTemplatePlanUsage(repo)('t1', now: now)).valueOrNull, 3);
    });
    test('falha de consulta → Failure (a tela usa o diálogo atual)', () async {
      final repo = _FakeRepo()..failPlan = true;
      expect((await GetTemplatePlanUsage(repo)('t1', now: now)).isFailure,
          isTrue);
    });
  });

  group('confirmTemplateDeletion', () {
    late _FakeRepo repo;
    setUp(() {
      repo = _FakeRepo();
      if (getIt.isRegistered<GetTemplatePlanUsage>()) {
        getIt.unregister<GetTemplatePlanUsage>();
      }
      getIt.registerFactory(() => GetTemplatePlanUsage(repo));
    });
    tearDown(() => getIt.unregister<GetTemplatePlanUsage>());

    Future<bool?> run(WidgetTester tester, Locale locale,
        {bool confirm = true}) async {
      bool? result;
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (ctx) => TextButton(
            onPressed: () async => result = await confirmTemplateDeletion(ctx,
                templateId: 't1',
                fallbackTitle: 'Excluir?',
                fallbackMessage: 'Mensagem atual',
                fallbackConfirm: 'Excluir'),
            child: const Text('go'),
          ),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('sem vínculos mantém o diálogo atual', (tester) async {
      await run(tester, const Locale('pt'));
      expect(find.text('Mensagem atual'), findsOneWidget);
    });

    for (final (locale, title) in [
      (const Locale('pt'), 'Excluir treino?'),
      (const Locale('en'), 'Delete workout?'),
      (const Locale('it'), "Eliminare l'allenamento?"),
    ]) {
      testWidgets('com vínculos avisa (${locale.languageCode})', (tester) async {
        repo.recurring = [day(2, treino: tpl), day(4, treino: tpl)];
        await run(tester, locale);
        expect(find.text(title), findsOneWidget);
        expect(find.textContaining('2'), findsWidgets);
      });
    }

    testWidgets('cancelar não exclui', (tester) async {
      repo.recurring = [day(2, treino: tpl)];
      String? cancel;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (ctx) {
          cancel = null;
          return TextButton(
            onPressed: () async {
              final ok = await confirmTemplateDeletion(ctx,
                  templateId: 't1',
                  fallbackTitle: 'x',
                  fallbackMessage: 'y',
                  fallbackConfirm: 'z');
              cancel = ok ? 'deleted' : 'kept';
            },
            child: const Text('go'),
          );
        }),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(
          AppLocalizations.of(tester.element(find.text('go'))).common_cancel));
      await tester.pumpAndSettle();
      expect(cancel, 'kept');
    });
  });
}
