import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/home/garmin_home_state.dart';

void main() {
  final now = DateTime.utc(2026, 12, 26, 12);
  GarminStatus s({
    bool configured = true,
    bool connected = true,
    bool reauth = false,
    List<String> perms = const ['ACTIVITY_EXPORT', 'HEALTH_EXPORT'],
    DateTime? last,
  }) =>
      GarminStatus(
          configured: configured,
          connected: connected,
          reauthRequired: reauth,
          permissions: perms,
          lastDataAt: last);

  test('sem status, não configurado ou desconectado → hidden', () {
    expect(resolveGarminHomeState(null, now), GarminHomeState.hidden);
    expect(resolveGarminHomeState(s(configured: false), now), GarminHomeState.hidden);
    expect(resolveGarminHomeState(s(connected: false), now), GarminHomeState.hidden);
  });

  test('conectado sem nenhum PUSH → awaitingFirstSync (aparece sem métricas)', () {
    expect(resolveGarminHomeState(s(), now), GarminHomeState.awaitingFirstSync);
  });

  test('dado recente → active; antigo (> 48 h) → stale', () {
    expect(resolveGarminHomeState(s(last: now.subtract(const Duration(hours: 3))), now),
        GarminHomeState.active);
    expect(resolveGarminHomeState(s(last: now.subtract(const Duration(hours: 49))), now),
        GarminHomeState.stale);
  });

  test('reauth tem precedência; sem permissão de exportação → permissionsMissing', () {
    expect(resolveGarminHomeState(s(reauth: true, last: now), now),
        GarminHomeState.reauthRequired);
    expect(resolveGarminHomeState(s(perms: const ['WORKOUT_IMPORT']), now),
        GarminHomeState.permissionsMissing);
  });

  test('GarminStatus.fromJson lê last_data_at; ausente ou inválido → null', () {
    final a = GarminStatus.fromJson({
      'configured': true,
      'connected': true,
      'permissions': ['HEALTH_EXPORT'],
      'last_data_at': '2026-12-26T10:00:00Z',
    });
    expect(a.lastDataAt, DateTime.utc(2026, 12, 26, 10));
    expect(GarminStatus.fromJson({'last_data_at': 'x'}).lastDataAt, isNull);
    expect(GarminStatus.fromJson({}).lastDataAt, isNull);
  });
}
