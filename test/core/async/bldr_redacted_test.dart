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

  testWidgets('osso aparece após 150 ms e fica no mínimo 350 ms', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 160));
    expect(redacted(t), isTrue);
    expect(find.bySemanticsLabel('Carregando…'), findsOneWidget);
    await t.pumpWidget(host(const BldrRedacted(loading: false, child: Text('x'))));
    await t.pump(const Duration(milliseconds: 100));
    expect(redacted(t), isTrue, reason: 'mínimo visível');
    await t.pump(const Duration(milliseconds: 300));
    expect(redacted(t), isFalse);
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
}
