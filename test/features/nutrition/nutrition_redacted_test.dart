import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/nutrition/domain/entities/daily_nutrition_summary.dart';
import 'package:bldr_fitness/features/nutrition/domain/entities/nutrition_goals.dart';
import 'package:bldr_fitness/features/nutrition/presentation/nutrition_screen/widgets/v2/nutrition_hub_sections.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
            body: SizedBox(width: 400, child: Column(children: [child]))),
      );

  final summary = DailyNutritionSummary.fromEntries(DateTime(2026, 12, 24), const []);

  testWidgets('anéis: mesmo tamanho redacted e com dado (sem layout shift)',
      (t) async {
    final key = GlobalKey();
    Widget rings(bool loading) => BldrRedacted(
        loading: loading,
        child: NutritionHubRings(
            key: key, summary: summary, goals: NutritionGoals.defaults));
    await t.pumpWidget(host(rings(true)));
    await t.pump(const Duration(milliseconds: 200));
    final loadingSize = t.getSize(find.byKey(key));
    await t.pumpWidget(host(rings(false)));
    await t.pump(const Duration(milliseconds: 600));
    expect(t.getSize(find.byKey(key)), loadingSize);
  });

  testWidgets('água redacted: "+" não dispara ação real', (t) async {
    var adds = 0;
    await t.pumpWidget(host(BldrRedacted(
        loading: true,
        child: NutritionHydrationCard(
            intakeMl: 0, goalMl: 2000, onAdd: () => adds++))));
    await t.pump(const Duration(milliseconds: 200));
    expect(
        t.widget<Skeletonizer>(find.byWidgetPredicate((w) => w is Skeletonizer))
            .enabled,
        isTrue);
    await t.tapAt(t.getCenter(find.byType(NutritionHydrationCard)));
    await t.pump();
    expect(adds, 0);
  });
}
