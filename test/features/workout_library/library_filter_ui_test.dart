import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/presentation/library_screen.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_filter_popover.dart';

import 'wlib_harness.dart';

void main() {
  setUpAll(loadWlibFonts);
  tearDown(() => getIt.reset(dispose: false));
  final fixtures = LibraryDevFixtures.all;
  final total = fixtures.length;

  Future<void> openPopover(WidgetTester tester) async {
    await tester.tap(find.byIcon(TablerIcons.adjustments_alt));
    await tester.pumpAndSettle();
    expect(find.byType(WlibFilterPanel), findsOneWidget);
  }

  testWidgets('aplicar filtros: contador X de N e ponto P-U3', (tester) async {
    registerWlib(FakeCatalog(() async => Result.success(fixtures)));
    await pumpWlib(tester, const LibraryScreen());
    await tester.pumpAndSettle();
    await openPopover(tester);
    await wlibShot(tester, 'B3', 'popover_empty_440');

    await tester.tap(find.text('3'));
    await tester.tap(find.text('Hipertrofia').last);
    await tester.pump();
    await wlibShot(tester, 'B3', 'popover_selected_440');
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();

    expect(find.byType(WlibFilterPanel), findsNothing);
    // DEV-CL01 e DEV-CL02 são as fichas de 3 dias de hipertrofia.
    expect(find.text('2 de $total fichas'), findsOneWidget);
    expect(find.bySemanticsLabel('Filtros ativos'), findsOneWidget);
    expect(find.text('GOAT'), findsNothing); // seção sem ficha some
    await wlibShot(tester, 'B3', 'filtered_440');
  });

  testWidgets('fechar descarta o rascunho', (tester) async {
    registerWlib(FakeCatalog(() async => Result.success(fixtures)));
    await pumpWlib(tester, const LibraryScreen());
    await tester.pumpAndSettle();
    await openPopover(tester);
    await tester.tap(find.text('4'));
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await tester.pumpAndSettle();
    expect(find.text('$total fichas disponíveis'), findsOneWidget);
  });

  testWidgets('sem resultados → limpar filtros volta à lista', (tester) async {
    registerWlib(FakeCatalog(() async => Result.success(fixtures)));
    await pumpWlib(tester, const LibraryScreen());
    await tester.pumpAndSettle();
    await openPopover(tester);
    await tester.tap(find.text('6'));
    await tester.tap(find.text('Força').last);
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma ficha com esses filtros'), findsOneWidget);
    expect(find.text('0 de $total fichas'), findsOneWidget);
    await wlibShot(tester, 'B3', 'no_results_440');
    await tester.tap(find.text('LIMPAR FILTROS'));
    await tester.pumpAndSettle();
    expect(find.text('$total fichas disponíveis'), findsOneWidget);
  });

  testWidgets('limpar no popover zera o rascunho', (tester) async {
    registerWlib(FakeCatalog(() async => Result.success(fixtures)));
    await pumpWlib(tester, const LibraryScreen());
    await tester.pumpAndSettle();
    await openPopover(tester);
    await tester.tap(find.text('Academia completa'));
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Em casa'), findsNothing);
    await openPopover(tester);
    await tester.tap(find.text('Limpar'));
    await tester.tap(find.text('Aplicar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('$total fichas disponíveis'), findsOneWidget);
  });

  for (final cfg in wlibConfigs) {
    testWidgets('render ${cfg.$3}: popover sem overflow', (tester) async {
      registerWlib(FakeCatalog(() async => Result.success(fixtures)));
      await pumpWlib(tester, const LibraryScreen(),
          width: cfg.$1, scale: cfg.$2);
      await tester.pumpAndSettle();
      await openPopover(tester);
      await tester.tap(find.text('5'));
      await tester.tap(find.text('Avançado').last);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await wlibShot(tester, 'B3', 'popover_${cfg.$3}');
    });
  }
}
