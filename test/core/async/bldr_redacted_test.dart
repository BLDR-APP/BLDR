import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

void main() {
  Widget host(Widget child, {bool reduced = false}) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c).copyWith(disableAnimations: reduced),
            child: w!),
        home: Scaffold(body: Center(child: child)),
      );

  bool redacted(WidgetTester t) =>
      t.widget<Skeletonizer>(find.byWidgetPredicate((w) => w is Skeletonizer)).enabled;

  testWidgets('carregamento rápido (<150 ms) não mostra osso', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Opacity), findsWidgets);
    await t.pumpWidget(host(const BldrRedacted(loading: false, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 200));
    expect(redacted(t), isFalse);
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('osso aparece após 150 ms e some no frame em que o dado chega',
      (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 160));
    expect(redacted(t), isTrue);
    expect(find.bySemanticsLabel('Carregando…'), findsOneWidget);
    await t.pumpWidget(host(const BldrRedacted(loading: false, child: Text('x'))));
    expect(redacted(t), isFalse, reason: 'sem duração mínima (Rev 2.1)');
  });

  testWidgets('dado imediato: nunca há osso nem conteúdo oculto', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: false, child: Text('x'))));
    expect(redacted(t), isFalse);
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('x'), findsOneWidget);
  });

  testWidgets('dado durante o revealDelay: entra na hora, sem osso', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 50));
    await t.pumpWidget(host(const BldrRedacted(loading: false, child: Text('x'))));
    expect(find.byType(Opacity), findsNothing);
    expect(redacted(t), isFalse);
    // O timer pendente não religa o osso depois.
    await t.pump(const Duration(milliseconds: 500));
    expect(redacted(t), isFalse);
  });

  testWidgets('dado antes de 350 ms (após o reveal): sem espera', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 200));
    expect(redacted(t), isTrue);
    await t.pumpWidget(host(const BldrRedacted(loading: false, child: Text('x'))));
    expect(redacted(t), isFalse);
  });

  testWidgets('minVisible explícito ainda é respeitado (opt-in)', (t) async {
    await t.pumpWidget(host(const BldrRedacted(
        loading: true, minVisible: Duration(milliseconds: 300), child: Text('x'))));
    await t.pump(const Duration(milliseconds: 160));
    await t.pumpWidget(host(const BldrRedacted(
        loading: false, minVisible: Duration(milliseconds: 300), child: Text('x'))));
    await t.pump(const Duration(milliseconds: 50));
    expect(redacted(t), isTrue);
    await t.pump(const Duration(milliseconds: 300));
    expect(redacted(t), isFalse);
  });

  testWidgets('cancelar e religar (respostas fora de ordem) não deixa osso preso',
      (t) async {
    for (final l in [true, false, true, false]) {
      await t.pumpWidget(host(BldrRedacted(loading: l, child: const Text('x'))));
      await t.pump(const Duration(milliseconds: 160));
    }
    expect(redacted(t), isFalse);
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('rebuild com o mesmo estado não reinicia o osso', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 160));
    expect(redacted(t), isTrue);
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('y'))));
    expect(redacted(t), isTrue);
    expect(find.byType(Opacity), findsNothing, reason: 'não volta a pendente');
  });

  testWidgets('dispose com timer pendente não dá erro', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 50));
    await t.pumpWidget(host(const SizedBox()));
    await t.pump(const Duration(milliseconds: 500));
    expect(t.takeException(), isNull);
  });

  testWidgets('placeholder não recebe toques', (t) async {
    var taps = 0;
    await t.pumpWidget(host(BldrRedacted(
        loading: true,
        child: ElevatedButton(onPressed: () => taps++, child: const Text('b')))));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.byType(ElevatedButton), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('movimento reduzido: osso estático', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x')),
        reduced: true));
    await t.pump(const Duration(milliseconds: 200));
    final s = t.widget<Skeletonizer>(find.byWidgetPredicate((w) => w is Skeletonizer));
    expect(s.effect, isA<SolidColorEffect>());
    expect(s.enableSwitchAnimation, isFalse);
  });

  testWidgets('revealDelay zero: osso já no primeiro frame, nunca Opacity 0',
      (t) async {
    await t.pumpWidget(host(const BldrRedacted(
        loading: true, revealDelay: Duration.zero, child: Text('x'))));
    expect(redacted(t), isTrue);
    expect(
        find.byWidgetPredicate((w) => w is Opacity && w.opacity == 0),
        findsNothing);
  });
}
