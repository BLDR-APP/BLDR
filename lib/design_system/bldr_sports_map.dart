import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Estilo de mapa escuro oficial de Esportes (Figma 27:1971–1974, 27:1992).
///
/// Tiles: CARTO Dark Matter (sem chave). O projeto não tem Mapbox (nenhuma
/// dependência, token ou código) — trocar de provedor é mudar só
/// [BldrSportsMapStyle]. Atribuição exigida pelos termos OSM/CARTO.
abstract final class BldrSportsMapStyle {
  static const urlTemplate =
      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
  static const subdomains = ['a', 'b', 'c', 'd'];
  static const userAgent = 'com.bldr.app';
  static const attribution = '© OpenStreetMap · © CARTO';
  static const double routeWidth = 5;

  static TileLayer tiles() => TileLayer(
        urlTemplate: urlTemplate,
        subdomains: subdomains,
        userAgentPackageName: userAgent,
        retinaMode: true,
      );

  static PolylineLayer route(List<LatLng> points, {double? width}) =>
      PolylineLayer(polylines: [
        Polyline(
          points: points,
          strokeWidth: width ?? routeWidth,
          color: BldrColorsV2.gold,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      ]);

  /// Atribuição pequena no canto inferior (sempre visível).
  static Widget attributionLabel() => const Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: EdgeInsets.all(6),
          child: Text(attribution,
              style: TextStyle(
                  fontFamily: BldrTextV2.family,
                  fontSize: 9,
                  color: BldrSportsColorsV2.muted)),
        ),
      );
}

/// Mapa estático de um percurso concluído (Rotas, detalhe, resumo, share).
/// Sem interação; enquadra o trajeto.
class BldrSportsRouteMap extends StatelessWidget {
  final List<LatLng> points;
  final double radius;
  final bool interactive;
  final String semantics;
  const BldrSportsRouteMap({
    super.key,
    required this.points,
    required this.semantics,
    this.radius = 16,
    this.interactive = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasRoute = points.length >= 2;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: BldrSportsColorsV2.listBg,
          child: !hasRoute
              ? const SizedBox.expand()
              : Stack(children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCameraFit: CameraFit.bounds(
                        bounds: LatLngBounds.fromPoints(points),
                        padding: const EdgeInsets.all(28),
                        maxZoom: 17,
                      ),
                      interactionOptions: InteractionOptions(
                        flags: interactive
                            ? InteractiveFlag.pinchZoom | InteractiveFlag.drag
                            : InteractiveFlag.none,
                      ),
                      backgroundColor: BldrSportsColorsV2.listBg,
                    ),
                    children: [
                      BldrSportsMapStyle.tiles(),
                      BldrSportsMapStyle.route(points),
                    ],
                  ),
                  BldrSportsMapStyle.attributionLabel(),
                ]),
        ),
      ),
    );
  }
}

/// Miniatura estilizada do percurso (Figma 27:1992: desenho, não mapa).
/// Leve para listas longas: só o traço dourado normalizado.
class BldrRouteSketch extends StatelessWidget {
  final List<LatLng> points;
  const BldrRouteSketch({super.key, required this.points});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SketchPainter(points), size: Size.infinite);
}

class _SketchPainter extends CustomPainter {
  final List<LatLng> pts;
  _SketchPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length < 2) return;
    var minLat = pts.first.latitude, maxLat = minLat;
    var minLng = pts.first.longitude, maxLng = minLng;
    for (final p in pts) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    const pad = 10.0;
    final w = size.width - pad * 2, h = size.height - pad * 2;
    final dLat = (maxLat - minLat).abs() < 1e-9 ? 1e-9 : maxLat - minLat;
    final dLng = (maxLng - minLng).abs() < 1e-9 ? 1e-9 : maxLng - minLng;
    final k = (w / dLng) < (h / dLat) ? w / dLng : h / dLat;
    final ox = pad + (w - dLng * k) / 2, oy = pad + (h - dLat * k) / 2;
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = ox + (pts[i].longitude - minLng) * k;
      final y = oy + (maxLat - pts[i].latitude) * k;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = BldrColorsV2.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_SketchPainter old) => old.pts != pts;
}
