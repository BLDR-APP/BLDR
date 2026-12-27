import 'package:latlong2/latlong.dart';

import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';

/// Acumulador do percurso GPS (puro, sem plugin): filtra ruído, descarta
/// leituras imprecisas ou saltos impossíveis e não soma o trecho entre uma
/// pausa e a retomada.
class RunTrack {
  /// Leituras com precisão pior que isto são descartadas.
  static const double maxAccuracyM = 35;

  /// Abaixo disto o deslocamento é tratado como ruído parado.
  static const double minStepM = 3;

  /// Velocidade acima disto entre dois fixes é salto de GPS (≈ 108 km/h).
  static const double maxSpeedMs = 30;

  static const _dist = Distance();

  final List<LatLng> _points = [];
  double _meters = 0;
  DateTime? _lastAt;
  bool _gap = false;

  List<LatLng> get points => List.unmodifiable(_points);
  double get distanceMeters => _meters;

  void reset() {
    _points.clear();
    _meters = 0;
    _lastAt = null;
    _gap = false;
  }

  /// A próxima leitura começa um trecho novo (pausa/retomada ou perda de
  /// sinal): o ponto é desenhado, mas a distância até ele não é somada.
  void breakSegment() => _gap = true;

  /// Devolve `true` se o ponto entrou no percurso.
  bool add(LatLng p, {double? accuracyM, DateTime? at}) {
    if (accuracyM != null && accuracyM > maxAccuracyM) return false;
    if (_points.isEmpty) {
      _points.add(p);
      _lastAt = at;
      _gap = false;
      return true;
    }
    final step = _dist.as(LengthUnit.Meter, _points.last, p);
    if (_gap) {
      _points.add(p);
      _lastAt = at;
      _gap = false;
      return true;
    }
    if (step < minStepM) return false;
    if (at != null && _lastAt != null) {
      final dt = at.difference(_lastAt!).inMilliseconds / 1000;
      if (dt > 0 && step / dt > maxSpeedMs) return false;
    }
    _points.add(p);
    _meters += step;
    _lastAt = at;
    return true;
  }

  /// Pace médio da sessão; `null` enquanto a distância não é confiável.
  int? paceSecPerKm(int elapsedSec) => SportMetrics.paceSecPerKm(_meters, elapsedSec);
}
