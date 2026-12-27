import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_sheet.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

// Formatos que truncavam no smoke test (fixtures sintéticas).
final _insights = [
  {
    'title': 'Sessões consolidadas',
    'value': '45 sessões (FREE 38 · CLUB 7)',
    'period': '180 dias',
    'delta': '+12% vs período anterior'
  },
  {'title': 'Recuperação média', 'value': '64%', 'period': '24/12 a 27/12'},
  {'title': 'Supino reto', 'value': '60 kg → 80 kg', 'period': '180 dias'},
  {'title': 'Última sessão', 'value': '19/11 · FREE', 'period': 'Push A'},
];

void main() {
  for (final w in [320.0, 440.0]) {
    for (final s in [1.0, 1.3]) {
      testWidgets(
          'cards de insight sem overflow e sem reticências ${w}px ${s}x',
          (t) async {
        t.view.physicalSize = Size(w, 1400);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: MediaQuery(
            data: MediaQueryData(
                size: Size(w, 1400), textScaler: TextScaler.linear(s)),
            child: Scaffold(
                body: SingleChildScrollView(
                    child: HavokInsightCards(insights: _insights))),
          ),
        ));
        expect(t.takeException(), isNull);
        for (final txt in [
          '45 sessões (FREE 38 · CLUB 7)',
          '60 kg → 80 kg',
          '+12% vs período anterior'
        ]) {
          final widget = t.widget<Text>(find.text(txt));
          expect(widget.overflow, isNot(TextOverflow.ellipsis));
          expect(widget.maxLines, isNull);
        }
      });
    }
  }
}
