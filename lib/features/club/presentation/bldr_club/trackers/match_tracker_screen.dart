import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_sports_tracker_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/tracker_storage.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/match_score.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/share/sports_share_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

enum _MatchState { idle, running, paused, done }

/// Match Tracker V2 (Figma 27:1984–1989): cronômetro, placar por sets,
/// intensidade, fim, salvar (nuvem aguardada, sem duplicar) e Share Engine.
class MatchTrackerScreen extends StatefulWidget {
  final String? initialModality;
  const MatchTrackerScreen({super.key, this.initialModality});

  static const modalities = ['Tênis', 'Padel', 'Beach Tennis'];
  static const _modalityKey = 'match_tracker_modality';

  @override
  State<MatchTrackerScreen> createState() => _MatchTrackerScreenState();
}

class _MatchTrackerScreenState extends State<MatchTrackerScreen> with WidgetsBindingObserver {
  String _modality = MatchTrackerScreen.modalities.first;
  final _score = MatchScore();
  double _intensity = 5;
  _MatchState _state = _MatchState.idle;

  // Cronômetro por relógio de parede.
  int _accumulated = 0;
  DateTime? _runningSince;
  Timer? _ticker;

  bool _saving = false;
  bool _saved = false;

  int get _elapsed =>
      _accumulated + (_runningSince == null ? 0 : DateTime.now().difference(_runningSince!).inSeconds);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadModality();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  Future<void> _loadModality() async {
    final initial = widget.initialModality;
    if (initial != null && MatchTrackerScreen.modalities.contains(initial)) {
      setState(() => _modality = initial);
      return;
    }
    final saved = (await SharedPreferences.getInstance()).getString(MatchTrackerScreen._modalityKey);
    if (mounted && saved != null && MatchTrackerScreen.modalities.contains(saved)) {
      setState(() => _modality = saved);
    }
  }

  Future<void> _pickModality(String m) async {
    setState(() => _modality = m);
    await (await SharedPreferences.getInstance()).setString(MatchTrackerScreen._modalityKey, m);
  }

  void _start() {
    setState(() {
      _state = _MatchState.running;
      _runningSince = DateTime.now();
      _saved = false;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() {});
    });
  }

  void _pause() {
    _ticker?.cancel();
    setState(() {
      _accumulated = _elapsed;
      _runningSince = null;
      _state = _MatchState.paused;
    });
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _accumulated = 0;
      _runningSince = null;
      _score.reset();
      _intensity = 5;
      _state = _MatchState.idle;
      _saved = false;
    });
  }

  void _finish() {
    _ticker?.cancel();
    setState(() {
      _accumulated = _elapsed;
      _runningSince = null;
      _state = _MatchState.done;
    });
    _showSummary();
  }

  SportActivity get _activity => SportActivity(
        id: 'match',
        kind: SportKind.match,
        startedAt: DateTime.now(),
        modality: _modality,
        matchResult: _score.result,
        setsWon: _score.setsWon,
        setsLost: _score.setsLost,
        intensity: _intensity.round(),
        durationSec: _accumulated,
      );

  Future<void> _save() async {
    if (_saving || _saved) return;
    final l = AppLocalizations.of(context);
    setState(() => _saving = true);
    final r = await getIt<SaveMatchSession>()(
      modality: _modality,
      result: _score.resultLabel,
      sets: _score.toJson(),
      intensity: _intensity.round(),
      durationSec: _accumulated,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (r.isFailure) {
      context.toast.error(r.failureOrNull!.message);
      return;
    }
    _saved = true;
    await TrackerStorage.saveSession('match_$_modality', {
      'modality': _modality,
      'elapsedSeconds': _accumulated,
      'sets': _score.toJson(),
      'result': _score.result.name,
      'intensity': _intensity.round(),
    });
    SportsCacheKeys.invalidate();
    if (mounted) context.toast.success(l.sport2_tracker_saved);
  }

  Future<void> _showSummary() async {
    final f = SportsFormat(context);
    final l = f.l10n;
    final resultText = f.result(_score.result);
    final action = await BldrV2Sheet.show<String>(
      context,
      title: l.sport2_mt_summary_title,
      subtitle: l.sport2_mt_summary_subtitle(_modality, resultText, _score.setsWon, _score.setsLost),
      child: Builder(
        builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: BldrTrackerInfoTile(label: l.sport2_mt_sets_played, value: '${_score.validSets.length}')),
            const SizedBox(width: 10),
            Expanded(child: BldrTrackerInfoTile(label: l.sport2_mt_result, value: resultText)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: BldrTrackerInfoTile(label: l.sport2_mt_duration, value: f.duration(_accumulated))),
            const SizedBox(width: 10),
            Expanded(child: BldrTrackerInfoTile(label: l.sport2_intensity_label, value: '${_intensity.round()}/10')),
          ]),
          const SizedBox(height: 14),
          for (final (i, s) in _score.validSets.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(children: [
                SizedBox(
                    width: 110,
                    child: Text(l.sport2_mt_set_n(i + 1).toUpperCase(), style: BldrSportsTextV2.trackerHistoryDetail)),
                Text('${s.$1} × ${s.$2}', style: BldrSportsTextV2.trackerHistoryDetail),
              ]),
            ),
          const SizedBox(height: 28),
          BldrTrackerButton(label: l.sport2_rt_save, primary: true, onTap: () => Navigator.of(ctx).pop('save')),
          const SizedBox(height: 14),
          BldrTrackerButton(label: l.sport2_share_share, primary: true, onTap: () => Navigator.of(ctx).pop('share')),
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

  String _clock(int s) {
    final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '${two(h)}:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final live = _state == _MatchState.running || _state == _MatchState.paused;
    final editable = _state != _MatchState.done;
    final badge = switch (_state) {
      _MatchState.idle => l.sport2_mt_waiting,
      _MatchState.running => l.sport2_mt_live,
      _MatchState.paused => l.sport2_rt_paused,
      _MatchState.done => l.sport2_mt_done,
    };
    final (me, opp) = _score.current;
    return PopScope(
      canPop: !live,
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
                key: const PageStorageKey('match-tracker'),
                padding: const EdgeInsets.fromLTRB(27, 8, 27, 16),
                children: [
                  BldrTrackerHeader(title: l.sport2_kind_match, backSemantics: l.sport2_back),
                  const SizedBox(height: 22),
                  BldrTrackerModalityRow(
                    options: MatchTrackerScreen.modalities,
                    selected: _modality,
                    onSelect: live ? null : _pickModality,
                  ),
                  const SizedBox(height: 27),
                  BldrTrackerDisplay(badge: badge, value: _clock(_elapsed), compact: true),
                  const SizedBox(height: 22),
                  BldrTrackerScorePanel(
                    title: l.sport2_mt_score,
                    setLabel: l.sport2_mt_set_live(_score.setNumber),
                    meLabel: l.sport2_mt_you,
                    oppLabel: l.sport2_mt_opponent,
                    me: me,
                    opp: opp,
                    addSetLabel: l.sport2_mt_add_set,
                    decreaseLabel: l.sport2_rt_less,
                    increaseLabel: l.sport2_rt_more,
                    onPoint: editable ? (isMe, d) => setState(() => _score.point(me: isMe, delta: d)) : null,
                    onAddSet: editable ? () => setState(_score.addSet) : null,
                  ),
                  const SizedBox(height: 18),
                  BldrTrackerIntensity(
                    label: l.sport2_mt_intensity,
                    value: _intensity,
                    onChanged: editable ? (v) => setState(() => _intensity = v) : null,
                  ),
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

  Widget _controls(AppLocalizations l) {
    final (first, firstTap) = switch (_state) {
      _MatchState.idle => (l.sport2_rt_start, _start),
      _MatchState.running => (l.sport2_run_pause, _pause),
      _MatchState.paused => (l.sport2_run_resume, _start),
      _MatchState.done => (_saved ? l.sport2_mt_new : l.sport2_rt_save, _saved ? _reset : _save),
    };
    final (second, secondTap) = switch (_state) {
      _MatchState.idle => (l.sport2_rt_restart, _reset),
      _MatchState.done => (l.sport2_share_share, _showSummary),
      _ => (l.sport2_run_finish, _finish),
    };
    return Row(children: [
      Expanded(
          flex: 235,
          child: BldrTrackerButton(label: first, primary: true, onTap: _saving ? null : firstTap)),
      const SizedBox(width: 10),
      Expanded(flex: 141, child: BldrTrackerButton(label: second, primary: true, onTap: secondTap)),
    ]);
  }
}
