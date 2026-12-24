import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/plan_detail_screen.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_exercise_labels.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/bldr_muscle.dart';
import 'package:bldr_fitness/l10n/app_localizations_pt.dart';

import 'wlib_harness.dart';

class _NoMedia implements ExerciseMediaRepository {
  int calls = 0;
  @override
  Future<Result<String?>> gifUrl(String id) async {
    calls++;
    return const Result.success(null);
  }
}

LibraryPlan _plan(String id) =>
    LibraryDevFixtures.all.firstWhere((p) => p.id == id);

SessionExercise _x(List<BldrMuscle> p, [List<BldrMuscle> s = const []]) =>
    SessionExercise(
        name: 'x',
        prescriptions: const [Prescription(sets: 3, min: 8)],
        primaryMuscles: p,
        secondaryMuscles: s);

void main() {
  setUpAll(loadWlibFonts);
  tearDown(() => getIt.reset(dispose: false));
  final l = AppLocalizationsPt();

  void register() => registerWlib(
        FakeCatalog(() async => Result.success(LibraryDevFixtures.all)),
        extra: () => getIt.registerSingleton<GetExerciseGif>(
            GetExerciseGif(_NoMedia())),
      );

  group('vista anatômica (lógica oficial MuscleNormalizer)', () {
    test('peito → FRONT; dorsais → BACK; misto relevante → BOTH', () {
      expect(wlibViewFor(wlibExerciseMuscles(_x([BldrMuscle.chest]))),
          BldrMuscleMapView.front);
      expect(wlibViewFor(wlibExerciseMuscles(_x([BldrMuscle.lats]))),
          BldrMuscleMapView.back);
      expect(
          wlibViewFor(wlibExerciseMuscles(
              _x([BldrMuscle.quads, BldrMuscle.glutes]))),
          BldrMuscleMapView.both);
    });

    test('sem espaço para BOTH cai na vista dominante', () {
      final m = wlibExerciseMuscles(
          _x([BldrMuscle.quads], [BldrMuscle.glutes, BldrMuscle.hamstrings]));
      expect(wlibViewFor(m, allowBoth: false), BldrMuscleMapView.back);
    });

    test('braços isolados são neutros → FRONT (fallback oficial)', () {
      expect(wlibViewFor(wlibExerciseMuscles(_x([BldrMuscle.biceps]))),
          BldrMuscleMapView.front);
    });
  });

  group('prescrição preservada', () {
    test('faixa, RIR, aquecimento, por lado, alternativas, técnica', () {
      const x = SessionExercise(
        name: 'Supino',
        prescriptions: [
          Prescription(sets: 2, min: 12, role: SetRole.warmup),
          Prescription(sets: 3, min: 6, max: 10, rir: '1–2', perSide: true),
        ],
        primaryMuscles: [BldrMuscle.chest],
        equipmentOptions: ['Máquina', 'Barra'],
        restSeconds: 90,
        technique: 'Drop set',
      );
      final p = wlibPrescription(l, x);
      expect(p.strong, '3 × 6–10/lado');
      expect(p.rest, '+2 aquec. • Máquina ou Barra • 90s • RIR 1–2 • Drop set');
    });

    test('segundos e minutos sem conversão', () {
      final s = wlibPrescription(
          l,
          const SessionExercise(
              name: 'p',
              prescriptions: [
                Prescription(sets: 1, min: 10, unit: PrescriptionUnit.minutes)
              ],
              primaryMuscles: [BldrMuscle.quads]));
      expect(s.strong, '1 × 10min');
    });
  });

  testWidgets('cabeçalho fixo e botão aparece após o limiar e fica',
      (tester) async {
    register();
    await pumpWlib(tester, PlanDetailScreen(plan: _plan('DEV-CL02')));
    await tester.pumpAndSettle();
    expect(find.text('PUSH • PULL • LEGS'), findsOneWidget);
    expect(find.text('COMO USAR ESSA FICHA'), findsOneWidget);
    final add = find.text('Adicionar a Meus Treinos');
    final opacity = tester.widget<AnimatedOpacity>(
        find.ancestor(of: add, matching: find.byType(AnimatedOpacity)));
    expect(opacity.opacity, 0);
    final headerY = tester.getTopLeft(find.text('PUSH • PULL • LEGS')).dy;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('PUSH • PULL • LEGS')).dy, headerY);
    await wlibShot(tester, 'B4', 'detail_scrolled_440');

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();
    final after = tester.widget<AnimatedOpacity>(
        find.ancestor(of: add, matching: find.byType(AnimatedOpacity)));
    expect(after.opacity, 1); // permanece após voltar ao topo
  });

  testWidgets('toque na silhueta abre o Muscle Map ampliado', (tester) async {
    register();
    await pumpWlib(tester, PlanDetailScreen(plan: _plan('DEV-CL02')));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Ver músculos trabalhados').first);
    await tester.pumpAndSettle();
    expect(find.text('MÚSCULOS TRABALHADOS'), findsOneWidget);
    expect(find.textContaining('Primários'), findsOneWidget);
    await wlibShot(tester, 'B4', 'muscle_map_enlarged_440');
  });

  for (final cfg in wlibConfigs) {
    for (final id in ['DEV-CL02', 'DEV-GT01', 'DEV-CL03']) {
      testWidgets('render ${cfg.$3} $id', (tester) async {
        register();
        await pumpWlib(tester, PlanDetailScreen(plan: _plan(id)),
            width: cfg.$1, height: 1700, scale: cfg.$2);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await wlibShot(tester, 'B4', 'detail_${id}_${cfg.$3}');
      });
    }
  }
}
