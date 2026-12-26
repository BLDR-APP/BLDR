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

/// Rodapé do card (Rev 2.5): sempre derivado do estado real; nunca
/// "atualizado hoje" sem `lastDataAt` de hoje.
enum GarminCardFooter {
  updatedToday,
  updatedOn,
  awaitingFirstSync,
  stale,
  reauthRequired,
  permissionsMissing,
  temporaryError,
}

GarminCardFooter resolveGarminCardFooter(GarminHomeState state,
    {required DateTime? lastDataAt,
    required DateTime now,
    required bool metricsFailed}) {
  switch (state) {
    case GarminHomeState.reauthRequired:
      return GarminCardFooter.reauthRequired;
    case GarminHomeState.permissionsMissing:
      return GarminCardFooter.permissionsMissing;
    case GarminHomeState.awaitingFirstSync:
    case GarminHomeState.hidden:
      return GarminCardFooter.awaitingFirstSync;
    case GarminHomeState.stale:
      return metricsFailed
          ? GarminCardFooter.temporaryError
          : GarminCardFooter.stale;
    case GarminHomeState.active:
      if (metricsFailed) return GarminCardFooter.temporaryError;
      final l = lastDataAt!.toLocal();
      final n = now.toLocal();
      return l.year == n.year && l.month == n.month && l.day == n.day
          ? GarminCardFooter.updatedToday
          : GarminCardFooter.updatedOn;
  }
}

/// Métricas só aparecem quando a conexão está ativa e com compartilhamento
/// (reauth/permissões revogadas → "--": dado pode não refletir o estado).
bool garminCardShowsMetrics(GarminHomeState s) =>
    s == GarminHomeState.active || s == GarminHomeState.stale;
