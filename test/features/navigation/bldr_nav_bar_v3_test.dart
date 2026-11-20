import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/design_system/bldr_nav_bar_v3.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BldrNavBarController', () {
    late BldrNavBarController c;
    setUp(() => c = BldrNavBarController());
    tearDown(() => c.dispose());

    void scroll(double delta, double pixels, {double max = 2000}) =>
        c.handleScroll(delta: delta, pixels: pixels, maxExtent: max);

    test('minimiza após 24 pt para baixo com deslocamento > 56', () {
      scroll(20, 80);
      expect(c.minimized, isFalse);
      scroll(5, 85);
      expect(c.minimized, isTrue);
    });

    test('não minimiza perto do topo', () {
      scroll(40, 40);
      expect(c.minimized, isFalse);
    });

    test('expande após 12 pt para cima', () {
      scroll(30, 100);
      scroll(-10, 90);
      expect(c.minimized, isTrue);
      scroll(-3, 87);
      expect(c.minimized, isFalse);
    });

    test('histerese: inverter a direção zera o acumulado', () {
      scroll(20, 100);
      scroll(-5, 95);
      scroll(20, 115);
      expect(c.minimized, isFalse);
      scroll(5, 120);
      expect(c.minimized, isTrue);
    });

    test('topo e conteúdo que não rola expandem', () {
      scroll(30, 100);
      scroll(-1, 0);
      expect(c.minimized, isFalse);
      scroll(30, 100);
      scroll(30, 100, max: 0);
      expect(c.minimized, isFalse);
    });

    test('repique no fim da lista não expande', () {
      scroll(30, 100);
      scroll(-20, 2010);
      expect(c.minimized, isTrue);
    });

    test('expand() expande', () {
      scroll(30, 100);
      c.expand();
      expect(c.minimized, isFalse);
    });
  });

  group('BldrNavBarV3', () {
    Widget host(Widget bar, {double width = 440, bool a11y = false}) =>
        MediaQuery(
          data: MediaQueryData(
            size: Size(width, 900),
            accessibleNavigation: a11y,
          ),
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('pt'),
            home: Scaffold(bottomNavigationBar: bar),
          ),
        );

    test('largura da pílula: 244 em 440, 220 em 320', () {
      expect(BldrNavBarV3.pillWidthFor(440), 244);
      expect(BldrNavBarV3.pillWidthFor(320), 220);
    });

    testWidgets('5 destinos + HAVOK; HAVOK não troca a aba', (t) async {
      var tapped = -1;
      var havok = 0;
      await t.pumpWidget(host(BldrNavBarV3(
        selectedIndex: 0,
        onChanged: (i) => tapped = i,
        onHavokTap: () => havok++,
      )));
      expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Abrir HAVOK'));
      expect(havok, 1);
      expect(tapped, -1);
      await t.tap(find.bySemanticsLabel('Nutrição'));
      expect(tapped, 3);
    });

    testWidgets('minimizada: toque expande e HAVOK continua', (t) async {
      final c = BldrNavBarController();
      addTearDown(c.dispose);
      await t.pumpWidget(host(BldrNavBarV3(selectedIndex: 1, controller: c)));
      c.handleScroll(delta: 40, pixels: 100, maxExtent: 2000);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Perfil'), findsNothing);
      expect(find.bySemanticsLabel('Abrir HAVOK'), findsOneWidget);
      await t.tap(find.bySemanticsLabel(RegExp('Navegação, aba atual')));
      await t.pumpAndSettle();
      expect(c.minimized, isFalse);
      expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
    });

    testWidgets('com leitor de tela não minimiza', (t) async {
      final c = BldrNavBarController();
      addTearDown(c.dispose);
      await t.pumpWidget(
        host(BldrNavBarV3(selectedIndex: 0, controller: c), a11y: true),
      );
      c.handleScroll(delta: 40, pixels: 100, maxExtent: 2000);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
    });

    testWidgets('alvos ≥ 44 pt e sem overflow em 320', (t) async {
      await t.pumpWidget(host(const BldrNavBarV3(selectedIndex: 0),
          width: 320));
      final size = t.getSize(find.bySemanticsLabel('Dashboard').first);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      expect(t.takeException(), isNull);
    });

    testWidgets('fonte de scroll ignora horizontal e aninhada', (t) async {
      final c = BldrNavBarController();
      addTearDown(c.dispose);
      await t.pumpWidget(MaterialApp(
        home: BldrNavBarScope(
          controller: c,
          child: BldrNavScrollSource(
            child: ListView(
              children: [
                SizedBox(
                  height: 100,
                  child: ListView(
                    key: const Key('h'),
                    scrollDirection: Axis.horizontal,
                    children: List.generate(
                        30, (_) => const SizedBox(width: 100)),
                  ),
                ),
                ...List.generate(40, (_) => const SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ));
      await t.drag(find.byKey(const Key('h')), const Offset(-600, 0));
      await t.pumpAndSettle();
      expect(c.minimized, isFalse);
      await t.drag(find.byType(ListView).first, const Offset(0, -600));
      await t.pumpAndSettle();
      expect(c.minimized, isTrue);
    });
  });
}
