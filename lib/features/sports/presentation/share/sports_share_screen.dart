import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gal/gal.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bldr_fitness/design_system/bldr_sports_map.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Conteúdo de um compartilhamento esportivo. Montado a partir da
/// atividade real (nunca de dados de exemplo).
class SportsSharePayload {
  final SportKind kind;
  final List<LatLng> route;

  /// Três métricas do rodapé (BLDR RUN) ou duas (trackers).
  final List<(String, String)> stats;

  /// Trackers: modalidade (BOXE), destaque (1 / 1), legenda e linha final.
  final String? kicker;
  final String? headline;
  final String? headlineLabel;
  final String? footer;

  const SportsSharePayload({
    required this.kind,
    required this.stats,
    this.route = const [],
    this.kicker,
    this.headline,
    this.headlineLabel,
    this.footer,
  });

  bool get isGps => kind.isGps;

  factory SportsSharePayload.fromActivity(SportsFormat f, SportActivity a) {
    final l = f.l10n;
    switch (a.kind) {
      case SportKind.rounds:
        final rest = (a.durationSec != null && a.workSec != null)
            ? (a.durationSec! - a.workSec!).clamp(0, 86400)
            : null;
        return SportsSharePayload(
          kind: a.kind,
          kicker: a.modality ?? f.kind(a.kind),
          headline: '${a.roundsCompleted ?? 0} / ${a.roundsPlanned ?? 0}',
          headlineLabel: l.sport2_share_rounds_done,
          stats: [
            (l.sport2_work, f.duration(a.workSec)),
            (l.sport2_rest, f.duration(rest)),
          ],
          footer: '${l.sport2_share_total} · ${f.duration(a.durationSec)}',
        );
      case SportKind.match:
        return SportsSharePayload(
          kind: a.kind,
          kicker: a.modality ?? f.kind(a.kind),
          headline: '${a.setsWon ?? 0} × ${a.setsLost ?? 0}',
          headlineLabel: f.result(a.matchResult ?? MatchResult.draw),
          stats: [
            (l.sport2_intensity_label,
                a.intensity == null ? f.none : '${a.intensity}/10'),
            (l.sport2_time, f.duration(a.durationSec)),
          ],
          footer: f.kind(a.kind),
        );
      default:
        return SportsSharePayload(
          kind: a.kind,
          route: [for (final p in a.route) LatLng(p.lat, p.lng)],
          stats: [
            (l.sport2_time, a.durationSec == null ? f.none : f.clock(a.durationSec!)),
            (l.sport2_distance, f.distance(a.distanceMeters)),
            SportMetrics.usesSpeed(a.kind)
                ? (l.sport2_speed, f.speed(a.speedKmh))
                : (l.sport2_pace, f.pace(a.paceSecPerKm)),
          ],
        );
    }
  }
}

enum _ShareMode { overlay, card }

/// Sports Share Engine (Figma 27:1975/1976, 27:1982/1983, 27:1988/1989):
/// Overlay (PNG transparente) ou Card, prévia 9:16, salvar e compartilhar.
class SportsShareScreen extends StatefulWidget {
  final SportsSharePayload payload;
  const SportsShareScreen({super.key, required this.payload});

  @override
  State<SportsShareScreen> createState() => _SportsShareScreenState();
}

class _SportsShareScreenState extends State<SportsShareScreen> {
  final _key = GlobalKey();
  _ShareMode _mode = _ShareMode.card;
  bool _busy = false;

  // 1080 × 1920 a partir da prévia de 268 px.
  static const double _previewW = 268;
  static const double _exportW = 1080;

  Future<File?> _render() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        _key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: _exportW / _previewW);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return null;
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/bldr_${widget.payload.kind.name}_${_mode.name}_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(data.buffer.asUint8List());
    return file;
  }

  Future<void> _save() async {
    final l = SportsFormat(context).l10n;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (!await Gal.hasAccess(toAlbum: false) &&
          !await Gal.requestAccess(toAlbum: false)) {
        if (mounted) context.toast.error(l.sport2_share_permission);
        return;
      }
      final file = await _render();
      if (file == null) throw StateError('render');
      await Gal.putImage(file.path);
      if (mounted) context.toast.success(l.sport2_share_saved);
    } on GalException catch (e) {
      if (mounted) {
        context.toast.error(e.type == GalExceptionType.accessDenied
            ? l.sport2_share_permission
            : l.sport2_share_error);
      }
    } catch (_) {
      if (mounted) context.toast.error(l.sport2_share_error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    final l = SportsFormat(context).l10n;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await _render();
      if (file == null) throw StateError('render');
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
    } catch (_) {
      if (mounted) context.toast.error(l.sport2_share_error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final p = widget.payload;
    final title = switch (p.kind) {
      SportKind.rounds => l.sport2_share_title_rounds,
      SportKind.match => l.sport2_share_title_match,
      SportKind.walk => l.sport2_share_title_walk,
      SportKind.ride => l.sport2_share_title_ride,
      SportKind.run => l.sport2_share_title_run,
    };
    final caption = _mode == _ShareMode.overlay
        ? (p.isGps ? l.sport2_share_caption_overlay_gps : l.sport2_share_caption_overlay)
        : (p.isGps ? l.sport2_share_caption_card_gps : l.sport2_share_caption_card);
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(27, 8, 27, 0),
                child: BldrSportsScreenHeader(
                    title: title, backSemantics: l.sport2_back),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(27, 21, 27, 0),
                child: BldrShareModeSelector(
                  labels: [l.sport2_share_overlay, l.sport2_share_card],
                  selected: _mode.index,
                  onChanged: (i) => setState(() => _mode = _ShareMode.values[i]),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(27, 22, 27, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: BldrSportsColorsV2.shareSurround,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Center(
                      child: FittedBox(
                        child: SizedBox(
                          width: _previewW,
                          height: 476,
                          child: Stack(children: [
                            // Prévia do "transparente" (não entra no PNG).
                            if (_mode == _ShareMode.overlay)
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: BldrSportsColorsV2.shareTransparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 16),
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Text(l.sport2_share_transparent.toUpperCase(),
                                          style: BldrSportsTextV2.shareHint),
                                    ),
                                  ),
                                ),
                              ),
                            RepaintBoundary(
                              key: _key,
                              child: SportsShareStory(
                                payload: p,
                                overlay: _mode == _ShareMode.overlay,
                                mapSemantics: l.sport2_route_map,
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(27, 16, 27, 0),
                child: Text(caption,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.shareCaption),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(27, 28, 27, 16),
                child: Row(children: [
                  Expanded(
                    flex: 155,
                    child: BldrShareActionButton(
                      label: l.sport2_share_save,
                      busy: _busy,
                      onTap: _busy ? null : _save,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    flex: 220,
                    child: BldrShareActionButton(
                      label: l.sport2_share_share,
                      primary: true,
                      busy: _busy,
                      onTap: _busy ? null : _share,
                    ),
                  ),
                ]),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// A arte 9:16 (268 × 476 na prévia; exportada em 1080 × 1920).
class SportsShareStory extends StatelessWidget {
  final SportsSharePayload payload;
  final bool overlay;
  final String mapSemantics;
  const SportsShareStory(
      {super.key, required this.payload, required this.overlay, required this.mapSemantics});

  static const monogram = 'assets/images/v2/sports_bldr_monogram.svg';

  @override
  Widget build(BuildContext context) {
    final p = payload;
    final radius = BorderRadius.circular(14);
    Widget logo() => SvgPicture.asset(monogram, width: 19, height: 23);

    if (p.isGps) {
      final stats = BldrShareStatsRow(stats: p.stats);
      if (overlay) {
        return SizedBox(
          width: 268,
          height: 476,
          child: Column(children: [
            const SizedBox(height: 66),
            logo(),
            const SizedBox(height: 18),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: BldrRouteSketch(points: p.route),
              ),
            ),
            const SizedBox(height: 30),
            stats,
            const SizedBox(height: 28),
          ]),
        );
      }
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: 268,
          height: 476,
          color: BldrSportsColorsV2.shareCardGps,
          child: Column(children: [
            SizedBox(
              height: 340,
              child: BldrSportsRouteMap(
                  points: p.route, radius: 14, semantics: mapSemantics),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: BldrSportsColorsV2.shareFooter,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(children: [
                  const SizedBox(height: 11),
                  logo(),
                  const SizedBox(height: 6),
                  stats,
                ]),
              ),
            ),
          ]),
        ),
      );
    }

    final content = Column(children: [
      const SizedBox(height: 57),
      logo(),
      const SizedBox(height: 28),
      Text((p.kicker ?? '').toUpperCase(),
          maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.shareKicker),
      const SizedBox(height: 26),
      Text(p.headline ?? '',
          maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.shareHeadline),
      Text((p.headlineLabel ?? '').toUpperCase(),
          maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.shareStatLabel),
      const SizedBox(height: 22),
      Container(width: 214, height: 1, color: BldrSportsColorsV2.shareDivider),
      const SizedBox(height: 18),
      Row(children: [
        for (final s in p.stats)
          Expanded(
            child: Column(children: [
              Text(s.$1.toUpperCase(), maxLines: 1, style: BldrSportsTextV2.shareStatLabel),
              const SizedBox(height: 8),
              Text(s.$2, maxLines: 1, style: BldrSportsTextV2.shareStatValueTracker),
            ]),
          ),
      ]),
      const SizedBox(height: 30),
      if (p.footer != null)
        Text(p.footer!.toUpperCase(), maxLines: 1, style: BldrSportsTextV2.shareFooterLine),
    ]);
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 268,
        height: 476,
        padding: const EdgeInsets.symmetric(horizontal: 27),
        color: overlay ? null : BldrSportsColorsV2.shareCardTracker,
        child: content,
      ),
    );
  }
}

/// TEMPO | DISTÂNCIA | PACE com separadores (37:40–47).
class BldrShareStatsRow extends StatelessWidget {
  final List<(String, String)> stats;
  const BldrShareStatsRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Row(children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0)
            Container(width: 1, height: 55, color: BldrSportsColorsV2.shareStatDivider),
          Expanded(
            child: Column(children: [
              const SizedBox(height: 4),
              Text(stats[i].$1.toUpperCase(),
                  maxLines: 1, style: BldrSportsTextV2.shareStatLabel),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(stats[i].$2,
                    maxLines: 1, style: BldrSportsTextV2.shareStatValue),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// Seletor OVERLAY | CARD (35:55–58).
class BldrShareModeSelector extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const BldrShareModeSelector(
      {super.key, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.shareSelectorBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Container(
                  alignment: Alignment.center,
                  decoration: i == selected
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: BldrSportsColorsV2.gold),
                        )
                      : null,
                  child: Text(labels[i].toUpperCase(),
                      style: i == selected
                          ? BldrSportsTextV2.shareModeSelected
                          : BldrSportsTextV2.shareMode),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// SALVAR IMAGEM (neutro) / COMPARTILHAR (borda dourada) — 53 de altura.
class BldrShareActionButton extends StatelessWidget {
  final String label;
  final bool primary;
  final bool busy;
  final VoidCallback? onTap;
  const BldrShareActionButton(
      {super.key, required this.label, this.primary = false, this.busy = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 53,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: BldrSportsColorsV2.shareButtonBg,
            borderRadius: BorderRadius.circular(27),
            border: Border.all(
                color: primary ? BldrSportsColorsV2.gold : BldrSportsColorsV2.shareButtonBorder,
                width: primary ? 1.5 : 1),
          ),
          child: busy && primary
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 1.6, color: BldrSportsColorsV2.gold))
              : Text(label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: primary
                      ? BldrSportsTextV2.shareButtonPrimary
                      : BldrSportsTextV2.shareButton),
        ),
      ),
    );
  }
}
