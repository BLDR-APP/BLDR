import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/profile/data/datasources/public_identity_datasource.dart';

// Regras de identidade pública (fallback do cliente = mesmas regras de
// public.public_identity, migration 20261225000042).
void main() {
  Map<String, dynamic> row({
    String id = 'u1',
    String? nickname,
    String? fullName = 'Maria Souza',
    String? avatar = 'https://cdn/a.png',
    String? photo = 'public',
  }) =>
      {
        'id': id,
        'username': 'maria',
        'full_name': fullName,
        'display_name': nickname,
        'avatar_url': avatar,
        'photo_visibility': photo,
      };

  group('resolvePublicIdentity', () {
    test('com apelido, o nome completo não sai', () {
      final r = resolvePublicIdentity(row(nickname: 'Mah'), 'viewer');
      expect(r['full_name'], 'Mah');
      expect(r['display_name'], 'Mah');
      expect(r.values, isNot(contains('Maria Souza')));
    });

    test('apelido vazio ou só espaços cai no nome completo', () {
      expect(resolvePublicIdentity(row(nickname: '   '), 'v')['full_name'],
          'Maria Souza');
      expect(resolvePublicIdentity(row(), 'v')['full_name'], 'Maria Souza');
    });

    test('foto pública sai; privada e squad não saem para terceiros', () {
      expect(resolvePublicIdentity(row(), 'v')['avatar_url'], isNotNull);
      expect(resolvePublicIdentity(row(photo: 'private'), 'v')['avatar_url'],
          isNull);
      expect(resolvePublicIdentity(row(photo: 'squad'), 'v')['avatar_url'],
          isNull);
    });

    test('o próprio usuário sempre vê a própria foto', () {
      expect(resolvePublicIdentity(row(photo: 'private'), 'u1')['avatar_url'],
          'https://cdn/a.png');
    });
  });

  group('overlayPublicIdentity', () {
    test('substitui nome e foto de rankings pela identidade pública', () {
      final out = overlayPublicIdentity(
        [
          {
            'user_id': 'u1',
            'full_name': 'Maria Souza',
            'avatar_url': 'x',
            'total': 9
          },
        ],
        {'u1': publicIdentityRow(id: 'u1', username: 'maria', name: 'Mah')},
      );
      expect(out.single['full_name'], 'Mah');
      expect(out.single['avatar_url'], isNull);
      expect(out.single['total'], 9);
    });

    test('sem identidade (ex.: bloqueio) não vaza nome nem foto', () {
      final out = overlayPublicIdentity(
        [
          {'user_id': 'u2', 'display_name': 'Real', 'avatar_url': 'x'},
        ],
        const {},
        nameKey: 'display_name',
      );
      expect(out.single['display_name'], isNull);
      expect(out.single['avatar_url'], isNull);
    });

    test('preserva a ordem do ranking', () {
      final out = overlayPublicIdentity(
        [
          {'user_id': 'b'},
          {'user_id': 'a'},
        ],
        {
          'a': publicIdentityRow(id: 'a', name: 'A'),
          'b': publicIdentityRow(id: 'b', name: 'B'),
        },
      );
      expect(out.map((r) => r['full_name']), ['B', 'A']);
    });
  });
}
