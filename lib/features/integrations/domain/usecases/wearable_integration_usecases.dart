import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/whoop_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/apple_health_access.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/garmin_repository.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/whoop_repository.dart';

/// Permissão Garmin necessária para o que o BLDR consome hoje (atividades).
const garminActivityPermission = 'ACTIVITY_EXPORT';

WearableIntegration whoopIntegration({
  required bool connected,
  DateTime? lastSync,
  bool failed = false,
}) {
  final state = failed
      ? WearableConnectionState.error
      : connected
          ? WearableConnectionState.connected
          : WearableConnectionState.disconnected;
  return WearableIntegration(
    provider: WearableProvider.whoop,
    state: state,
    authKind: WearableAuthKind.oauth,
    lastSync: connected ? lastSync : null,
    canSync: connected,
    data: [
      for (final k in const [
        WearableDataKind.recovery,
        WearableDataKind.strain,
        WearableDataKind.sleep,
        WearableDataKind.heartRate,
        WearableDataKind.activities,
      ])
        WearableDataItem(k, granted: connected ? true : null),
    ],
  );
}

WearableIntegration garminIntegration(GarminStatus status) {
  final hasActivities = status.permissions.contains(garminActivityPermission);
  final state = !status.configured && !status.connected
      ? WearableConnectionState.setupPending
      : !status.connected
          ? WearableConnectionState.disconnected
          : status.reauthRequired
              ? WearableConnectionState.reauthRequired
              : hasActivities
                  ? WearableConnectionState.connected
                  : WearableConnectionState.partialPermissions;
  return WearableIntegration(
    provider: WearableProvider.garmin,
    state: state,
    authKind: WearableAuthKind.oauth,
    // Garmin entrega por PUSH: não há "sincronizar agora" nem horário real
    // de última sincronização exposto ao app.
    data: [
      WearableDataItem(WearableDataKind.activities,
          granted: status.connected ? hasActivities : null),
    ],
  );
}

WearableIntegration appleHealthIntegration({
  required bool available,
  required bool writeAuthorized,
  bool failed = false,
}) {
  final state = !available
      ? WearableConnectionState.unavailable
      : failed
          ? WearableConnectionState.error
          : writeAuthorized
              ? WearableConnectionState.connected
              : WearableConnectionState.disconnected;
  return WearableIntegration(
    provider: WearableProvider.appleHealth,
    state: state,
    authKind: WearableAuthKind.healthKit,
    data: [
      // Leitura: o iOS não informa (null). Escrita de calorias: consultável.
      const WearableDataItem(WearableDataKind.heartRate),
      const WearableDataItem(WearableDataKind.activities),
      WearableDataItem(WearableDataKind.activeEnergy,
          granted: available && !failed ? writeAuthorized : null),
    ],
  );
}

/// Estado real de todos os wearables, na ordem do Figma.
class GetWearableIntegrations {
  final WhoopRepository _whoop;
  final GarminRepository _garmin;
  final AppleHealthAccess _health;
  const GetWearableIntegrations(this._whoop, this._garmin, this._health);

  Future<Result<List<WearableIntegration>>> call() async {
    final results = await Future.wait<dynamic>([
      _whoop.getConnection(),
      _garmin.status(),
      _health.writeAuthorized(),
    ]);
    final whoopR = results[0] as Result<WhoopConnection?>;
    final garminR = results[1] as Result<GarminStatus>;
    final healthR = results[2] as Result<bool>;

    final whoopConnected = whoopR.valueOrNull?.isConnected == true;
    DateTime? lastSync;
    if (whoopConnected) {
      lastSync = (await _whoop.getTodayData()).valueOrNull?.syncedAt;
    }
    return Result.success([
      whoopIntegration(
        connected: whoopConnected,
        lastSync: lastSync,
        failed: whoopR.isFailure,
      ),
      appleHealthIntegration(
        available: _health.available,
        writeAuthorized: healthR.valueOrNull ?? false,
        failed: healthR.isFailure,
      ),
      garminIntegration(garminR.valueOrNull ?? GarminStatus.unavailable),
      for (final p in WearableIntegration.comingSoon)
        WearableIntegration(
          provider: p,
          state: WearableConnectionState.comingSoon,
          authKind: WearableAuthKind.none,
        ),
    ]);
  }
}

class RequestAppleHealthPermission {
  final AppleHealthAccess _health;
  const RequestAppleHealthPermission(this._health);
  Future<Result<bool>> call() => _health.requestPermission();
}
