import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// R4 — com PageStorageKey, o scroll volta à mesma posição quando a aba é
/// recriada pelo TabBarView (sem keep-alive).
void main() {
  testWidgets('TabBarView preserva o offset com PageStorageKey', (t) async {
    final controller = TabController(length: 2, vsync: const TestVSync());
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TabBarView(
          controller: controller,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            ListView(
              key: const PageStorageKey('tab_a'),
              children: List.generate(
                  60, (i) => SizedBox(height: 80, child: Text('a$i'))),
            ),
            const Text('b'),
          ],
        ),
      ),
    ));
    await t.drag(find.byType(ListView), const Offset(0, -1200));
    await t.pumpAndSettle();
    final before =
        t.state<ScrollableState>(find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable))).position.pixels;
    controller.index = 1;
    await t.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
    controller.index = 0;
    await t.pumpAndSettle();
    final after =
        t.state<ScrollableState>(find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable))).position.pixels;
    expect(after, before);
  });
}
