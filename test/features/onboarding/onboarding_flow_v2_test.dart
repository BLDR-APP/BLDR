import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/onboarding_flow/onboarding_flow.dart';

Widget _host({double width = 430, double scale = 1}) => MediaQuery(
      data: MediaQueryData(
          size: Size(width, 932), textScaler: TextScaler.linear(scale)),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c).copyWith(
                size: Size(width, 932), textScaler: TextScaler.linear(scale)),
            child: w!),
        home: const OnboardingFlow(),
      ),
    );

Future<void> _next(WidgetTester t) async {
  final cta = find.text('CONTINUAR').evaluate().isNotEmpty
      ? find.text('CONTINUAR')
      : find.text('COMEÇAR AGORA');
  await t.tap(cta);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('manter o peso pula a etapa 04 e o ritmo', (t) async {
    t.view.physicalSize = const Size(430, 932);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_host());
    await _next(t); // boas-vindas → objetivo
    expect(find.text('Qual é o seu objetivo?'), findsOneWidget);
    expect(find.text('RITMO DESEJADO'), findsOneWidget);
    await t.tap(find.text('Manter o Peso'));
    await t.pump();
    expect(find.text('RITMO DESEJADO'), findsNothing);
    expect(find.text('ETAPA 1 DE 7'), findsOneWidget);
    await _next(t); // → perfil
    expect(find.text('Seu perfil'), findsOneWidget);
    await _next(t); // → rotina (sem peso alvo)
    expect(find.text('Qual é o seu peso alvo?'), findsNothing);
    expect(find.text('Experiência e rotina'), findsOneWidget);
  });

  testWidgets('perda de gordura mostra a etapa 04 com alvo válido', (t) async {
    t.view.physicalSize = const Size(430, 932);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_host());
    await _next(t);
    await _next(t); // objetivo (perder gordura padrão) → perfil
    await _next(t); // → peso alvo
    expect(find.text('Qual é o seu peso alvo?'), findsOneWidget);
    expect(find.text('ETAPA 3 DE 8'), findsOneWidget);
    expect(find.textContaining('Meta estimada em ~'), findsOneWidget);
  });

  for (final c in const [(320.0, 1.3), (440.0, 1.0)]) {
    testWidgets('sem overflow em ${c.$1} px / texto ${c.$2}×', (t) async {
      t.view.physicalSize = Size(c.$1, 932);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_host(width: c.$1, scale: c.$2));
      for (var i = 0; i < 8; i++) {
        expect(t.takeException(), isNull, reason: 'etapa $i');
        await _next(t);
      }
      expect(find.text('GERAR MEU PLANO'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
