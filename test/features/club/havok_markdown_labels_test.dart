import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/design_system/bldr_markdown.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_memory_labels.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/l10n/app_localizations_en.dart';
import 'package:bldr_fitness/l10n/app_localizations_pt.dart';

const _style = TextStyle(fontSize: 15, color: Colors.white);

Future<void> _pump(WidgetTester t, String md, {double width = 320, double scale = 1}) async {
  t.view.physicalSize = Size(width, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
      home: MediaQuery(
          data: MediaQueryData(size: Size(width, 1600), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: BldrMarkdownText(md, style: _style))))));
}

HavokMemory _m(String key, String category) => HavokMemory(
    id: '1', category: category, key: key, value: 'x', confidence: .8, updatedAt: DateTime(2026));

void main() {
  group('F4 Markdown', () {
    test('blocos: título, parágrafo, listas', () {
      final b = parseBldrMarkdown('## Plano\nLinha 1\nlinha 2\n\n- um\n* dois\n1. três\n2) quatro');
      expect(b.map((e) => e.kind).toList(),
          [MdKind.heading, MdKind.paragraph, MdKind.item, MdKind.item, MdKind.item, MdKind.item]);
      expect(b[1].text, 'Linha 1\nlinha 2');
      expect(b[4].marker, '1.');
    });

    test('inline: negrito, itálico, código e link só texto', () {
      final s = inlineSpans('**forte** e *leve* e _x_ `cod` [site](javascript:alert)', _style);
      final plain = s.map((e) => (e as TextSpan).text).join();
      expect(plain, 'forte e leve e x cod site');
      expect((s[0] as TextSpan).style!.fontWeight, FontWeight.w700);
      expect((s[2] as TextSpan).style!.fontStyle, FontStyle.italic);
      expect(plain.contains('javascript'), isFalse);
    });

    test('valores não são corrompidos (intervalos, unidades, multiplicação)', () {
      for (final v in ['8-12 reps', '3 x 10', '2*3 = 6', '70 kg — 80 kg', 'snake_case_key']) {
        expect(inlineSpans(v, _style).map((e) => (e as TextSpan).text).join(), v);
      }
    });

    test('HTML não é interpretado', () {
      final b = parseBldrMarkdown('<script>alert(1)</script>');
      expect(b.single.text, '<script>alert(1)</script>');
    });

    for (final width in [320.0, 440.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('resposta longa sem overflow em ${width}px / ${scale}x', (t) async {
          await _pump(t,
              '## Recuperação\n${'**Sono** importa muito e *consistência* também. ' * 12}\n\n- ${'item longo ' * 20}\n1. ${'passo ' * 30}',
              width: width, scale: scale);
          expect(t.takeException(), isNull);
          expect(find.textContaining('Sono', findRichText: true), findsWidgets);
        });
      }
    }

    testWidgets('mensagem antiga sem Markdown continua igual', (t) async {
      await _pump(t, 'Bom treino hoje.');
      expect(find.text('Bom treino hoje.', findRichText: true), findsOneWidget);
    });
  });

  group('F3 rótulos de memória', () {
    final AppLocalizations pt = AppLocalizationsPt();
    final AppLocalizations en = AppLocalizationsEn();
    test('chaves reais do QA viram rótulos amigáveis', () {
      expect(havokMemoryLabel(_m('preferred_training_time', 'routine'), pt), 'Horário de treino');
      expect(havokMemoryLabel(_m('music_preference_training', 'preference'), pt), 'Música durante o treino');
      expect(havokMemoryLabel(_m('music_preference_training', 'preference'), en), 'Music while training');
      expect(havokMemoryLabel(_m('equipamento_casa', 'equipment'), pt), 'Equipamentos');
    });
    test('chave nova → rótulo da categoria, nunca o identificador', () {
      final label = havokMemoryLabel(_m('xyz_abc_qwe', 'goal'), pt);
      expect(label, 'Objetivo');
      expect(label.contains('_'), isFalse);
      expect(havokMemoryLabel(_m('foo_bar', 'unknown'), pt), 'Outros');
      expect(havokMemoryCategoryLabel('training_preference', pt), 'Treino');
    });
  });
}
