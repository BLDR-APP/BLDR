/// Frente Esportes V2 — entidades de domínio (sem Flutter, sem Supabase).
library;

/// Modalidades esportivas do BLDR. `run`/`walk`/`ride` são GPS (BLDR RUN);
/// `rounds` é o Round Timer; `match` é o Match Tracker.
enum SportKind {
  run,
  walk,
  ride,
  rounds,
  match;

  bool get isGps => this == run || this == walk || this == ride;

  /// Valor gravado no banco (`activity_type`, `sport_schedule.kind`).
  String get db => name;

  static SportKind? fromDb(String? v) {
    for (final k in SportKind.values) {
      if (k.name == v) return k;
    }
    return null;
  }
}

/// Filtro de "Suas atividades" (Figma 27:1997: Todas · BLDR RUN · Timer ·
/// Match).
enum SportFilter {
  all,
  run,
  timer,
  match;

  bool accepts(SportKind k) => switch (this) {
        SportFilter.all => true,
        SportFilter.run => k.isGps,
        SportFilter.timer => k == SportKind.rounds,
        SportFilter.match => k == SportKind.match,
      };
}

class GeoPoint {
  final double lat;
  final double lng;
  const GeoPoint(this.lat, this.lng);

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lat == lat && other.lng == lng;
  @override
  int get hashCode => Object.hash(lat, lng);
}

enum MatchResult {
  win,
  loss,
  draw;

  static MatchResult fromDb(String? v) => switch (v) {
        'win' => MatchResult.win,
        'loss' => MatchResult.loss,
        _ => MatchResult.draw,
      };
}

/// Atividade esportiva unificada. Campos de uma modalidade ficam `null` nas
/// outras — nunca 0 (métrica inexistente não é zero).
class SportActivity {
  /// Id da linha de origem. Único por [kind] (tabelas diferentes).
  final String id;
  final SportKind kind;
  final DateTime startedAt;
  final int? durationSec;
  final String? title;

  // GPS
  final double? distanceMeters;
  final List<GeoPoint> route;

  // Round Timer / Match
  final String? modality;
  final int? roundsCompleted;
  final int? roundsPlanned;
  final int? workSec;
  final MatchResult? matchResult;
  final int? setsWon;
  final int? setsLost;
  final int? intensity;

  const SportActivity({
    required this.id,
    required this.kind,
    required this.startedAt,
    this.durationSec,
    this.title,
    this.distanceMeters,
    this.route = const [],
    this.modality,
    this.roundsCompleted,
    this.roundsPlanned,
    this.workSec,
    this.matchResult,
    this.setsWon,
    this.setsLost,
    this.intensity,
  });

  /// Chave única entre tabelas (evita colisão de ids e duplicidade).
  String get key => '${kind.isGps ? 'gps' : kind.name}:$id';

  bool get hasRoute => route.length >= 2;

  /// Pace (s/km) para corrida e caminhada; `null` sem distância útil.
  int? get paceSecPerKm => SportMetrics.paceSecPerKm(distanceMeters, durationSec);

  /// Velocidade média (km/h) — métrica principal do ciclismo.
  double? get speedKmh => SportMetrics.speedKmh(distanceMeters, durationSec);
}

abstract final class SportMetrics {
  /// Distância mínima para pace confiável (mesmo critério do BLDR RUN).
  static const double minPaceDistanceM = 50;

  static int? paceSecPerKm(double? meters, int? seconds) {
    if (meters == null || seconds == null) return null;
    if (meters < minPaceDistanceM || seconds <= 0) return null;
    return (seconds / (meters / 1000)).round();
  }

  static double? speedKmh(double? meters, int? seconds) {
    if (meters == null || seconds == null || seconds <= 0 || meters <= 0) {
      return null;
    }
    return (meters / 1000) / (seconds / 3600);
  }

  /// Ciclismo mostra velocidade; corrida e caminhada, pace.
  static bool usesSpeed(SportKind k) => k == SportKind.ride;
}
