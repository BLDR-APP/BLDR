import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_run_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/match_tracker_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/round_timer_screen.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_schedule.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activity_detail_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Agenda (Figma 27:1990, 27:1993–1996): calendário do mês com marcação dos
/// dias com atividade (feita ou planejada), lista do dia, agendar, editar,
/// iniciar e cancelar. Datas no fuso do aparelho; banco em UTC.
class SportsAgendaScreen extends StatefulWidget {
  const SportsAgendaScreen({super.key});

  @override
  State<SportsAgendaScreen> createState() => _SportsAgendaScreenState();
}

class _SportsAgendaScreenState extends State<SportsAgendaScreen> with SwrStateMixin {
  late DateTime _month;
  late DateTime _day;
  List<ScheduledSport>? _schedule;
  List<SportActivity>? _done;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _month = DateTime(n.year, n.month);
    _day = DateTime(n.year, n.month, n.day);
    _load();
  }

  void _load({bool force = false}) {
    final m = _month;
    swrLoad<List<ScheduledSport>>(
      section: 'schedule',
      key: SportsCacheKeys.schedule(m),
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetSportSchedule>()(m),
      onData: (v) {
        if (m == _month) _schedule = v;
        _error = false;
      },
      onError: _onError,
    );
    swrLoad<List<SportActivity>>(
      section: 'activities',
      key: SportsCacheKeys.activities,
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetSportActivities>()(),
      onData: (v) => _done = v,
      onError: _onError,
    );
  }

  void _onError(Failure _, bool hadData) {
    if (!mounted) return;
    if (hadData || _schedule != null) {
      context.toast.error(SportsFormat(context).l10n.sport2_load_error,
          dedupeKey: 'sports.agenda');
    } else {
      setState(() => _error = true);
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _schedule = null;
      final n = DateTime.now();
      _day = (_month.year == n.year && _month.month == n.month)
          ? DateTime(n.year, n.month, n.day)
          : _month;
    });
    _load();
  }

  static DateTime _d(DateTime t) {
    final l = t.toLocal();
    return DateTime(l.year, l.month, l.day);
  }

  Set<int> get _markedDays {
    final out = <int>{};
    for (final s in _schedule ?? const <ScheduledSport>[]) {
      if (s.status == ScheduleStatus.skipped) continue;
      final d = _d(s.scheduledAt);
      if (d.year == _month.year && d.month == _month.month) out.add(d.day);
    }
    for (final a in _done ?? const <SportActivity>[]) {
      final d = _d(a.startedAt);
      if (d.year == _month.year && d.month == _month.month) out.add(d.day);
    }
    return out;
  }

  Future<void> _afterWrite() async {
    SportsCacheKeys.invalidate();
    _load(force: true);
  }

  Future<void> _create() async {
    final saved = await _ScheduleSheet.show(context, initialDay: _day);
    if (saved == true && mounted) await _afterWrite();
  }

  Future<void> _openScheduled(ScheduledSport s) async {
    final action = await _ScheduledDetailSheet.show(context, s);
    if (!mounted || action == null) return;
    final l = SportsFormat(context).l10n;
    switch (action) {
      case _DetailAction.start:
        await getIt<SetSportScheduleStatus>()(s.id, ScheduleStatus.done);
        if (!mounted) return;
        await _afterWrite();
        if (!mounted) return;
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => switch (s.kind) {
            SportKind.rounds => const RoundTimerScreen(),
            SportKind.match => const MatchTrackerScreen(),
            _ => SportsRunScreen(kind: s.kind),
          },
        ));
        if (mounted) await _afterWrite();
      case _DetailAction.edit:
        final saved = await _ScheduleSheet.show(context, initialDay: _day, editing: s);
        if (saved == true && mounted) await _afterWrite();
      case _DetailAction.cancel:
        final ok = await BldrV2ConfirmDialog.show(
          context,
          title: l.sport2_agenda_cancel_title,
          message: l.sport2_agenda_cancel_body,
          confirmLabel: l.sport2_agenda_cancel,
          cancelLabel: l.sport2_back,
          destructive: true,
        );
        if (!ok || !mounted) return;
        final r = await getIt<DeleteSportSchedule>()(s.id);
        if (!mounted) return;
        if (r.isFailure) {
          context.toast.error(l.sport2_agenda_save_error);
        } else {
          context.toast.success(l.sport2_agenda_cancelled);
          await _afterWrite();
        }
    }
  }

  Future<void> _openDone(SportActivity a) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => SportsActivityDetailScreen(activity: a)),
    );
    if (changed == true && mounted) _load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final loading = _schedule == null && !_error;
    final now = DateTime.now();
    final daySchedule = (_schedule ?? const <ScheduledSport>[])
        .where((s) => _d(s.scheduledAt) == _day && s.status != ScheduleStatus.skipped)
        .toList();
    final dayDone = (_done ?? const <SportActivity>[]).where((a) => _d(a.startedAt) == _day).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    return Scaffold(
      backgroundColor: BldrSportsColorsV2.screenBg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: RefreshIndicator(
              color: BldrSportsColorsV2.gold,
              onRefresh: () async => _load(force: true),
              child: ListView(
                key: const PageStorageKey('sports-agenda'),
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(27, 8, 27, 24),
                children: [
                  BldrSportsScreenHeader(title: l.sport2_agenda, backSemantics: l.sport2_back),
                  const SizedBox(height: 26),
                  Row(children: [
                    Expanded(
                      child: Text(DateFormat.yMMMM(loc).format(_month).toUpperCase(),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.agendaMonth),
                    ),
                    _arrow(TablerIcons.chevron_left, l.sport2_agenda_prev, () => _shiftMonth(-1)),
                    _arrow(TablerIcons.chevron_right, l.sport2_agenda_next, () => _shiftMonth(1)),
                  ]),
                  const SizedBox(height: 14),
                  BldrSportPanel(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
                    child: _MonthGrid(
                      month: _month,
                      selected: _day,
                      today: DateTime(now.year, now.month, now.day),
                      marked: _markedDays,
                      locale: loc,
                      onSelect: (d) => setState(() => _day = d),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(DateFormat.MMMMEEEEd(loc).format(_day).toUpperCase(),
                      style: BldrSportsTextV2.agendaDay),
                  const SizedBox(height: 14),
                  if (_error)
                    BldrSportEmptyState(
                      icon: TablerIcons.alert_circle,
                      message: l.sport2_load_error,
                      actionLabel: l.sport2_retry,
                      onAction: () {
                        setState(() => _error = false);
                        _load(force: true);
                      },
                    )
                  else if (loading)
                    BldrRedacted(
                      loading: true,
                      child: BldrSportActivityCard(
                        meta: '00:00',
                        kind: const BldrSportKindLabel.run(),
                        title: l.sport2_kind_run,
                        detail: '00:00',
                      ),
                    )
                  else if (daySchedule.isEmpty && dayDone.isEmpty)
                    BldrSportEmptyState(icon: TablerIcons.calendar, message: l.sport2_agenda_empty)
                  else ...[
                    for (final a in dayDone)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: BldrSportActivityCard(
                          key: ValueKey(a.key),
                          meta: f.when(a.startedAt, now),
                          status: f.status(a),
                          kind: f.kindLabel(a),
                          title: f.title(a),
                          detail: f.detail(a),
                          onTap: () => _openDone(a),
                        ),
                      ),
                    for (final s in daySchedule)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: BldrSportActivityCard(
                          key: ValueKey('schedule:${s.id}'),
                          meta: DateFormat.Hm(loc).format(s.scheduledAt.toLocal()),
                          status: s.status == ScheduleStatus.done
                              ? l.sport2_agenda_status_done
                              : s.isOverdue(now)
                                  ? l.sport2_agenda_status_overdue
                                  : l.sport2_agenda_status_planned,
                          kind: s.kind.isGps
                              ? const BldrSportKindLabel.run()
                              : BldrSportKindLabel.text(f.kind(s.kind)),
                          title: s.title ?? f.kind(s.kind),
                          detail: _detail(f, s, loc),
                          onTap: () => _openScheduled(s),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(27, 8, 27, 16),
            child: BldrSportsOutlineCta(
                label: '+ ${l.sport2_agenda_schedule}', height: 53, onTap: _error ? null : _create),
          ),
        ]),
      ),
    );
  }

  String _detail(SportsFormat f, ScheduledSport s, String loc) {
    final parts = <String>[DateFormat.Hm(loc).format(s.scheduledAt.toLocal())];
    if (s.goalMeters != null) {
      parts.add(f.l10n.sport2_agenda_goal_value(f.distance(s.goalMeters!.toDouble())));
    }
    if (s.durationMin != null) parts.add(f.duration(s.durationMin! * 60));
    if (s.notes != null) parts.add(s.notes!);
    return parts.join('  ·  ');
  }

  Widget _arrow(IconData icon, String label, VoidCallback onTap) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
              width: 44, height: 44, child: Icon(icon, size: 20, color: BldrSportsColorsV2.goldBright)),
        ),
      );
}

class _MonthGrid extends StatelessWidget {
  final DateTime month, selected, today;
  final Set<int> marked;
  final String locale;
  final ValueChanged<DateTime> onSelect;
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.today,
    required this.marked,
    required this.locale,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final lead = DateTime(month.year, month.month).weekday % 7; // domingo = 0
    // Iniciais dos dias (domingo primeiro), no idioma do app.
    final initials = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2023, 1, 1 + i)).substring(0, 1).toUpperCase()
    ];
    final cells = <Widget>[
      for (final s in initials)
        Center(child: Text(s, style: BldrSportsTextV2.agendaWeekday)),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++) _cell(DateTime(month.year, month.month, d)),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.15,
      children: cells,
    );
  }

  Widget _cell(DateTime d) {
    final isSel = d == selected;
    final hasDot = marked.contains(d.day);
    return Semantics(
      button: true,
      selected: isSel,
      label: DateFormat.yMMMMd(locale).format(d),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(d),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            width: 42,
            height: 42,
            decoration: isSel
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: BldrSportsColorsV2.gold),
                  )
                : null,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${d.day}',
                  style: isSel || d == today
                      ? BldrSportsTextV2.agendaDateSelected
                      : BldrSportsTextV2.agendaDate),
              const SizedBox(height: 3),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasDot ? BldrSportsColorsV2.goldBright : null,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

enum _DetailAction { start, edit, cancel }

/// Atividade planejada (27:1995): meta, iniciar, editar e cancelar.
abstract final class _ScheduledDetailSheet {
  static Future<_DetailAction?> show(BuildContext context, ScheduledSport s) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final when =
        '${DateFormat.MMMEd(loc).format(s.scheduledAt.toLocal()).toUpperCase()}  ·  ${DateFormat.Hm(loc).format(s.scheduledAt.toLocal())}';
    final planned = s.status == ScheduleStatus.planned;
    return BldrV2Sheet.show<_DetailAction>(
      context,
      eyebrow: l.sport2_agenda_planned_eyebrow,
      title: s.title ?? f.kind(s.kind),
      subtitle: when,
      child: Builder(builder: (ctx) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          BldrSportPanel(
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.sport2_agenda_goal.toUpperCase(), style: BldrSportsTextV2.kicker),
              const SizedBox(height: 8),
              Text(
                s.goalMeters != null
                    ? f.distance(s.goalMeters!.toDouble())
                    : s.durationMin != null
                        ? f.duration(s.durationMin! * 60)
                        : f.none,
                style: BldrSportsTextV2.agendaGoal,
              ),
              const SizedBox(height: 6),
              s.kind.isGps ? const BldrSportKindLabel.run() : BldrSportKindLabel.text(f.kind(s.kind)),
              if (s.notes != null) ...[
                const SizedBox(height: 10),
                Text(s.notes!, style: BldrSportsTextV2.screenSubtitle),
              ],
            ]),
          ),
          const SizedBox(height: 36),
          if (planned)
            BldrSportsOutlineCta(
                label: l.sport2_agenda_start,
                height: 53,
                onTap: () => Navigator.of(ctx).pop(_DetailAction.start)),
          const SizedBox(height: 8),
          _textAction(ctx, l.sport2_agenda_edit, _DetailAction.edit, BldrSportsTextV2.agendaLinkGold),
          _textAction(ctx, l.sport2_agenda_cancel, _DetailAction.cancel, BldrSportsTextV2.agendaLink),
        ]);
      }),
    );
  }

  static Widget _textAction(BuildContext ctx, String label, _DetailAction a, TextStyle style) =>
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(ctx).pop(a),
          child: SizedBox(
              height: 48, child: Center(child: Text(label.toUpperCase(), style: style))),
        ),
      );
}

/// Agendar / editar (27:1994).
class _ScheduleSheet extends StatefulWidget {
  final DateTime initialDay;
  final ScheduledSport? editing;
  const _ScheduleSheet({required this.initialDay, this.editing});

  static Future<bool?> show(BuildContext context,
      {required DateTime initialDay, ScheduledSport? editing}) {
    final l = SportsFormat(context).l10n;
    return BldrV2Sheet.show<bool>(
      context,
      title: editing == null ? l.sport2_agenda_schedule : l.sport2_agenda_edit,
      subtitle: l.sport2_agenda_sheet_subtitle,
      child: _ScheduleSheet(initialDay: initialDay, editing: editing),
    );
  }

  @override
  State<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends State<_ScheduleSheet> {
  late SportKind _kind;
  late DateTime _date;
  late TimeOfDay _time;
  final _goal = TextEditingController();
  final _notes = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    final now = DateTime.now();
    if (e != null) {
      final t = e.scheduledAt.toLocal();
      _kind = e.kind;
      _date = DateTime(t.year, t.month, t.day);
      _time = TimeOfDay.fromDateTime(t);
      if (e.goalMeters != null) {
        _goal.text = (e.goalMeters! / 1000).toStringAsFixed(e.goalMeters! % 1000 == 0 ? 0 : 1);
      }
      _notes.text = e.notes ?? '';
    } else {
      _kind = SportKind.run;
      final base = widget.initialDay.isBefore(DateTime(now.year, now.month, now.day))
          ? DateTime(now.year, now.month, now.day)
          : widget.initialDay;
      _date = base;
      final next = now.add(const Duration(hours: 1));
      _time = TimeOfDay(hour: next.hour, minute: 0);
    }
  }

  @override
  void dispose() {
    _goal.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime get _when => DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  Future<void> _pickDate() async {
    final n = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(n.year, n.month, n.day),
      lastDate: DateTime(n.year + 1, n.month, n.day),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _save() async {
    final l = SportsFormat(context).l10n;
    int? goal;
    final raw = _goal.text.trim().replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.]'), '');
    if (_kind.isGps && raw.isNotEmpty) {
      final km = double.tryParse(raw);
      if (km == null) {
        setState(() => _error = l.sport2_agenda_err_goal);
        return;
      }
      goal = (km * 1000).round();
    }
    final input = ScheduleInput(
      kind: _kind,
      scheduledAt: _when,
      goalMeters: goal,
      notes: _notes.text,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    final r = await getIt<SaveSportSchedule>()(input, id: widget.editing?.id);
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold(
      onSuccess: (_) {
        context.toast.success(l.sport2_agenda_saved);
        Navigator.of(context).pop(true);
      },
      onFailure: (fail) {
        final code = fail is ValidationFailure ? fail.cause : null;
        setState(() => _error = switch (code) {
              ScheduleInputError.past => l.sport2_agenda_err_past,
              ScheduleInputError.goal => l.sport2_agenda_err_goal,
              ScheduleInputError.notesTooLong => l.sport2_agenda_err_notes,
              _ => l.sport2_agenda_save_error,
            });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = SportsFormat(context);
    final l = f.l10n;
    final loc = Localizations.localeOf(context).toLanguageTag();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l.sport2_agenda_modality.toUpperCase(), style: BldrSportsTextV2.filterLabel),
      const SizedBox(height: 10),
      BldrSportPillRow(flex: const [1, 1, 1], pills: [
        BldrSportPill(
          selected: _kind.isGps,
          onTap: () => setState(() => _kind = SportKind.run),
          child: BldrRunWordmark(
              height: 10,
              color: _kind.isGps ? BldrSportsColorsV2.goldBright : BldrSportsColorsV2.mutedLight),
        ),
        BldrSportPill(
          label: l.sport2_kind_rounds,
          selected: _kind == SportKind.rounds,
          onTap: () => setState(() => _kind = SportKind.rounds),
        ),
        BldrSportPill(
          label: l.sport2_kind_match,
          selected: _kind == SportKind.match,
          onTap: () => setState(() => _kind = SportKind.match),
        ),
      ]),
      const SizedBox(height: 24),
      Row(children: [
        Expanded(
          child: _field(l.sport2_agenda_date, DateFormat.yMd(loc).format(_date), _pickDate),
        ),
        const SizedBox(width: 25),
        Expanded(
          child: _field(l.sport2_agenda_time, _time.format(context), _pickTime),
        ),
      ]),
      const SizedBox(height: 22),
      if (_kind.isGps) ...[
        Text(l.sport2_agenda_goal_optional.toUpperCase(), style: BldrSportsTextV2.filterLabel),
        const SizedBox(height: 10),
        _input(_goal, hint: l.sport2_agenda_goal_hint, keyboard: const TextInputType.numberWithOptions(decimal: true), suffix: 'km'),
        const SizedBox(height: 22),
      ],
      Text(l.sport2_agenda_notes.toUpperCase(), style: BldrSportsTextV2.filterLabel),
      const SizedBox(height: 10),
      _input(_notes, hint: l.sport2_agenda_notes_hint, maxLength: ScheduleInput.notesMax),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(_error!, style: BldrSportsTextV2.agendaError),
      ],
      const SizedBox(height: 28),
      BldrSportsOutlineCta(
        label: _saving ? l.sport2_agenda_saving : l.sport2_agenda_save,
        height: 53,
        onTap: _saving ? null : _save,
      ),
    ]);
  }

  Widget _field(String label, String value, VoidCallback onTap) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: BldrSportsTextV2.filterLabel),
          const SizedBox(height: 10),
          Semantics(
            button: true,
            label: '$label: $value',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: BldrSportPanel(
                radius: 14,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
                child: Text(value, maxLines: 1, style: BldrSportsTextV2.agendaInput),
              ),
            ),
          ),
        ],
      );

  Widget _input(TextEditingController c,
          {required String hint, TextInputType? keyboard, String? suffix, int? maxLength}) =>
      BldrSportPanel(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: TextField(
          controller: c,
          keyboardType: keyboard,
          maxLength: maxLength,
          style: BldrSportsTextV2.agendaInput,
          cursorColor: BldrSportsColorsV2.gold,
          decoration: BldrInputDecoration.bare(InputDecoration(
            hintText: hint,
            hintStyle: BldrSportsTextV2.screenSubtitle,
            counterText: '',
            suffixText: suffix,
            suffixStyle: BldrSportsTextV2.screenSubtitle,
          )),
        ),
      );
}
