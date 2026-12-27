import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:bldr_fitness/design_system/bldr_sports_map.dart';
import 'package:bldr_fitness/features/sports/presentation/share/sports_share_screen.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Conclusão/detalhe de atividade GPS (Figma 27:1974): mapa escuro em tela
/// cheia com o percurso dourado, painel no topo, cartão de métricas e duas
/// ações (secundária neutra + COMPARTILHAR).
class SportsGpsSummaryView extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<LatLng> route;
  final List<(String, String)> stats;
  final String secondaryLabel;
  final VoidCallback? onSecondary;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool busy;
  final Widget? topTrailing;
  final Widget? topLeading;
  final String mapSemantics;

  const SportsGpsSummaryView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.stats,
    required this.secondaryLabel,
    required this.primaryLabel,
    required this.mapSemantics,
    this.onSecondary,
    this.onPrimary,
    this.busy = false,
    this.topTrailing,
    this.topLeading,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: Stack(children: [
        Positioned.fill(
          child: route.length >= 2
              ? Semantics(
                  label: mapSemantics,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCameraFit: CameraFit.bounds(
                        bounds: LatLngBounds.fromPoints(route),
                        padding: EdgeInsets.fromLTRB(40, top + 150, 40, 260),
                        maxZoom: 17,
                      ),
                      backgroundColor: BldrSportsColorsV2.screenBg,
                    ),
                    children: [
                      BldrSportsMapStyle.tiles(),
                      BldrSportsMapStyle.route(route),
                    ],
                  ),
                )
              : const ColoredBox(color: BldrSportsColorsV2.listBg),
        ),
        // Painel superior (35:40: #101010, 120 de altura).
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Container(
            color: BldrSportsColorsV2.runPanel,
            padding: EdgeInsets.fromLTRB(27, top + 12, 16, 14),
            child: Row(children: [
              if (topLeading != null) ...[topLeading!, const SizedBox(width: 6)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BldrSportsTextV2.runPanelTitle),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BldrSportsTextV2.runPanelSubtitle),
                  ],
                ),
              ),
              if (topTrailing != null) topTrailing!,
            ]),
          ),
        ),
        Positioned(
          left: 27,
          right: 27,
          bottom: bottom + 16,
          child: Column(children: [
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: BldrSportsColorsV2.runStatsCard,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: BldrShareStatsRow(stats: stats),
              ),
            ),
            const SizedBox(height: 22),
            BldrSportsMapStyle.attributionLabel(),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                flex: 155,
                child: BldrShareActionButton(
                    label: secondaryLabel, busy: busy, onTap: busy ? null : onSecondary),
              ),
              const SizedBox(width: 11),
              Expanded(
                flex: 220,
                child: BldrShareActionButton(
                    label: primaryLabel,
                    primary: true,
                    busy: busy,
                    onTap: busy ? null : onPrimary),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
