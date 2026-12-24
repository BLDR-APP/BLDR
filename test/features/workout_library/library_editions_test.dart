import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/library_plan_route.dart';

import 'wlib_harness.dart';

class _NoMedia implements ExerciseMediaRepository {
  @override
  Future<Result<String?>> gifUrl(String id) async => const Result.success(null);
}

LibraryPlan _plan(String id) =>
    LibraryDevFixtures.all.firstWhere((p) => p.id == id);

void main() {
  setUpAll(loadWlibFonts);
  tearDown(() => getIt.reset(dispose: false));

  void register() => registerWlib(
        FakeCatalog(() async => Result.success(LibraryDevFixtures.all)),
        extra: () => getIt.registerSingleton<GetExerciseGif>(
            GetExerciseGif(_NoMedia())),
      );

  testWidgets('P-U1: trocar edição muda sessões e referências',
      (tester) async {
    register();
    await pumpWlib(tester, LibraryPlanRoute(plan: _plan('DEV-GT02')),
        height: 1300);
    await tester.pumpAndSettle();
    expect(find.text('Adaptada'), findsOneWidget);
    expect(find.text('Leg press 45°'), findsOneWidget);
    await wlibShot(tester, 'B5', 'pu1_header_adapted_440');

    await tester.tap(find.text('Adaptada'));
    await tester.pumpAndSettle();
    expect(find.text('Edições'), findsOneWidget);
    await wlibShot(tester, 'B5', 'pu1_sheet_440');
    await tester.tap(find.text('Histórica'));
    await tester.pumpAndSettle();

    expect(find.text('Histórica'), findsOneWidget);
    expect(find.text('Leg press 45°'), findsNothing);
    expect(find.text('Agachamento livre'), findsOneWidget);
    await wlibShot(tester, 'B5', 'pu1_header_historical_440');

    await tester.tap(find.text('Referências'));
    await tester.pumpAndSettle();
    expect(find.text('Documento histórico fictício (teste)'), findsOneWidget);
    await wlibShot(tester, 'B5', 'pu2_sheet_historical_440');
  });

  testWidgets('P-U1: edição indisponível aparece desabilitada', (tester) async {
    register();
    await pumpWlib(tester, LibraryPlanRoute(plan: _plan('DEV-GT03')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adaptada'));
    await tester.pumpAndSettle();
    expect(find.textContaining('indisponível'), findsWidgets);
    await wlibShot(tester, 'B5', 'pu1_sheet_unavailable_440');
    await tester.tap(find.textContaining('Histórica', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Edições'), findsOneWidget); // não fecha, não seleciona
  });

  testWidgets('P-U1/P-U2 ausentes quando não se aplicam', (tester) async {
    register();
    await pumpWlib(tester, LibraryPlanRoute(plan: _plan('DEV-CL01')));
    await tester.pumpAndSettle();
    expect(find.text('Adaptada'), findsNothing); // uma edição só
    expect(find.text('Referências'), findsNothing); // sem fontes
  });

  for (final cfg in wlibConfigs) {
    testWidgets('render ${cfg.$3} P-U1 + P-U2', (tester) async {
      register();
      await pumpWlib(tester, LibraryPlanRoute(plan: _plan('DEV-GT02')),
          width: cfg.$1, scale: cfg.$2);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await wlibShot(tester, 'B5', 'pu1_pu2_detail_${cfg.$3}');
    });
  }
}
