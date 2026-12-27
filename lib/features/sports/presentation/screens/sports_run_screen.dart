import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_sports_map.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/integrations/data/run_live_activity_service.dart';
import 'package:bldr_fitness/features/integrations/data/watch_service.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/repositories/sports_repository.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/run_tracking.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/share/sports_share_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/features/sports/presentation/widgets/sports_gps_summary_view.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

enum _RunPhase { idle, running, paused, finished }

/// BLDR RUN (Figma 27:1971–1974) para corrida, caminhada e pedalada.
/// GPS em primeiro e segundo plano (iOS: background mode `location` +
/// indicador azul; Android: serviço em primeiro plano com notificação),
/// sem permissão "sempre". Pedalada mostra velocidade; demais, pace.
class SportsRunScreen extends StatefulWidget {
  final SportKind kind;
  const SportsRunScreen({super.key, this.kind = SportKind.run})
      : assert(kind == SportKind.run || kind == SportKind.walk || kind == SportKind.ride);

  @override
  State<SportsRunScreen> createState() => _SportsRunScreenState();
}

class _SportsRunScreenState extends State<SportsRunScreen> with WidgetsBindingObserver {
  final _map = MapController();
  final _track = RunTrack();
  final _stopwatch = Stopwatch();
  StreamSubscription<Position>? _gps;
  StreamSubscription<Map<String, dynamic>>? _watch;
  Timer? _tick;
  _RunPhase _phase = _RunPhase.idle;
  LatLng? _here;
  DateTime? _startedAt;
  DateTime? _lastFix;
  bool _follow = true;
  bool _saving = false;
  bool _saved = false;

  static const _signalTimeout = Duration(seconds: 20);

  SportKind get kind => widget.kind;
  bool get _speedMode => SportMetrics.usesSpeed(kind);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _locate();
    _watch = getIt<WatchService>().watchActions.listen((msg) {
      final a = msg['acao_corrida'] as String?;
      if (a == 'pausar' && _phase == _RunPhase.running) _pause();
      if (a == 'retomar' && _phase == _RunPhase.paused) _resume();
      if (a == 'finalizar' && _phase != _RunPhase.idle && _phase != _RunPhase.finished) _finish();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ao voltar do segundo plano, redesenha (tempo/percurso acumulados).
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  Future<bool> _ensurePermission() async {
    final l = SportsFormat(context).l10n;
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (mounted) context.toast.error(l.sport2_run_gps_off);
      return false;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      if (!mounted) return false;
      final open = await BldrV2ConfirmDialog.show(
        context,
        title: l.sport2_run_perm_title,
        message: l.sport2_run_perm_body,
        confirmLabel: l.sport2_run_perm_open,
        cancelLabel: l.sport2_cancel,
      );
      if (open) await Geolocator.openAppSettings();
      return false;
    }
    return true;
  }

  Future<void> _locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return;
      final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      if (!mounted) return;
      setState(() => _here = LatLng(pos.latitude, pos.longitude));
      _map.move(_here!, 16);
    } catch (_) {/* sem posição inicial: mapa genérico até o primeiro fix */}
  }

  LocationSettings _settings() {
    final l = SportsFormat(context).l10n;
    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        activityType: kind == SportKind.ride
            ? ActivityType.otherNavigation
            : ActivityType.fitness,
        distanceFilter: 5,
        pauseLocationUpdatesAutomatically: false,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
      );
    }
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 2),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: l.sport2_run_notif_title,
          notificationText: l.sport2_run_notif_body,
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    }
    return const LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 5);
  }

  Future<void> _start() async {
    if (!await _ensurePermission() || !mounted) return;
    final settings = _settings();
    setState(() {
      _phase = _RunPhase.running;
      _track.reset();
      _stopwatch
        ..reset()
        ..start();
      _startedAt = DateTime.now();
      _lastFix = DateTime.now();
      _follow = true;
    });
    unawaited(getIt<RunLiveActivityService>().start(runTitle: SportsFormat(context).kind(kind)));
    unawaited(getIt<WatchService>().sendRunState(distanceMeters: 0, paceSecPerKm: 0));
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _gps = Geolocator.getPositionStream(locationSettings: settings).listen(
      _onFix,
      onError: (_) {
        if (mounted) setState(() => _lastFix = null);
      },
    );
  }

  void _onFix(Position p) {
    _lastFix = DateTime.now();
    final pt = LatLng(p.latitude, p.longitude);
    _here = pt;
    if (_phase != _RunPhase.running) {
      if (mounted) setState(() {});
      return;
    }
    final added = _track.add(
      pt,
      accuracyM: p.accuracy,
      at: p.timestamp,
    );
    if (added) {
      final pace = _track.paceSecPerKm(_stopwatch.elapsed.inSeconds)?.toDouble() ?? 0;
      unawaited(getIt<RunLiveActivityService>()
          .update(distanceMeters: _track.distanceMeters, paceSecPerKm: pace));
      unawaited(getIt<WatchService>()
          .sendRunState(distanceMeters: _track.distanceMeters, paceSecPerKm: pace));
    }
    if (_follow) _map.move(pt, _map.camera.zoom < 15 ? 17 : _map.camera.zoom);
    if (mounted) setState(() {});
  }

  void _pause() {
    setState(() {
      _phase = _RunPhase.paused;
      _stopwatch.stop();
      _track.breakSegment();
    });
    unawaited(getIt<RunLiveActivityService>().pause());
    unawaited(getIt<WatchService>().sendRunState(
        distanceMeters: _track.distanceMeters, paceSecPerKm: 0, isActive: false));
  }

  void _resume() {
    setState(() {
      _phase = _RunPhase.running;
      _stopwatch.start();
    });
    unawaited(getIt<RunLiveActivityService>().resume());
    unawaited(getIt<WatchService>()
        .sendRunState(distanceMeters: _track.distanceMeters, paceSecPerKm: 0));
  }

  Future<void> _finish() async {
    await _gps?.cancel();
    _gps = null;
    _tick?.cancel();
    _stopwatch.stop();
    unawaited(getIt<RunLiveActivityService>().end());
    unawaited(getIt<WatchService>().sendRunState(
        distanceMeters: _track.distanceMeters, paceSecPerKm: 0, finished: true));
    if (mounted) setState(() => _phase = _RunPhase.finished);
  }

  Future<void> _save() async {
    final f = SportsFormat(context);
    if (_saving || _saved) return;
    setState(() => _saving = true);
    final r = await getIt<SaveGpsActivity>()(GpsActivityInput(
      kind: kind,
      distanceMeters: _track.distanceMeters,
      durationSeconds: _stopwatch.elapsed.inSeconds,
      route: [for (final p in _track.points) GeoPoint(p.latitude, p.longitude)],
      earnedXp: _track.distanceMeters >= 1000 ? 500 : 0,
      startedAt: _startedAt ?? DateTime.now(),
      title: f.kind(kind),
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold(
      onSuccess: (_) {
        _saved = true;
        SportsCacheKeys.invalidate();
        if (kind == SportKind.run) {
          unawaited(getIt<TryIncrementOperation>()(
              'run_distance', (_track.distanceMeters / 1000).floor()));
        }
        context.toast.success(f.l10n.sport2_run_saved);
        setState(() {});
      },
      onFailure: (fail) => context.toast.error(fail.message),
    );
  }

  SportActivity get _summary => SportActivity(
        id: 'local',
        kind: kind,
        startedAt: _startedAt ?? DateTime.now(),
        durationSec: _stopwatch.elapsed.inSeconds,
        distanceMeters: _track.distanceMeters,
        route: [for (final p in _track.points) GeoPoint(p.latitude, p.longitude)],
      );

  void _share() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SportsShareScreen(
          payload: SportsSharePayload.fromActivity(SportsFormat(context), _summary)),
    ));
  }

  Future<bool> _confirmLeave() async {
    final l = SportsFormat(context).l10n;
    if (_phase == _RunPhase.idle || _saved) return true;
    final ok = await BldrV2ConfirmDialog.show(
      context,
      title: l.sport2_run_discard_title,
      message: l.sport2_run_discard_body,
      confirmLabel: l.sport2_run_discard,
      cancelLabel: l.sport2_cancel,
      destructive: true,
    );
    if (ok) await _finish();
    return ok;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gps?.cancel();
    _watch?.cancel();
    _tick?.cancel();
    if (_phase == _RunPhase.running || _phase == _RunPhase.paused) {
      unawaited(getIt<RunLiveActivityService>().end());
    }
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final sec = _stopwatch.elapsed.inSeconds;
    final dist = _track.distanceMeters;
    final pace = _track.paceSecPerKm(sec);
    final speed = SportMetrics.speedKmh(dist, sec);

    final body = _phase == _RunPhase.finished
        ? SportsGpsSummaryView(
            title: switch (kind) {
              SportKind.walk => l.sport2_run_done_walk,
              SportKind.ride => l.sport2_run_done_ride,
              _ => l.sport2_run_done_run,
            },
            subtitle: l.sport2_run_done_subtitle,
            route: _track.points,
            mapSemantics: l.sport2_route_map,
            stats: SportsSharePayload.fromActivity(f, _summary).stats,
            secondaryLabel: _saved ? l.sport2_run_saved_label : l.sport2_run_save,
            onSecondary: _saved ? null : _save,
            busy: _saving,
            primaryLabel: l.sport2_share_share,
            onPrimary: _share,
            topTrailing: _saved
                ? _circle(TablerIcons.x, l.sport2_close, () => Navigator.of(context).pop())
                : null,
          )
        : _live(f, dist, sec, pace, speed);

    return PopScope(
      canPop: _phase == _RunPhase.idle || _saved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && mounted) Navigator.of(this.context).pop();
      },
      child: body,
    );
  }

  Widget _live(SportsFormat f, double dist, int sec, int? pace, double? speed) {
    final l = f.l10n;
    final weak = _phase == _RunPhase.running &&
        (_lastFix == null || DateTime.now().difference(_lastFix!) > _signalTimeout);
    final status = switch (_phase) {
      _RunPhase.running when weak => '!  ${l.sport2_run_weak_signal}',
      _RunPhase.running => '●  ${l.sport2_run_live}',
      _RunPhase.paused => 'II  ${l.sport2_run_paused}',
      _ => null,
    };
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final top = MediaQuery.viewPaddingOf(context).top;
    final pos = _track.points.isNotEmpty ? _track.points.last : _here;
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: Stack(children: [
        Positioned.fill(
          child: Semantics(
            label: l.sport2_route_map,
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _here ?? const LatLng(-23.5505, -46.6333),
                initialZoom: _here == null ? 4 : 16,
                maxZoom: 18,
                backgroundColor: BldrSportsColorsV2.screenBg,
                onPositionChanged: (_, gesture) {
                  if (gesture && _follow) setState(() => _follow = false);
                },
              ),
              children: [
                BldrSportsMapStyle.tiles(),
                if (_track.points.length >= 2) BldrSportsMapStyle.route(_track.points),
                if (pos != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: pos,
                      width: 30,
                      height: 30,
                      child: Container(
                        decoration: const BoxDecoration(
                            color: BldrSportsColorsV2.runGpsHalo, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                              color: BldrSportsColorsV2.goldBright, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                  ]),
              ],
            ),
          ),
        ),
        Positioned(
          top: top + 8,
          left: 16,
          child: _circle(TablerIcons.chevron_left, l.sport2_back, () async {
            if (await _confirmLeave() && mounted) Navigator.of(context).pop();
          }),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: bottom + 16,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(
              alignment: Alignment.centerRight,
              child: _circle(TablerIcons.current_location, l.sport2_run_recenter, () {
                setState(() => _follow = true);
                if (pos != null) _map.move(pos, 17);
              }),
            ),
            const SizedBox(height: 20),
            if (status != null)
              Semantics(
                liveRegion: true,
                child: Text(status.toUpperCase(), style: BldrSportsTextV2.runStatus),
              ),
            const SizedBox(height: 8),
            Container(
              height: 104,
              decoration: BoxDecoration(
                color: BldrSportsColorsV2.runStatsPill,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: BldrSportsColorsV2.runStatsBorder),
              ),
              child: Row(children: [
                _stat(l.sport2_distance, f.kmValue(dist), 'km'),
                _divider(),
                _speedMode
                    ? _stat(l.sport2_speed, speed == null ? '--' : f.decimal1(speed), 'km/h')
                    : _stat(l.sport2_pace, pace == null ? '--:--' : f.paceValue(pace), 'min/km'),
                _divider(),
                _stat(l.sport2_time, f.clock(sec), sec >= 3600 ? 'h:min:s' : 'min:s'),
              ]),
            ),
            const SizedBox(height: 14),
            BldrSportsMapStyle.attributionLabel(),
            const SizedBox(height: 4),
            _actions(l),
          ]),
        ),
      ]),
    );
  }

  Widget _actions(AppLocalizations l) {
    switch (_phase) {
      case _RunPhase.idle:
        return _cta(switch (kind) {
          SportKind.walk => l.sport2_start_walk,
          SportKind.ride => l.sport2_start_ride,
          _ => l.sport2_start_run,
        }, _start, primary: true);
      case _RunPhase.running:
        return _cta(l.sport2_run_pause, _pause, primary: true);
      default:
        return Row(children: [
          Expanded(flex: 155, child: _cta(l.sport2_run_finish, _finish)),
          const SizedBox(width: 11),
          Expanded(flex: 220, child: _cta(l.sport2_run_resume, _resume, primary: true)),
        ]);
    }
  }

  Widget _cta(String label, VoidCallback onTap, {bool primary = false}) => Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 53,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary ? null : BldrSportsColorsV2.shareButtonBg,
              borderRadius: BorderRadius.circular(27),
              border: primary ? Border.all(color: BldrSportsColorsV2.gold) : null,
            ),
            child: Text(label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: primary ? BldrSportsTextV2.runCta : BldrSportsTextV2.runCtaNeutral),
          ),
        ),
      );

  Widget _stat(String label, String value, String unit) => Expanded(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label.toUpperCase(), maxLines: 1, style: BldrSportsTextV2.runStatLabel),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: BldrSportsTextV2.runStatValue),
          ),
          Text(unit, maxLines: 1, style: BldrSportsTextV2.runStatUnit),
        ]),
      );

  Widget _divider() =>
      Container(width: 1, height: 66, color: BldrSportsColorsV2.runStatsBorder);

  Widget _circle(IconData icon, String label, VoidCallback onTap) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 39,
                height: 39,
                decoration: const BoxDecoration(
                    color: BldrSportsColorsV2.runRecenter, shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: BldrSportsColorsV2.text),
              ),
            ),
          ),
        ),
      );
}
