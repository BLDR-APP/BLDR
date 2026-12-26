import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted_placeholders.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Rev 2.1 (BL-40): placeholders estruturais usados dentro do BldrRedacted.
void main() {
  Widget host(Widget child, {double width = 440, double scale = 1}) =>
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: MediaQuery(
          data: MediaQueryData(
              size: Size(width, 900), textScaler: TextScaler.linear(scale)),
          child: Scaffold(
              body: SizedBox(width: width, height: 900, child: child)),
        ),
      );

  for (final (w, s) in [(320.0, 1.3), (440.0, 1.0)]) {
    testWidgets('linhas e cards sem overflow em ${w.toInt()} px × $s',
        (t) async {
      await t.pumpWidget(host(
          const BldrRedacted(
            loading: true,
            child: Column(children: [
              BldrRedactedRows(count: 4, lines: 3),
              BldrRedactedCards(count: 2, height: 80),
            ]),
          ),
          width: w,
          scale: s));
      await t.pump(const Duration(milliseconds: 200));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('quantidade e formato do avatar', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: BldrRedactedRows(
        count: 3, leading: BldrRedactedLeading.avatar, leadingSize: 40))));
    final sizes = t
        .elementList(find.byWidgetPredicate((w) => w is Bone))
        .map((e) => e.size)
        .toSet();
    expect(sizes, contains(const Size(40, 40)));
    final avatars = t
        .elementList(find.byWidgetPredicate((w) => w is Bone))
        .where((e) => e.size == const Size(40, 40));
    expect(avatars.length, 3);
  });

  testWidgets('sem leading: só as linhas de texto', (t) async {
    await t.pumpWidget(host(const BldrRedacted(loading: true, child: BldrRedactedRows(
        count: 2, leading: BldrRedactedLeading.none, lines: 1))));
    final squares = t
        .elementList(find.byWidgetPredicate((w) => w is Bone))
        .where((e) => (e.size?.height ?? 0) >= 40);
    expect(squares, isEmpty);
  });

  testWidgets('scrollable usa ListView inerte (não rola)', (t) async {
    await t.pumpWidget(
        host(const BldrRedactedCards(count: 20, height: 80, scrollable: true)));
    final lv = t.widget<ListView>(find.byType(ListView));
    expect(lv.physics, isA<NeverScrollableScrollPhysics>());
  });

  testWidgets('os ossos sempre ficam dentro do BldrRedacted (Skeletonizer)',
      (t) async {
    await t.pumpWidget(host(const BldrRedacted(
        loading: false, child: BldrRedactedRows(count: 1))));
    expect(t.takeException(), isNull);
  });

  testWidgets('cards com a altura pedida', (t) async {
    await t.pumpWidget(host(const BldrRedactedCards(count: 1, height: 123)));
    expect(t.getSize(find.byWidgetPredicate((w) => w is Bone)).height, 123);
  });
}
