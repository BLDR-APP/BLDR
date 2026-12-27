import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:latlong2/latlong.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/share/sports_share_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/features/sports/presentation/widgets/sports_gps_summary_view.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Detalhe de uma atividade registrada. GPS usa a composição da conclusão
/// do BLDR RUN (27:1974) com favoritar (E9); trackers usam o card BLDR do
/// Share Engine (27:1983). Volta `true` quando algo mudou.
class SportsActivityDetailScreen extends StatefulWidget {
  final SportActivity activity;
  const SportsActivityDetailScreen({super.key, required this.activity});

  @override
  State<SportsActivityDetailScreen> createState() =>
      _SportsActivityDetailScreenState();
}

class _SportsActivityDetailScreenState extends State<SportsActivityDetailScreen> {
  bool? _favorite; // null = carregando
  bool _busy = false;
  bool _changed = false;

  SportActivity get a => widget.activity;

  @override
  void initState() {
    super.initState();
    if (a.kind.isGps && a.hasRoute) _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final r = await getIt<GetFavoriteRouteIds>()();
    if (!mounted) return;
    setState(() => _favorite = r.valueOrNull?.contains(a.id) ?? false);
  }

  Future<void> _toggleFavorite() async {
    final l = SportsFormat(context).l10n;
    final next = !(_favorite ?? false);
    setState(() => _favorite = next); // otimista
    final r = await getIt<SetRouteFavorite>()(a.id, next);
    if (!mounted) return;
    if (r.isFailure) {
      setState(() => _favorite = !next);
      context.toast.error(l.sport2_favorite_error);
      return;
    }
    _changed = true;
    SportsCacheKeys.invalidate();
    context.toast.success(next ? l.sport2_favorite_added : l.sport2_favorite_removed);
  }

  Future<void> _delete() async {
    final l = SportsFormat(context).l10n;
    final ok = await BldrV2ConfirmDialog.show(
      context,
      title: l.sport2_delete_activity,
      message: l.sport2_delete_activity_body,
      confirmLabel: l.sport2_delete,
      cancelLabel: l.sport2_cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await getIt<DeleteSportActivity>()(a);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.isFailure) {
      context.toast.error(l.sport2_delete_error);
      return;
    }
    SportsCacheKeys.invalidate();
    context.toast.success(l.sport2_deleted);
    Navigator.of(context).pop(true);
  }

  void _share() {
    final f = SportsFormat(context);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          SportsShareScreen(payload: SportsSharePayload.fromActivity(f, a)),
    ));
  }

  Widget _iconButton(IconData icon, String label, VoidCallback onTap, {Color? color}) =>
      Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: color ?? BldrSportsColorsV2.text),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final payload = SportsSharePayload.fromActivity(f, a);
    final back = _iconButton(TablerIcons.chevron_left, l.sport2_back,
        () => Navigator.of(context).pop(_changed));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: a.kind.isGps ? _gps(f, payload, back) : _tracker(f, payload, back),
    );
  }

  Widget _gps(SportsFormat f, SportsSharePayload p, Widget back) {
    final l = f.l10n;
    final canFavorite = a.hasRoute;
    return SportsGpsSummaryView(
      title: f.title(a),
      subtitle: '${f.kind(a.kind)} · ${f.when(a.startedAt, DateTime.now())}',
      route: [for (final x in a.route) LatLng(x.lat, x.lng)],
      stats: p.stats,
      mapSemantics: l.sport2_route_map,
      topLeading: back,
      topTrailing: _iconButton(TablerIcons.trash, l.sport2_delete_activity, _delete),
      secondaryLabel: !canFavorite
          ? l.sport2_delete
          : (_favorite ?? false)
              ? l.sport2_unfavorite
              : l.sport2_favorite,
      onSecondary: !canFavorite
          ? _delete
          : _favorite == null
              ? null
              : _toggleFavorite,
      primaryLabel: l.sport2_share_share,
      onPrimary: _share,
      busy: _busy,
    );
  }

  Widget _tracker(SportsFormat f, SportsSharePayload p, Widget back) {
    final l = f.l10n;
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(27, 8, 16, 0),
            child: Row(children: [
              back,
              const SizedBox(width: 6),
              Expanded(
                child: Text(f.title(a).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.screenTitle),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(27, 6, 27, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(f.when(a.startedAt, DateTime.now()),
                  style: BldrSportsTextV2.screenSubtitle),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(27, 22, 27, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: BldrSportsColorsV2.pillIdle,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Center(
                  child: FittedBox(
                    child: SportsShareStory(
                        payload: p, overlay: false, mapSemantics: l.sport2_route_map),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(27, 28, 27, 16),
            child: Row(children: [
              Expanded(
                flex: 155,
                child: BldrShareActionButton(
                    label: l.sport2_delete, busy: _busy, onTap: _busy ? null : _delete),
              ),
              const SizedBox(width: 11),
              Expanded(
                flex: 220,
                child: BldrShareActionButton(
                    label: l.sport2_share_share, primary: true, onTap: _busy ? null : _share),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
