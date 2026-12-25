import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/features/profile/presentation/goals_screen.dart';
import 'package:bldr_fitness/theme/app_theme.dart';

import 'goals_screen_test.dart' show registerGoals;
import 'profile_harness.dart';

/// Regra do Design System: uma única camada decora cada campo.
/// Os decoradores dos campos com moldura externa não podem herdar o
/// contorno/fundo do tema (causa do "campo dentro de campo").
void expectNoInnerChrome(WidgetTester tester) {
  final decorators = tester.widgetList<InputDecorator>(find.byType(InputDecorator));
  expect(decorators, isNotEmpty);
  for (final d in decorators) {
    final dec = d.decoration;
    expect(dec.filled, isNot(true), reason: 'fundo interno herdado do tema');
    for (final b in [
      dec.enabledBorder,
      dec.focusedBorder,
      dec.errorBorder,
      dec.focusedErrorBorder,
      dec.disabledBorder,
    ]) {
      expect(b == null || b == InputBorder.none, isTrue,
          reason: 'borda interna herdada do tema: $b');
    }
  }
}

Future<void> openTargetWeight(WidgetTester tester,
    {double width = 440, double scale = 1}) async {
  registerGoals();
  await pumpProfile(tester, const GoalsScreen(), width: width, scale: scale);
  await settleProfile(tester);
  await tester.tap(find.text('85,0 kg'));
  await settleProfile(tester, frames: 8);
}

void main() {
  setUpAll(loadProfileFonts);
  tearDown(disposeProfileToasts);

  group('BldrInputDecoration.bare', () {
    test('zera bordas e fundo do tema e preserva o resto', () {
      final d = BldrInputDecoration.bare(const InputDecoration(
        hintText: 'Descreva',
        suffixText: 'kg',
        errorText: 'Inválido',
        counterText: '',
        isDense: true,
        contentPadding: EdgeInsets.zero,
      )).applyDefaults(AppTheme.darkInputDecorationTheme());
      expect(d.filled, isFalse);
      for (final b in [
        d.border,
        d.enabledBorder,
        d.focusedBorder,
        d.errorBorder,
        d.focusedErrorBorder,
        d.disabledBorder,
      ]) {
        expect(b, InputBorder.none);
      }
      expect(d.hintText, 'Descreva');
      expect(d.suffixText, 'kg');
      expect(d.errorText, 'Inválido');
      expect(d.counterText, '');
      expect(d.isDense, isTrue);
      expect(d.contentPadding, EdgeInsets.zero);
    });

    test('a causa: border none sozinho não vence o tema', () {
      final d = const InputDecoration(border: InputBorder.none)
          .applyDefaults(AppTheme.darkInputDecorationTheme());
      expect(d.enabledBorder, isA<OutlineInputBorder>());
      expect(d.filled, isTrue);
    });
  });

  group('Metas > Editar peso alvo', () {
    testWidgets('padrão/foco: uma camada só, kg dentro do campo',
        (tester) async {
      await openTargetWeight(tester);
      await profileShot(tester, 'INPUTS', 'goal_weight_focus_440');
      expectNoInnerChrome(tester);
      expect(find.text('kg'), findsWidgets);
    });

    testWidgets('erro: só a moldura externa muda de cor', (tester) async {
      await openTargetWeight(tester);
      await tester.enterText(find.byType(TextField), '0');
      await tester.tap(find.text('Atualizar meta'));
      await settleProfile(tester, frames: 4);
      expect(find.text('Informe um valor válido.'), findsOneWidget);
      await profileShot(tester, 'INPUTS', 'goal_weight_error_440');
      expectNoInnerChrome(tester);
    });

    for (final (w, s, name) in profileConfigs) {
      testWidgets('layout $name sem overflow', (tester) async {
        await openTargetWeight(tester, width: w, scale: s);
        expect(tester.takeException(), isNull);
        await profileShot(tester, 'INPUTS', 'goal_weight_$name');
        expectNoInnerChrome(tester);
      });
    }
  });
}
