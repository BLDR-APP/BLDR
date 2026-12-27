import 'dart:math';

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_schedule.dart';

/// Sessão concluída do Round Timer.
class RoundSessionInput {
  /// UUID v4 local (sem dependência) para idempotência do salvamento.
  static String newClientId() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  /// Id gerado no app (idempotência: reenvio não duplica).
  final String clientId;
  final String modality;
  final int roundsPlanned;
  final int roundsCompleted;
  final int roundSec;
  final int restSec;
  final int workSec;
  final int totalSec;
  final DateTime playedAt;

  const RoundSessionInput({
    required this.clientId,
    required this.modality,
    required this.roundsPlanned,
    required this.roundsCompleted,
    required this.roundSec,
    required this.restSec,
    required this.workSec,
    required this.totalSec,
    required this.playedAt,
  });
}

/// Atividade GPS concluída (corrida, caminhada, ciclismo).
class GpsActivityInput {
  final SportKind kind;
  final double distanceMeters;
  final int durationSeconds;
  final List<GeoPoint> route;
  final int earnedXp;
  final DateTime startedAt;
  final String title;

  const GpsActivityInput({
    required this.kind,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.route,
    required this.earnedXp,
    required this.startedAt,
    required this.title,
  });
}

abstract class SportsRepository {
  /// Atividades unificadas (GPS + partidas + rounds), mais recentes primeiro,
  /// a partir de [since] (inclusivo).
  Future<Result<List<SportActivity>>> activities({required DateTime since});

  Future<Result<void>> saveGpsActivity(GpsActivityInput input);
  Future<Result<void>> saveRoundSession(RoundSessionInput input);
  Future<Result<void>> deleteActivity(SportActivity activity);

  // Agenda
  Future<Result<List<ScheduledSport>>> schedule(
      {required DateTime from, required DateTime to});
  Future<Result<ScheduledSport>> createSchedule(ScheduleInput input);
  Future<Result<ScheduledSport>> updateSchedule(String id, ScheduleInput input);
  Future<Result<void>> setScheduleStatus(String id, ScheduleStatus status);
  Future<Result<void>> deleteSchedule(String id);

  // Rotas favoritas (referência à atividade GPS)
  Future<Result<Set<String>>> favoriteRouteIds();
  Future<Result<void>> setRouteFavorite(String activityId, bool favorite);
}
