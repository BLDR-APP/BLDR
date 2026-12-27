import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vibration/vibration.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/tracker_storage.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/repositories/sports_repository.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/round_timer_engine.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/share/sports_share_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/design_system/bldr_sports_tracker_components.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Round Timer V2 (Figma 27:1977–1983): configuração, preparação, round,
/// descanso, pausa, fim, histórico, salvar (nuvem, idempotente) e Share
/// Engine. Contagem por relógio de parede: segundo plano não perde tempo.
class RoundTimerScreen extends StatefulWidget {
  final String? initialModality;
  const RoundTimerScreen({super.key, this.initialModality});

  static const modalities = ['Boxe', 'MMA', 'Jiu Jitsu', 'Muay Thai'];

  @override
  State<RoundTimerScreen> createState() => _RoundTimerScreenState();
}

class _RoundTimerScreenState extends State<RoundTimerScreen> with WidgetsBindingObserver {
  late String _modality = widget.initialModality ?? RoundTimerScreen.modalities.first;
  final _engine = RoundTimerEngine(roundSec: 180, restSec: 60, rounds: 6);
  int _roundMin = 3, _restMin = 1, _rounds = 6;
  Timer? _ticker;
  DateTime? _lastTick;
  List<Map<String, dynamic>> _history = [];

  // Sessão atual (para salvar/compartilhar uma única vez).
  String? _clientId;
  DateTime? _playedAt;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
    _loadHistory();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onTick();
  }

  Future<void> _loadSettings() async {
    final s = await TrackerStorage.getRoundSettings(_modality);
    if (!mounted) return;
    setState(() {
      _roundMin = (s['roundMins'] as int).clamp(1, 15);
      _restMin = (s['restMins'] as int).clamp(0, 10);
      _rounds = (s['numRounds'] as int).clamp(1, 30);
      _engine.configure(roundSec: _roundMin * 60, restSec: _restMin * 60, rounds: _rounds);
    });
  }

  Future<void> _loadHistory() async {
    final h = await TrackerStorage.getHistory('round_$_modality');
    if (mounted) setState(() => _history = h);
  }

  void _setConfig({int? round, int? rest, int? rounds}) {
    if (_engine.started) return;
    setState(() {
      _roundMin = round ?? _roundMin;
      _restMin = rest ?? _restMin;
      _rounds = rounds ?? _rounds;
      _engine.configure(roundSec: _roundMin * 60, restSec: _restMin * 60, rounds: _rounds);
    });
    TrackerStorage.saveRoundSettings(_modality, _roundMin, _restMin, _rounds);
  }

  void _pickModality(String m) {
    setState(() {
      _modality = m;
      _engine.reset();
    });
    _loadSettings();
    _loadHistory();
  }

  void _startTicker() {
    _ticker?.cancel();
    _lastTick = DateTime.now();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _onTick());
  }

  void _onTick() {
    if (!_engine.running || _lastTick == null) return;
    final now = DateTime.now();
    final whole = now.difference(_lastTick!).inSeconds;
    if (whole <= 0) return;
    _lastTick = _lastTick!.add(Duration(seconds: whole));
    final entered = _engine.advance(whole);
    if (entered.isNotEmpty) _buzz(entered.last);
    if (_engine.phase == RoundPhase.done) {
      _ticker?.cancel();
      _onDone();
    }
    if (mounted) setState(() {});
  }

  Future<void> _buzz(RoundPhase p) async {
    if ((await Vibration.hasVibrator()) == true) {
      Vibration.vibrate(duration: p == RoundPhase.work || p == RoundPhase.done ? 400 : 200);
    }
  }

  void _start() {
    setState(() {
      _engine.reset();
      _engine.start();
      _clientId = RoundSessionInput.newClientId();
      _playedAt = DateTime.now();
      _saved = false;
    });
    _startTicker();
  }

  void _pause() {
    _onTick();
    setState(_engine.pause);
    _ticker?.cancel();
  }

  void _resume() {
    setState(_engine.resume);
    _startTicker();
  }

  void _restart() {
    _ticker?.cancel();
    setState(_engine.reset);
  }

  void _finishEarly() {
    _ticker?.cancel();
    setState(_engine.finish);
    _onDone();
  }

  void _onDone() {
    if (_engine.totalSec <= 0) {
      setState(_engine.reset);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _showSummary());
  }

  SportActivity get _activity => SportActivity(
        id: _clientId ?? 'round',
        kind: SportKind.rounds,
        startedAt: _playedAt ?? DateTime.now(),
        modality: _modality,
        roundsCompleted: _engine.completedRounds,
        roundsPlanned: _engine.rounds,
        workSec: _engine.workDone,
        durationSec: _engine.totalSec,
      );

  Future<bool> _save() async {
    if (_saved) return true;
    final l = AppLocalizations.of(context);
    final r = await getIt<SaveRoundSession>()(RoundSessionInput(
      clientId: _clientId ?? RoundSessionInput.newClientId(),
      modality: _modality,
      roundsPlanned: _engine.rounds,
      roundsCompleted: _engine.completedRounds,
      roundSec: _engine.roundSec,
      restSec: _engine.restSec,
      workSec: _engine.workDone,
      totalSec: _engine.totalSec,
      playedAt: _playedAt ?? DateTime.now(),
    ));
    if (!mounted) return false;
    if (r.isFailure) {
      context.toast.error(r.failureOrNull!.message);
      return false;
    }
    _saved = true;
    await TrackerStorage.saveSession('round_$_modality', {
      'modality': _modality,
      'completedRounds': _engine.completedRounds,
      'numRounds': _engine.rounds,
      'totalWorkSeconds': _engine.workDone,
      'totalRestSeconds': _engine.restDone,
      'totalSeconds': _engine.totalSec,
    });
    SportsCacheKeys.invalidate();
    _loadHistory();
    if (mounted) context.toast.success(l.sport2_tracker_saved);
    return true;
  }

  Future<void> _showSummary() async {
    if (!mounted) return;
    final f = SportsFormat(context);
    final l = f.l10n;
    final action = await BldrV2Sheet.show<String>(
      context,
      title: l.sport2_rt_summary_title,
      child: Builder(
        builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: BldrTrackerStatTile(
                    value: '${_engine.completedRounds}/${_engine.rounds}', label: l.sport2_rt_rounds)),
            const SizedBox(width: 10),
            Expanded(child: BldrTrackerStatTile(value: f.minSec(_engine.workDone), label: l.sport2_work)),
            const SizedBox(width: 10),
            Expanded(child: BldrTrackerStatTile(value: f.minSec(_engine.restDone), label: l.sport2_rest)),
          ]),
          const SizedBox(height: 14),
          BldrTrackerTotalRow(label: l.sport2_share_total, value: f.duration(_engine.totalSec)),
          const SizedBox(height: 36),
          BldrTrackerButton(
              label: l.sport2_rt_save, primary: true, onTap: () => Navigator.of(ctx).pop('save')),
          const SizedBox(height: 14),
          BldrTrackerButton(
              label: l.sport2_share_share, primary: true, onTap: () => Navigator.of(ctx).pop('share')),
        ]),
      ),
    );
    if (!mounted) return;
    if (action == 'save') {
      await _save();
    } else if (action == 'share') {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => SportsShareScreen(payload: SportsSharePayload.fromActivity(f, _activity)),
      ));
    }
  }

  String _clock(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final e = _engine;
    final badge = switch (e.phase) {
      RoundPhase.ready => l.sport2_rt_ready,
      RoundPhase.prep => l.sport2_rt_prep,
      RoundPhase.work || RoundPhase.rest when e.paused => l.sport2_rt_paused,
      RoundPhase.work => l.sport2_rt_round_live,
      RoundPhase.rest => l.sport2_rt_rest_live,
      RoundPhase.done => l.sport2_rt_done,
    };
    final shown = e.phase == RoundPhase.done ? e.totalSec : e.remaining;
    final locked = e.started && e.phase != RoundPhase.done;
    return PopScope(
      canPop: !locked,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await BldrV2ConfirmDialog.show(
          context,
          title: l.sport2_tracker_leave_title,
          message: l.sport2_tracker_leave_body,
          confirmLabel: l.sport2_run_discard,
          cancelLabel: l.sport2_cancel,
          destructive: true,
        );
        if (ok && mounted) {
          _ticker?.cancel();
          Navigator.of(this.context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: BldrSportsColorsV2.screenBg,
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(
                key: const PageStorageKey('round-timer'),
                padding: const EdgeInsets.fromLTRB(27, 8, 27, 16),
                children: [
                  BldrTrackerHeader(title: l.sport2_kind_rounds, backSemantics: l.sport2_back),
                  const SizedBox(height: 22),
                  BldrTrackerModalityRow(
                    options: RoundTimerScreen.modalities,
                    selected: _modality,
                    onSelect: locked ? null : _pickModality,
                  ),
                  const SizedBox(height: 32),
                  BldrTrackerDisplay(
                    badge: badge,
                    value: _clock(shown),
                    caption: l.sport2_rt_round_of(e.currentRound, e.rounds),
                  ),
                  const SizedBox(height: 19),
                  BldrTrackerRoundDots(
                      total: e.rounds, current: e.currentRound, done: e.completedRounds),
                  const SizedBox(height: 27),
                  Row(children: [
                    Expanded(
                      child: BldrTrackerStepper(
                        label: l.sport2_rt_round,
                        value: f.minutes(_roundMin),
                        onMinus: !locked && _roundMin > 1 ? () => _setConfig(round: _roundMin - 1) : null,
                        onPlus: !locked && _roundMin < 15 ? () => _setConfig(round: _roundMin + 1) : null,
                        decreaseLabel: l.sport2_rt_less,
                        increaseLabel: l.sport2_rt_more,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BldrTrackerStepper(
                        label: l.sport2_rest,
                        value: f.minutes(_restMin),
                        onMinus: !locked && _restMin > 0 ? () => _setConfig(rest: _restMin - 1) : null,
                        onPlus: !locked && _restMin < 10 ? () => _setConfig(rest: _restMin + 1) : null,
                        decreaseLabel: l.sport2_rt_less,
                        increaseLabel: l.sport2_rt_more,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BldrTrackerStepper(
                        label: l.sport2_rt_rounds,
                        value: '$_rounds',
                        onMinus: !locked && _rounds > 1 ? () => _setConfig(rounds: _rounds - 1) : null,
                        onPlus: !locked && _rounds < 30 ? () => _setConfig(rounds: _rounds + 1) : null,
                        decreaseLabel: l.sport2_rt_less,
                        increaseLabel: l.sport2_rt_more,
                      ),
                    ),
                  ]),
                  if (!locked && _history.isNotEmpty) ...[
                    const SizedBox(height: 48),
                    Text(l.sport2_rt_history.toUpperCase(), style: BldrSportsTextV2.filterLabel),
                    const SizedBox(height: 12),
                    for (final h in _history.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: BldrTrackerHistoryRow(
                          date: _date(h['savedAt']),
                          detail: l.sport2_rt_history_row(
                              '${h['completedRounds']}/${h['numRounds']}',
                              f.duration(h['totalSeconds'] as int?)),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(27, 0, 27, 16),
              child: _controls(l),
            ),
          ]),
        ),
      ),
    );
  }

  String _date(Object? iso) {
    final d = DateTime.tryParse('$iso');
    if (d == null) return '';
    return DateFormat.Md(Localizations.localeOf(context).toLanguageTag()).format(d.toLocal());
  }

  Widget _controls(AppLocalizations l) {
    final e = _engine;
    if (e.phase == RoundPhase.prep) {
      return BldrTrackerButton(label: l.sport2_cancel, onTap: _restart);
    }
    if (e.phase == RoundPhase.ready || e.phase == RoundPhase.done) {
      return Row(children: [
        Expanded(flex: 104, child: BldrTrackerButton(label: l.sport2_rt_restart, primary: true, onTap: _restart)),
        const SizedBox(width: 11),
        Expanded(flex: 271, child: BldrTrackerButton(label: l.sport2_rt_start, primary: true, onTap: _start)),
      ]);
    }
    if (e.paused) {
      return Row(children: [
        Expanded(flex: 155, child: BldrTrackerButton(label: l.sport2_run_finish, onTap: _finishEarly)),
        const SizedBox(width: 11),
        Expanded(flex: 220, child: BldrTrackerButton(label: l.sport2_run_resume, primary: true, onTap: _resume)),
      ]);
    }
    return Row(children: [
      Expanded(flex: 104, child: BldrTrackerButton(label: l.sport2_rt_restart, primary: true, onTap: _restart)),
      const SizedBox(width: 11),
      Expanded(flex: 271, child: BldrTrackerButton(label: l.sport2_run_pause, primary: true, onTap: _pause)),
    ]);
  }
}
