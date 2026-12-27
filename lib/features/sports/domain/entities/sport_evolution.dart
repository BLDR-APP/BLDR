import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';

/// Períodos da Evolução (Figma 27:1991: 7D · 30D · 90D · 1A).
enum EvolutionPeriod {
  d7(7),
  d30(30),
  d90(90),
  y1(365);

  final int days;
  const EvolutionPeriod(this.days);
}

/// Granularidade das barras: dia (7D), semana (30D/90D) ou mês (1A).
enum BucketUnit { day, week, month }

class EvolutionBucket {
  final DateTime start; // início local do balde
  final double distanceMeters;
  final int sessions;
  const EvolutionBucket(this.start, this.distanceMeters, this.sessions);
}

class EvolutionTotals {
  final int sessions;

  /// `null` quando nenhuma atividade GPS do período tem distância.
  final double? distanceMeters;
  final int? activeSec;

  /// Pace médio ponderado (s/km) de corrida + caminhada; `null` sem dados.
  final int? avgPaceSecPerKm;

  const EvolutionTotals({
    required this.sessions,
    this.distanceMeters,
    this.activeSec,
    this.avgPaceSecPerKm,
  });
}

class SportEvolution {
  final EvolutionPeriod period;
  final DateTime from; // inclusivo, início do dia local
  final DateTime to; // exclusivo
  final EvolutionTotals current;
  final EvolutionTotals previous; // período anterior de mesmo tamanho
  final BucketUnit unit;
  final List<EvolutionBucket> buckets;

  /// Sessões por grupo do Figma: BLDR RUN (GPS), Round Timer, Match.
  final int runSessions;
  final int timerSessions;
  final int matchSessions;

  const SportEvolution({
    required this.period,
    required this.from,
    required this.to,
    required this.current,
    required this.previous,
    required this.unit,
    required this.buckets,
    required this.runSessions,
    required this.timerSessions,
    required this.matchSessions,
  });

  bool get isEmpty => current.sessions == 0;

  /// Variação percentual de sessões vs. período anterior; `null` sem base.
  int? get sessionsDeltaPct => _pct(current.sessions, previous.sessions);

  /// Variação percentual de distância; `null` sem base de comparação.
  int? get distanceDeltaPct {
    final c = current.distanceMeters, p = previous.distanceMeters;
    if (c == null || p == null || p <= 0) return null;
    return (((c - p) / p) * 100).round();
  }

  static int? _pct(int c, int p) => p <= 0 ? null : (((c - p) / p) * 100).round();
}

/// Agregação pura (testável): sem relógio, sem I/O.
abstract final class EvolutionCalculator {
  static SportEvolution compute(
    List<SportActivity> activities,
    EvolutionPeriod period,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final to = today.add(const Duration(days: 1));
    final from = to.subtract(Duration(days: period.days));
    final prevFrom = from.subtract(Duration(days: period.days));

    bool inRange(SportActivity a, DateTime s, DateTime e) {
      final t = a.startedAt.toLocal();
      return !t.isBefore(s) && t.isBefore(e);
    }

    final cur = activities.where((a) => inRange(a, from, to)).toList();
    final prev = activities.where((a) => inRange(a, prevFrom, from)).toList();

    final unit = switch (period) {
      EvolutionPeriod.d7 => BucketUnit.day,
      EvolutionPeriod.y1 => BucketUnit.month,
      _ => BucketUnit.week,
    };

    return SportEvolution(
      period: period,
      from: from,
      to: to,
      current: totals(cur),
      previous: totals(prev),
      unit: unit,
      buckets: _buckets(cur, from, to, unit),
      runSessions: cur.where((a) => a.kind.isGps).length,
      timerSessions: cur.where((a) => a.kind == SportKind.rounds).length,
      matchSessions: cur.where((a) => a.kind == SportKind.match).length,
    );
  }

  static EvolutionTotals totals(List<SportActivity> list) {
    final withDistance = list.where((a) => a.kind.isGps && a.distanceMeters != null);
    final withDuration = list.where((a) => a.durationSec != null);
    // Pace médio = tempo total / distância total de corrida + caminhada com
    // pace válido (ciclismo fica de fora: usa velocidade).
    final paced = list.where((a) =>
        (a.kind == SportKind.run || a.kind == SportKind.walk) &&
        a.paceSecPerKm != null);
    final pm = paced.fold<double>(0, (s, a) => s + a.distanceMeters!);
    final ps = paced.fold<int>(0, (s, a) => s + a.durationSec!);
    return EvolutionTotals(
      sessions: list.length,
      distanceMeters: withDistance.isEmpty
          ? null
          : withDistance.fold<double>(0, (s, a) => s + a.distanceMeters!),
      activeSec: withDuration.isEmpty
          ? null
          : withDuration.fold<int>(0, (s, a) => s + a.durationSec!),
      avgPaceSecPerKm: SportMetrics.paceSecPerKm(pm == 0 ? null : pm, ps),
    );
  }

  static List<EvolutionBucket> _buckets(
      List<SportActivity> list, DateTime from, DateTime to, BucketUnit unit) {
    final starts = <DateTime>[];
    switch (unit) {
      case BucketUnit.day:
        for (var d = from; d.isBefore(to); d = DateTime(d.year, d.month, d.day + 1)) {
          starts.add(d);
        }
      case BucketUnit.week:
        // Semanas de 7 dias contadas a partir de `from` (última pode ser menor).
        for (var d = from; d.isBefore(to); d = DateTime(d.year, d.month, d.day + 7)) {
          starts.add(d);
        }
      case BucketUnit.month:
        var m = DateTime(from.year, from.month);
        while (m.isBefore(to)) {
          starts.add(m.isBefore(from) ? from : m);
          m = DateTime(m.year, m.month + 1);
        }
    }
    final out = <EvolutionBucket>[];
    for (var i = 0; i < starts.length; i++) {
      final s = starts[i];
      final e = i + 1 < starts.length ? starts[i + 1] : to;
      final inB = list.where((a) {
        final t = a.startedAt.toLocal();
        return !t.isBefore(s) && t.isBefore(e);
      });
      out.add(EvolutionBucket(
        s,
        inB.where((a) => a.kind.isGps).fold<double>(0, (x, a) => x + (a.distanceMeters ?? 0)),
        inB.length,
      ));
    }
    return out;
  }
}
