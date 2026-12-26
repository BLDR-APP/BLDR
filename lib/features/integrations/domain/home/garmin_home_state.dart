import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';

/// Estado do card Garmin na Home (Garmin Rev 2.1, R4.4). Puro e testável.
///
/// Nenhum estado mostra valores fictícios: sem métrica real, o card mostra
/// "--" e nunca "atualizados hoje" sem `lastDataAt`.
enum GarminHomeState {
  /// Sem conexão: o card não aparece (fica o "Conecte outro dispositivo").
  hidden,

  /// Conectado, sem nenhum PUSH ainda.
  awaitingFirstSync,

  /// Conectado com dados recentes.
  active,

  /// Último dado há mais de [garminStaleAfter].
  stale,

  /// Refresh recusado: reconectar.
  reauthRequired,

  /// Conectado sem o compartilhamento necessário (ACTIVITY/HEALTH_EXPORT).
  permissionsMissing,
}

const garminStaleAfter = Duration(hours: 48);

GarminHomeState resolveGarminHomeState(GarminStatus? s, DateTime now) {
  if (s == null || !s.configured || !s.connected) return GarminHomeState.hidden;
  if (s.reauthRequired) return GarminHomeState.reauthRequired;
  const needed = {'ACTIVITY_EXPORT', 'HEALTH_EXPORT'};
  if (!s.permissions.any(needed.contains)) {
    return GarminHomeState.permissionsMissing;
  }
  final last = s.lastDataAt;
  if (last == null) return GarminHomeState.awaitingFirstSync;
  return now.difference(last) > garminStaleAfter
      ? GarminHomeState.stale
      : GarminHomeState.active;
}
