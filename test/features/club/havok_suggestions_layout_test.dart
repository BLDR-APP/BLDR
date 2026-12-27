import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_suggestions.dart';

const _long = [
  'Como adaptar meu treino de pernas considerando a limitação no tornozelo e no pé que registrei no perfil?',
  'Quero um plano de recuperação para esta semana inteira com base no WHOOP e no meu plano semanal ativo',
  'Treino de hoje',
  'Supercalifragilisticexpialidocious-sem-espacos-nenhum-para-quebrar-a-linha',
];

Future<void> _pump(WidgetTester t, double width, double scale,
    {List<String> items = _long, ValueChanged<String>? onSelected}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
          size: Size(width, 900), textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: HavokSuggestions(
              suggestions: items, onSelected: onSelected ?? (_) {}),
        ),
      ),
    ),
  ));
}

void main() {
  for (final width in [320.0, 375.0, 440.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('sugestões longas sem overflow em ${width}px / ${scale}x',
          (t) async {
        await _pump(t, width, scale);
        expect(t.takeException(), isNull);
        for (final chip in t.widgetList<HavokV2ContinueButton>(
            find.byType(HavokV2ContinueButton))) {
          final size = t.getSize(find.byWidget(chip));
          expect(size.width, lessThanOrEqualTo(width - 32 + 0.01));
        }
        final texts = t.widgetList<Text>(find.descendant(
            of: find.byType(HavokV2ContinueButton),
            matching: find.byType(Text)));
        for (final text in texts) {
          expect(text.maxLines, 2);
          expect(text.overflow, TextOverflow.ellipsis);
        }
      });
    }
  }

  testWidgets('toque envia a sugestão completa; vazio não desenha nada',
      (t) async {
    String? sent;
    await _pump(t, 320, 1.0, onSelected: (s) => sent = s);
    await t.tap(find.byType(HavokV2ContinueButton).first);
    expect(sent, _long.first);
    await _pump(t, 320, 1.0, items: const []);
    expect(find.byType(HavokV2ContinueButton), findsNothing);
  });

  testWidgets('BldrChip sem maxLines mantém o comportamento original',
      (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: Center(child: BldrChip(label: 'Push A')))));
    final text = t.widget<Text>(find.text('Push A'));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    expect(find.byType(Flexible), findsNothing);
  });
}
