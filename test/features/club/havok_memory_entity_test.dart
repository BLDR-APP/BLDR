import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';

HavokMemory _m(dynamic value) => HavokMemory(
    id: '1',
    category: 'goal',
    key: 'meta_10km',
    value: value,
    confidence: .8,
    updatedAt: DateTime(2026, 12, 26));

void main() {
  test('BL-43: memória estruturada mostra só o texto', () {
    expect(_m({'text': 'correr 10 km', 'kind': 'goal', 'until': '2027-03-31'}).displayValue,
        'correr 10 km');
    expect(_m({'text': 'x', 'until': '2027-03-31'}).until, DateTime(2027, 3, 31));
  });

  test('memórias antigas (texto ou outro tipo) continuam legíveis', () {
    expect(_m('halteres').displayValue, 'halteres');
    expect(_m(true).displayValue, 'true');
    expect(_m(null).displayValue, '');
    expect(_m('x').until, isNull);
  });

  test('edição preserva tipo e prazo', () {
    expect(_m({'text': 'a', 'kind': 'goal', 'until': '2027-03-31'}).valueWithText('b'),
        {'text': 'b', 'kind': 'goal', 'until': '2027-03-31'});
    expect(_m('a').valueWithText('b'), 'b');
  });
}
