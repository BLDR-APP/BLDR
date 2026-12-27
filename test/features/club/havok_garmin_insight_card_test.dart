import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_garmin_insight_card.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

// Fixture SINTÉTICA (só teste), no formato de composeGarminInsight.
final _data = <String, dynamic>{
  'version': 1, 'source': 'garmin', 'attribution': 'Garmin', 'computedBy': 'bldr_analytics',
  'periodDays': 7, 'daysWithData': 6,
  'items': [
    {'key': 'garmin_sleep_score', 'unit': 'score_0_100', 'average': 78.5, 'min': 60, 'max': 90, 'days': 6, 'trend': 4.2},
    {'key': 'garmin_sleep_duration', 'unit': 'minutes', 'average': 432, 'min': 380, 'max': 500, 'days': 6, 'trend': null},
    {'key': 'garmin_steps', 'unit': 'steps', 'average': 0, 'min': 0, 'max': 0, 'days': 6, 'trend': null},
  ],
  'activities': {'count': 3, 'durationMinutes': 145.5, 'distanceKm': 12.3, 'averageHeartRate': 141},
  'correlations': [{'key': 'sleep_score_vs_body_battery', 'r': 0.72, 'pairs': 6}],
};

Future<void> _pump(WidgetTester t, double width, double scale) async {
  t.view.physicalSize = Size(width, 1200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, 1200), textScaler: TextScaler.linear(scale)),
      child: Scaffold(body: SingleChildScrollView(child: HavokGarminInsightCard(data: _data))),
    ),
  ));
  await t.pumpAndSettle();
}

void main() {
  for (final w in [320.0, 440.0]) {
    for (final s in [1.0, 1.3]) {
      testWidgets('card Garmin sem overflow ${w}px ${s}x', (t) async {
        await _pump(t, w, s);
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('identificado como cálculo do BLDR, com atribuição Garmin', (t) async {
    await _pump(t, 440, 1);
    expect(find.text('Calculado pelo BLDR Analytics · sem IA externa'), findsOneWidget);
    expect(find.bySemanticsLabel('Garmin'), findsOneWidget);
    expect(find.text('Média dos últimos 7 dias'), findsOneWidget);
  });

  testWidgets('valores: zero mostrado como zero, duração formatada, tendência', (t) async {
    await _pump(t, 440, 1);
    expect(find.text('0'), findsOneWidget); // passos = 0 (não "ausente")
    expect(find.text('7h 12min'), findsOneWidget);
    expect(find.text('79 ↑ 4'), findsOneWidget);
    expect(find.text('3 atividades · 146 min'), findsOneWidget);
    expect(find.textContaining('correlação, não causa'), findsOneWidget);
  });
}
