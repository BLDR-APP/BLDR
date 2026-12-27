import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';

void main() {
  const recipe = HavokRecipe(
    title: 'Bowl de frango com arroz integral e legumes grelhados no azeite',
    badge: 'Pós-treino',
    kcal: 520,
    protein: 42,
    carbs: 55,
    fat: 12,
    ingredients: [HavokRecipeIngredient('Frango grelhado', 150)],
  );

  Widget screen(double width) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
              size: Size(width, 2400),
              textScaler: const TextScaler.linear(1.3)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: width - 48,
                child: SingleChildScrollView(
                  child: Column(children: [
                    HavokV2Header(
                        status: 'Contexto BLDR ativo • Nutrição',
                        newChatLabel: 'Nova conversa',
                        memoryLabel: 'Memória',
                        onNewChat: () {},
                        onMemory: () {}),
                    const HavokV2Hero(
                        title: 'O que vamos analisar hoje?',
                        subtitle:
                            'Sua nutrição, macros e treinos cruzados em tempo real.'),
                    const HavokV2ContextCard(metrics: [
                      HavokV2ContextMetric('Restante', '580 kcal', highlight: true),
                      HavokV2ContextMetric('Proteína', '44g faltam'),
                      HavokV2ContextMetric('IQD hoje', '84 · Bom'),
                    ]),
                    HavokV2PromptCard(
                        icon: TablerIcons.barbell,
                        text: 'Montar refeição pro que falta hoje',
                        active: true,
                        onTap: () {}),
                    HavokV2FreeCounter(
                        text: 'Plano grátis · 2/3 mensagens restantes hoje',
                        ctaLabel: 'BLDR CLUB →',
                        onCta: () {}),
                    HavokV2Composer(
                        controller: TextEditingController(),
                        hint: 'Pergunte ao HAVOK...',
                        cameraLabel: 'Foto',
                        micLabel: 'Mic',
                        sendLabel: 'Enviar',
                        onCamera: () {},
                        onMic: () {},
                        onSend: () {}),
                    HavokV2RecipeCard(
                        recipe: recipe,
                        labels: const HavokV2RecipeLabels(
                            badgePrefix: 'Receita sugerida',
                            kcal: 'kcal',
                            protein: 'Proteína',
                            carbs: 'Carbo',
                            fat: 'Gordura',
                            register: 'Registrar no diário'),
                        onRegister: () {}),
                    HavokV2LimitCard(
                        title: 'Limite diário atingido (3/3)',
                        body: 'Você usou as 3 mensagens grátis de hoje.',
                        cta: 'Desbloquear BLDR CLUB',
                        onCta: () {}),
                    Row(children: [
                      Expanded(
                          child: HavokV2MealTile(
                              label: 'Café da manhã',
                              hours: '07h–10h',
                              selected: false,
                              onTap: () {})),
                      const SizedBox(width: 10),
                      Expanded(
                          child: HavokV2MealTile(
                              label: 'Pós-treino',
                              hours: null,
                              selected: true,
                              suggestedLabel: 'Sugerida agora',
                              onTap: () {})),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );

  for (final w in [320.0, 440.0]) {
    testWidgets('HAVOK v2 sem overflow em $w px com textScaler 1,3', (t) async {
      t.view.physicalSize = Size(w, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(screen(w));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.text('REGISTRAR NO DIÁRIO'), findsOneWidget);
      expect(find.text('DESBLOQUEAR BLDR CLUB'), findsOneWidget);
    });
  }
}
