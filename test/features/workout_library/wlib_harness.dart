import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Utilitários compartilhados pelos testes de interface da Biblioteca.
///
/// Screenshots (testes automatizados, prefixo `auto_`):
/// `WLIB_SHOTS=docs/workout_library/checkpoints flutter test test/features/workout_library`
/// grava em `<WLIB_SHOTS>/<fase>/auto_<nome>.png`.
class FakeCatalog implements LibraryCatalogRepository {
  FakeCatalog(this.result);
  Future<Result<List<LibraryPlan>>> Function() result;
  int calls = 0;
  @override
  Future<Result<List<LibraryPlan>>> plans() {
    calls++;
    return result();
  }
}

Future<void> loadWlibFonts() async {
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

void registerWlib(LibraryCatalogRepository repo,
    {void Function()? extra}) {
  getIt.reset(dispose: false);
  getIt.registerSingleton<SwrCache>(SwrCache());
  getIt.registerSingleton<GetLibraryPlans>(GetLibraryPlans(repo));
  extra?.call();
}

final wlibShotKey = GlobalKey();

Widget wlibApp(Widget child, {double scale = 1}) => RepaintBoundary(
      key: wlibShotKey,
      child: MaterialApp(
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
      ),
    );

Future<void> pumpWlib(WidgetTester tester, Widget screen,
    {double width = 440, double height = 956, double scale = 1}) async {
  tester.view.physicalSize = Size(width, height) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(wlibApp(screen, scale: scale));
  await tester.runAsync(() async {
    await precacheImage(const AssetImage('assets/images/launch/bldr_launch.png'),
        wlibShotKey.currentContext!);
  });
}

Future<void> wlibShot(WidgetTester tester, String phase, String name) async {
  final root = Platform.environment['WLIB_SHOTS'];
  if (root == null) return;
  await tester.runAsync(() async {
    final ro = wlibShotKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final img = await ro.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('$root/$phase')..createSync(recursive: true);
    await File('${dir.path}/auto_$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}

const wlibConfigs = [
  (440.0, 1.0, '440'),
  (320.0, 1.0, '320'),
  (440.0, 1.3, '440_ts13'),
  (320.0, 1.3, '320_ts13'),
];
