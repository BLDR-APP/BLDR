/// Modelo da Universal Connected Wearable Screen (Figma 158:131).
///
/// Decisão de produto: o frame 158:131 (desenhado com o WHOOP) é o template
/// único de gerenciamento de TODOS os wearables. Cada provedor entra aqui com
/// os próprios dados/capacidades; a tela é uma só.
enum WearableProvider { whoop, appleHealth, garmin, polar, coros, fitbit }

/// Estado REAL da integração. Nunca simulado.
enum WearableConnectionState {
  disconnected,
  connected,
  reauthRequired,

  /// Conectado, mas sem todas as permissões que o BLDR usa.
  partialPermissions,

  /// Infraestrutura pronta, credenciais/portal do provedor ainda pendentes.
  setupPending,

  /// Indisponível neste aparelho (ex.: Apple Health fora do iOS).
  unavailable,

  /// Decisão de produto: Polar, COROS e Fitbit.
  comingSoon,
  error,
}

/// Como o usuário autoriza. HealthKit não é OAuth: permissões ficam no iOS.
enum WearableAuthKind { oauth, healthKit, none }

/// Tipos de dado que o BLDR efetivamente lê de cada provedor.
enum WearableDataKind {
  recovery,
  strain,
  sleep,
  heartRate,
  activities,
  activeEnergy,
}

/// [granted]: true = confirmado; false = negado/ausente; null = o sistema
/// não informa (leitura do HealthKit).
class WearableDataItem {
  final WearableDataKind kind;
  final bool? granted;
  const WearableDataItem(this.kind, {this.granted});
}

class WearableIntegration {
  final WearableProvider provider;
  final WearableConnectionState state;
  final WearableAuthKind authKind;
  final DateTime? lastSync;
  final List<WearableDataItem> data;
  final bool canSync;

  const WearableIntegration({
    required this.provider,
    required this.state,
    required this.authKind,
    this.lastSync,
    this.data = const [],
    this.canSync = false,
  });

  bool get isLinked => switch (state) {
        WearableConnectionState.connected ||
        WearableConnectionState.reauthRequired ||
        WearableConnectionState.partialPermissions =>
          true,
        _ => false,
      };

  bool get canConnect => switch (state) {
        WearableConnectionState.disconnected ||
        WearableConnectionState.reauthRequired ||
        WearableConnectionState.error =>
          true,
        _ => false,
      };

  /// Desconectar no BLDR (OAuth). HealthKit: só pelo app Ajustes/Saúde.
  bool get canDisconnect => isLinked && authKind == WearableAuthKind.oauth;

  static const comingSoon = [
    WearableProvider.polar,
    WearableProvider.coros,
    WearableProvider.fitbit,
  ];
}
