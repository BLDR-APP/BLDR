import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/splash_screen/bldr_animated_splash.dart';
import 'package:bldr_fitness/shared/presentation/splash_screen/bldr_home_skeleton.dart';

Widget _app(Widget child, {bool reduced = false, double width = 440, double scale = 1}) =>
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 956),
        disableAnimations: reduced,
        textScaler: TextScaler.linear(scale),
      ),
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('pt')],
        home: child,
      ),
    );

Future<void> _frames(WidgetTester t, int ms) async {
  for (var i = 0; i < ms ~/ 16 + 2; i++) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  const total = Duration(milliseconds: 340 + 440 + 180);

  testWidgets('bootstrap pronto: conclui após encaixe + reflexo + fade (~960 ms)', (t) async {
    var done = 0;
    await t.pumpWidget(_app(BldrAnimatedSplash(
        bootstrapReady: true, hasSession: () => true, onCompleted: () => done++)));
    await _frames(t, 700);
    expect(done, 0);
    await _frames(t, 400);
    expect(done, 1);
    expect(find.byType(BldrHomeSkeleton), findsNothing);
  });

  testWidgets('dados carregando com sessão: skeleton imediato; conclui quando pronto', (t) async {
    var done = 0;
    Widget w(bool ready) => _app(BldrAnimatedSplash(
        bootstrapReady: ready, hasSession: () => true, onCompleted: () => done++));
    await t.pumpWidget(w(false));
    await _frames(t, 800);
    expect(find.byType(BldrHomeSkeleton), findsOneWidget);
    expect(BldrSplashHandoff.skeletonVisible, isTrue);
    await t.pump(const Duration(seconds: 2));
    expect(done, 0);
    await t.pumpWidget(w(true));
    await _frames(t, 300);
    expect(done, 1);
  });

  testWidgets('sem sessão e carregando: mantém o monograma, sem skeleton', (t) async {
    await t.pumpWidget(_app(BldrAnimatedSplash(
        bootstrapReady: false, hasSession: () => false, onCompleted: () {})));
    await t.pump(const Duration(seconds: 2));
    expect(find.byType(BldrHomeSkeleton), findsNothing);
    expect(find.bySemanticsLabel('BLDR'), findsOneWidget);
  });

  testWidgets('movimento reduzido: sem deslocamento e sem reflexo', (t) async {
    await t.pumpWidget(_app(
        BldrAnimatedSplash(bootstrapReady: true, hasSession: () => false, onCompleted: () {}),
        reduced: true));
    await t.pump(const Duration(milliseconds: 100));
    final offsets = t
        .widgetList<Transform>(find.byType(Transform))
        .map((e) => e.transform.getTranslation())
        .where((v) => v.x != 0 || v.y != 0);
    expect(offsets, isEmpty);
    expect(find.byType(ShaderMask), findsNothing);
    await _frames(t, total.inMilliseconds);
  });

  for (final width in [320.0, 440.0]) {
    testWidgets('skeleton da Home sem overflow em $width px com escala 1,3', (t) async {
      t.view.physicalSize = Size(width, 956);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(const BldrHomeSkeleton(), width: width, scale: 1.3));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
    });
  }
}
