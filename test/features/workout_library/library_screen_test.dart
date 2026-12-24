import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:ios_liquid_glass/ios_liquid_glass.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/library_screen.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/library_plan_card.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_glass_button.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

class _FakeCatalog implements LibraryCatalogRepository {
  _FakeCatalog(this.result);
  Future<Result<List<LibraryPlan>>> Function() result;
  int calls = 0;
  @override
  Future<Result<List<LibraryPlan>>> plans() {
    calls++;
    return result();
  }
}

/// Screenshots de checkpoint (testes automatizados → prefixo `auto_`):
/// `WLIB_SHOTS=docs/workout_library/checkpoints/<fase> flutter test <arquivo>`.
final _shotsDir = Platform.environment['WLIB_SHOTS'];

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await inter.load();
  final tabler = FontLoader('packages/flutter_tabler_icons/tabler-icons')
    ..addFont(rootBundle
        .load('packages/flutter_tabler_icons/assets/fonts/tabler-icons.ttf'));
  await tabler.load();
}

void _register(_FakeCatalog repo) {
  getIt.reset(dispose: false);
  getIt.registerSingleton<SwrCache>(SwrCache());
  getIt.registerSingleton<GetLibraryPlans>(GetLibraryPlans(repo));
}

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData.dark(),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(
          textScaler: TextScaler.linear(scale),
          padding: const EdgeInsets.only(top: 59, bottom: 34),
        ),
        child: w!,
      ),
      home: child,
    );

final _key = GlobalKey();

Future<void> _shot(WidgetTester tester, String name) async {
  final dir = _shotsDir;
  if (dir == null) return;
  await tester.runAsync(() async {
    final ro = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await ro.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    await File('$dir/auto_$name.png').writeAsBytes(bytes!.buffer.asUint8List());
  });
}

Future<void> _pumpScreen(WidgetTester tester,
    {required double width, double height = 956, double scale = 1}) async {
  tester.view.physicalSize = Size(width, height) * 2;
  tester.view.devicePixelRatio = 2;
  await tester.pumpWidget(RepaintBoundary(
      key: _key, child: _app(const LibraryScreen(), scale: scale)));
  await tester.runAsync(() async {
    final ctx = _key.currentContext!;
    await precacheImage(
        const AssetImage('assets/images/BLDR_CLEAN_BGLESS.png'), ctx);
  });
}

void main() {
  setUpAll(_loadFonts);
  tearDown(() => getIt.reset(dispose: false));

  final fixtures = LibraryDevFixtures.all;

  testWidgets('lista: seções, contador real e sem overflow', (tester) async {
    _register(_FakeCatalog(() async => Result.success(fixtures)));
    await _pumpScreen(tester, width: 440, height: 2300);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('${fixtures.length} fichas disponíveis'), findsOneWidget);
    expect(find.text('Clássicos'), findsOneWidget);
    expect(find.text('GOAT'), findsOneWidget);
    expect(find.text('Em casa'), findsOneWidget);
    expect(find.textContaining('Ciclo de 9 dias'), findsOneWidget);
    expect(find.text('DEV'), findsNWidgets(fixtures.length));
    // ignore: avoid_print
    print('CARD_H=${tester.getSize(find.byType(LibraryPlanCard).first).height}');
    expect(tester.takeException(), isNull);
  });

  for (final cfg in [(440.0, 1.0, '440'), (320.0, 1.0, '320'), (440.0, 1.3, '440_ts13'), (320.0, 1.3, '320_ts13')]) {
    testWidgets('render ${cfg.$3}: lista completa', (tester) async {
      _register(_FakeCatalog(() async => Result.success(fixtures)));
      await _pumpScreen(tester, width: cfg.$1, height: 2900, scale: cfg.$2);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _shot(tester, 'list_full_${cfg.$3}');
    });

    testWidgets('render ${cfg.$3}: skeleton, vazio, erro', (tester) async {
      _register(_FakeCatalog(() => Completer<Result<List<LibraryPlan>>>().future));
      await _pumpScreen(tester, width: cfg.$1, scale: cfg.$2);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await _shot(tester, 'skeleton_${cfg.$3}');

      _register(_FakeCatalog(() async => const Result.success(<LibraryPlan>[])));
      await _pumpScreen(tester, width: cfg.$1, scale: cfg.$2);
      await tester.pumpWidget(const SizedBox());
      await _pumpScreen(tester, width: cfg.$1, scale: cfg.$2);
      await tester.pumpAndSettle();
      expect(find.text('Em breve'), findsOneWidget);
      await _shot(tester, 'empty_${cfg.$3}');

      _register(_FakeCatalog(() async =>
          const Result.failure(NetworkFailure('x'))));
      await tester.pumpWidget(const SizedBox());
      await _pumpScreen(tester, width: cfg.$1, scale: cfg.$2);
      await tester.pumpAndSettle();
      expect(find.text('Tentar novamente'.toUpperCase()), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _shot(tester, 'error_${cfg.$3}');
    });
  }

  testWidgets('erro sem dado → tentar novamente recarrega', (tester) async {
    var fail = true;
    final repo = _FakeCatalog(() async => fail
        ? const Result.failure(NetworkFailure('x'))
        : Result.success(fixtures));
    _register(repo);
    await _pumpScreen(tester, width: 440);
    await tester.pumpAndSettle();
    fail = false;
    await tester.tap(find.text('TENTAR NOVAMENTE'));
    await tester.pumpAndSettle();
    expect(repo.calls, 2);
    expect(find.text('Clássicos'), findsOneWidget);
  });

  testWidgets('revisita usa cache: sem skeleton', (tester) async {
    final repo = _FakeCatalog(() async => Result.success(fixtures));
    _register(repo);
    await _pumpScreen(tester, width: 440);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await _pumpScreen(tester, width: 440);
    await tester.pump();
    expect(find.text('Clássicos'), findsOneWidget);
    expect(repo.calls, 1);
  });

  testWidgets('P-U3: proposta do indicador (sem/com filtro)', (tester) async {
    tester.view.physicalSize = const Size(200, 80) * 2;
    tester.view.devicePixelRatio = 2;
    await tester.pumpWidget(RepaintBoundary(
      key: _key,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: BldrColorsV2.bg,
          child: Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              WlibGlassButton(
                  icon: TablerIcons.adjustments_alt,
                  semanticLabel: 'off',
                  onPressed: () {},
                  forceTier: GlassTier.plain),
              const SizedBox(width: 24),
              WlibGlassButton(
                  icon: TablerIcons.adjustments_alt,
                  semanticLabel: 'on',
                  showDot: true,
                  onPressed: () {},
                  forceTier: GlassTier.plain),
            ]),
          ),
        ),
      ),
    ));
    final size = tester.getSize(find.byType(WlibGlassButton).first);
    expect(size, const Size(44, 44)); // alvo de toque mínimo
    await _shot(tester, 'pu3_filter_indicator');
  });
}
