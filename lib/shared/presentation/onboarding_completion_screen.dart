import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/bldr_onboarding_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/onboarding/domain/entities/onboarding_plan.dart';
import 'package:bldr_fitness/features/onboarding/domain/onboarding_v2_rules.dart';
import 'package:bldr_fitness/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:bldr_fitness/features/onboarding/presentation/onboarding_plan_storage.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/subscription_usecases.dart';
import 'package:bldr_fitness/features/subscription/presentation/paywall/club_paywall_sheet.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_template.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/routes/app_routes.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Gera o plano (injeção para testes).
typedef OnboardingPlanGenerator = Future<Result<OnboardingPlan>> Function(
    Map<String, dynamic> data);

/// true = assinante BLDR CLUB ativo (pula o Paywall).
typedef ClubAccessCheck = Future<bool> Function();

/// Abre o Paywall; completa quando ele fecha (qualquer caminho).
typedef PaywallOpener = Future<void> Function(BuildContext context);

enum OnboardingPlanPhase { generating, error, ready }

/// Etapas 10 (HAVOK gerando — 3:281) e 11 (plano pronto — 3:323) do
/// Onboarding V2, seguidas do Paywall → Home (nota 3:408). A conclusão do
/// onboarding já foi gravada ANTES desta tela: fechar o app aqui ou no
/// Paywall nunca reinicia o onboarding.
class OnboardingCompletionScreen extends StatefulWidget {
  final Map<String, dynamic> onboardingData;
  final OnboardingPlanGenerator? generate;
  final ClubAccessCheck? hasClubAccess;
  final PaywallOpener? openPaywall;

  /// Passos narrativos do checklist (0 em testes).
  final Duration stepInterval;

  const OnboardingCompletionScreen({
    super.key,
    this.onboardingData = const {},
    this.generate,
    this.hasClubAccess,
    this.openPaywall,
    this.stepInterval = const Duration(milliseconds: 900),
  });

  @override
  State<OnboardingCompletionScreen> createState() =>
      _OnboardingCompletionScreenState();
}

class _OnboardingCompletionScreenState extends State<OnboardingCompletionScreen>
    with SingleTickerProviderStateMixin {
  static const _maxRegenerate = 2;

  OnboardingPlanPhase _phase = OnboardingPlanPhase.generating;
  int _stepIndex = 0;
  int _regenerateCount = 0;
  int _runId = 0;
  bool _starting = false;
  OnboardingPlan? _plan;
  int? _selectedDay;
  late final AnimationController _spin;

  Map<String, dynamic> get _d => widget.onboardingData;
  int get _days => (_d['workout_frequency_days'] as num?)?.toInt() ?? 3;
  double? get _weight => (_d['weight'] as num?)?.toDouble();
  double? get _target => (_d['target_weight'] as num?)?.toDouble();
  String get _goal => (_d['main_goal'] as String?) ?? '';
  String get _pace => (_d['goal_pace'] as String?) ?? OnboardingPace.moderate;
  OnboardingUnits get _units => _d['preferred_units'] == 'imperial'
      ? OnboardingUnits.imperial
      : OnboardingUnits.metric;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat();
    _run();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  // ── geração ──────────────────────────────────────────────────────────────

  Future<void> _run() async {
    final id = ++_runId;
    setState(() {
      _phase = OnboardingPlanPhase.generating;
      _stepIndex = 0;
      _plan = null;
    });
    unawaited(_narrate(id));
    final gen =
        widget.generate ?? (data) => getIt<GenerateOnboardingPlan>()(data);
    Result<OnboardingPlan>? result;
    try {
      result = await gen(_d).timeout(const Duration(seconds: 60));
    } catch (_) {
      result = null;
    }
    if (!mounted || id != _runId) return;
    final plan = result?.valueOrNull;
    if (plan == null) {
      setState(() => _phase = OnboardingPlanPhase.error);
      return;
    }
    if (widget.generate == null) await _persistPlan(plan);
    if (!mounted || id != _runId) return;
    setState(() {
      _plan = plan;
      _stepIndex = 4;
      _selectedDay = plan.today?.diaSemana ?? DateTime.now().weekday;
      _phase = OnboardingPlanPhase.ready;
    });
  }

  /// Checklist só avança enquanto a geração (real) roda; nunca recua e não
  /// atrasa o resultado. O último passo fica girando até a resposta.
  Future<void> _narrate(int id) async {
    for (var i = 1; i <= 3; i++) {
      await Future.delayed(widget.stepInterval);
      if (!mounted ||
          id != _runId ||
          _phase != OnboardingPlanPhase.generating) {
        return;
      }
      setState(() => _stepIndex = i);
    }
  }

  Future<void> _persistPlan(OnboardingPlan plan) async {
    final byWeekday = <int, Map<String, String>>{};
    for (final day in plan.plano) {
      final t = day.treino;
      if (t?.id != null)
        byWeekday[day.diaSemana] = {'id': t!.id!, 'name': t.name};
    }
    await OnboardingPlanStorage.saveTemplatesByWeekday(byWeekday);
    final saved = await getIt<SaveWeeklyPlan>()(plan.plano);
    if (saved.failureOrNull != null) {
      debugPrint('[PLANO] erro ao salvar plano semanal: '
          '${saved.failureOrNull!.message}');
    }
  }

  Future<void> _regenerate() async {
    if (_regenerateCount >= _maxRegenerate) return;
    _regenerateCount++;
    final previous = _plan;
    if (previous != null && widget.generate == null) {
      for (final day in previous.plano) {
        final id = day.treino?.id;
        if (id != null) await getIt<DeleteWorkoutTemplate>()(id);
      }
    }
    await _run();
  }

  // ── Plano pronto → Paywall → Home ───────────────────────────────────────

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    final check = widget.hasClubAccess ?? _defaultClubCheck;
    bool club;
    try {
      club = await check().timeout(const Duration(seconds: 6));
    } catch (_) {
      club = false; // na dúvida, mostra o Paywall (ele revalida a compra)
    }
    if (!mounted) return;
    if (!club) {
      final open = widget.openPaywall ?? _defaultPaywall;
      try {
        await open(context);
      } catch (_) {}
      if (!mounted) return;
    }
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.dashboard, (_) => false);
  }

  static Future<bool> _defaultClubCheck() async {
    final r = await getIt<GetPlanOverview>()();
    return r.valueOrNull?.hasClubAccess ?? false;
  }

  static Future<void> _defaultPaywall(BuildContext context) =>
      ClubPaywallSheet.show(context,
          continueFreeLabel: AppLocalizations.of(context).onb2_continue_free);

  // ── build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: switch (_phase) {
        OnboardingPlanPhase.generating => _generating(l),
        OnboardingPlanPhase.error => _error(l),
        OnboardingPlanPhase.ready => _ready(l),
      },
    );
  }

  String get _loc => Localizations.localeOf(context).toLanguageTag();

  String _w(double kg) {
    final v = UnitConversion.weightIn(_units, kg);
    final unit = _units == OnboardingUnits.metric ? 'kg' : 'lb';
    final f =
        NumberFormat(_units == OnboardingUnits.metric ? '0.0' : '0', _loc);
    return '${f.format(v)} $unit';
  }

  // 10 · HAVOK Gerando Plano
  Widget _generating(AppLocalizations l) {
    final target = _target;
    final steps = [
      l.onb2_gen_step1,
      l.onb2_gen_step2(_days),
      l.onb2_gen_step3,
      l.onb2_gen_step4,
    ];
    return BldrOnboardingScaffold(
      scrollBody: true,
      footer: const SizedBox(height: 0),
      body: Column(children: [
        const SizedBox(height: 40),
        _OrbitalMascot(spin: _spin),
        const SizedBox(height: 28),
        Text(l.onb2_gen_title,
            textAlign: TextAlign.center,
            style: BldrTextV2.scale(
                24, FontWeight.w700, BldrOnboardingColorsV2.textPrimary)),
        const SizedBox(height: 8),
        Text(
            target != null
                ? l.onb2_gen_subtitle_target(_w(target), _days)
                : l.onb2_gen_subtitle(_days),
            textAlign: TextAlign.center,
            style: BldrTextV2.scale(
                13, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
        const SizedBox(height: 28),
        BldrOnboardingCard(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              _CheckRow(
                label: steps[i],
                state: i < _stepIndex
                    ? _CheckState.done
                    : i == _stepIndex
                        ? _CheckState.running
                        : _CheckState.pending,
                spin: _spin,
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _error(AppLocalizations l) {
    return BldrOnboardingScaffold(
      footer: Column(mainAxisSize: MainAxisSize.min, children: [
        BldrOnboardingCta(
          key: const ValueKey('onb2-retry'),
          label: l.onb2_retry,
          onPressed: _run,
        ),
        const SizedBox(height: 12),
        TextButton(
          key: const ValueKey('onb2-continue-without-plan'),
          onPressed: _starting ? null : _start,
          child: Text(l.onb2_continue_without_plan,
              style: BldrTextV2.scale(
                  12, FontWeight.w500, BldrOnboardingColorsV2.textSecondary)),
        ),
      ]),
      body: Column(children: [
        const SizedBox(height: 60),
        const BldrHavokMascotHero(size: 150),
        const SizedBox(height: 28),
        Text(l.onb2_gen_error_title,
            textAlign: TextAlign.center,
            style: BldrTextV2.scale(
                24, FontWeight.w700, BldrOnboardingColorsV2.textPrimary)),
        const SizedBox(height: 8),
        Text(l.onb2_gen_error_subtitle,
            textAlign: TextAlign.center,
            style: BldrTextV2.scale(
                13, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
      ]),
    );
  }

  // 11 · Seu Plano Está Pronto
  Widget _ready(AppLocalizations l) {
    final plan = _plan!;
    final n = NumberFormat.decimalPattern(_loc);
    final kcal = plan.metaCalorica > 0
        ? plan.metaCalorica
        : (_d['target_calories'] as num?)?.toInt() ?? 0;
    final protein = plan.metaProteina > 0
        ? plan.metaProteina
        : (_d['target_protein'] as num?)?.toInt() ?? 0;
    final carbs = plan.metaCarboidrato > 0
        ? plan.metaCarboidrato
        : (_d['target_carbs'] as num?)?.toInt() ?? 0;
    final fat = plan.metaGordura > 0
        ? plan.metaGordura
        : (_d['target_fat'] as num?)?.toInt() ?? 0;
    final water = (_d['target_hydration_liters'] as num?)?.toDouble() ?? 0;
    final tdee = (_d['calculated_tdee'] as num?)?.toInt() ?? 0;
    final weight = _weight;
    final target = _target;
    final weeks =
        weight == null ? null : weeksToGoal(_goal, _pace, weight, target);
    final left = _maxRegenerate - _regenerateCount;

    final weekdays = [
      l.onb2_wd_mon,
      l.onb2_wd_tue,
      l.onb2_wd_wed,
      l.onb2_wd_thu,
      l.onb2_wd_fri,
      l.onb2_wd_sat,
      l.onb2_wd_sun,
    ];
    final byDay = {for (final d in plan.plano) d.diaSemana: d};
    final letters = <int, String>{};
    var letter = 0;
    for (var d = 1; d <= 7; d++) {
      final day = byDay[d];
      if (day != null && !day.isRestDay && day.treino != null) {
        letters[d] = String.fromCharCode(65 + letter++);
      }
    }
    final today = DateTime.now().weekday;
    int? featured;
    for (var k = 0; k < 7; k++) {
      final d = (today - 1 + k) % 7 + 1;
      if (letters.containsKey(d)) {
        featured = d;
        break;
      }
    }

    return BldrOnboardingScaffold(
      footer: Column(mainAxisSize: MainAxisSize.min, children: [
        BldrOnboardingCta(
          key: const ValueKey('onb2-start-now'),
          label: l.onb2_start_now,
          loading: _starting,
          onPressed: _start,
        ),
        if (left > 0 && !plan.isFallback) ...[
          const SizedBox(height: 12),
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey('onb2-regenerate'),
              behavior: HitTestBehavior.opaque,
              onTap: _starting ? null : _regenerate,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(TablerIcons.refresh,
                    size: 14, color: BldrOnboardingColorsV2.textSecondary),
                const SizedBox(width: 6),
                Text(l.onb2_ready_regenerate(left),
                    style: BldrTextV2.scale(12, FontWeight.w500,
                        BldrOnboardingColorsV2.textSecondary)),
              ]),
            ),
          ),
        ],
      ]),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: BldrOnboardingPill(
              label: l.onb2_ready_badge,
              icon: TablerIcons.sparkles,
              gold: true),
        ),
        const SizedBox(height: 8),
        Text(l.onb2_ready_title,
            style: BldrTextV2.scale(
                28, FontWeight.w700, BldrOnboardingColorsV2.textPrimary)),
        const SizedBox(height: 8),
        Text(l.onb2_ready_subtitle,
            style: BldrTextV2.scale(
                13, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
        const SizedBox(height: 16),
        if (weight != null && target != null) ...[
          _GoalBanner(
            label: '${_w(weight)}  →  ${_w(target)}',
            trailing: weeks == null ? null : l.onb2_ready_weeks(weeks),
          ),
          const SizedBox(height: 16),
        ],
        BldrOnboardingCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            BldrOnboardingSectionLabel(l.onb2_ready_daily),
            const SizedBox(height: 12),
            Row(children: [
              _Metric(value: n.format(kcal), label: l.onb2_ready_kcal),
              const SizedBox(width: 10),
              _Metric(
                  value: '${n.format(protein)} g', label: l.onb2_ready_protein),
              const SizedBox(width: 10),
              _Metric(
                  value: '${NumberFormat('0.0', _loc).format(water)} L',
                  label: l.onb2_ready_water),
            ]),
            const SizedBox(height: 12),
            Text(
                l.onb2_ready_macros(
                    n.format(carbs), n.format(fat), n.format(tdee)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BldrTextV2.scale(
                    11, FontWeight.w400, BldrOnboardingColorsV2.textMuted)),
          ]),
        ),
        if (featured != null) ...[
          const SizedBox(height: 16),
          _FeaturedWorkout(
            eyebrow: featured == today
                ? l.onb2_ready_today(
                    byDay[featured]!.treino!.name.toUpperCase())
                : l.onb2_ready_next(weekdays[featured - 1].toUpperCase()),
            template: byDay[featured]!.treino!,
            meta: (t) => l.onb2_ready_today_meta(
                t.exercises.length,
                t.exercises.fold<int>(0, (s, e) => s + e.sets),
                t.estimatedDurationMinutes ?? _defaultMinutes),
            onTap: () => _showDay(byDay[featured]!, weekdays),
          ),
        ],
        if (plan.isFallback) ...[
          const SizedBox(height: 16),
          Text(l.onb2_ready_fallback,
              style: BldrTextV2.scale(
                  12, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
        ],
        const SizedBox(height: 16),
        BldrOnboardingSectionLabel(l.onb2_ready_week),
        const SizedBox(height: 10),
        Row(children: [
          for (var d = 1; d <= 7; d++) ...[
            if (d > 1) const SizedBox(width: 6),
            Expanded(
              child: _DayTile(
                day: weekdays[d - 1],
                value: letters[d] ?? l.onb2_ready_off,
                rest: !letters.containsKey(d),
                selected: _selectedDay == d,
                onTap: () {
                  setState(() => _selectedDay = d);
                  final day = byDay[d];
                  if (day?.treino != null) _showDay(day!, weekdays);
                },
              ),
            ),
          ],
        ]),
      ]),
    );
  }

  int get _defaultMinutes => switch (_d['workout_duration_range']) {
        '30-45 min' => 40,
        '60-90 min' => 75,
        '90+ min' => 95,
        _ => 50,
      };

  void _showDay(PlanDay day, List<String> weekdays) {
    final t = day.treino;
    if (t == null) return;
    BldrV2Sheet.show<void>(
      context,
      eyebrow: weekdays[day.diaSemana - 1].toUpperCase(),
      title: t.name,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final e in t.exercises)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Expanded(
                child: Text(e.exercise?.name ?? e.freeName ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrTextV2.scale(15, FontWeight.w600,
                        BldrOnboardingColorsV2.textPrimary)),
              ),
              const SizedBox(width: 12),
              Text('${e.sets} × ${e.reps ?? '-'}',
                  style:
                      BldrTextV2.scale(13, FontWeight.w500, BldrColorsV2.gold)),
            ]),
          ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────

enum _CheckState { done, running, pending }

class _CheckRow extends StatelessWidget {
  final String label;
  final _CheckState state;
  final Animation<double> spin;

  const _CheckRow(
      {required this.label, required this.state, required this.spin});

  @override
  Widget build(BuildContext context) {
    final icon = switch (state) {
      _CheckState.done =>
        const Icon(TablerIcons.check, size: 18, color: BldrColorsV2.gold),
      _CheckState.running => RotationTransition(
          turns: spin,
          child: const Icon(TablerIcons.loader_2,
              size: 18, color: BldrColorsV2.gold)),
      _CheckState.pending => const Icon(TablerIcons.circle,
          size: 16, color: BldrOnboardingColorsV2.textMuted),
    };
    final style = switch (state) {
      _CheckState.done => BldrTextV2.scale(
          13, FontWeight.w400, BldrOnboardingColorsV2.textSecondary),
      _CheckState.running => BldrTextV2.scale(
          13, FontWeight.w600, BldrOnboardingColorsV2.textPrimary),
      _CheckState.pending =>
        BldrTextV2.scale(13, FontWeight.w400, BldrOnboardingColorsV2.textMuted),
    };
    return Row(children: [
      SizedBox(width: 18, height: 18, child: Center(child: icon)),
      const SizedBox(width: 12),
      Expanded(
        child: Text(label,
            maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
      ),
    ]);
  }
}

/// Anel orbital dourado + mascote oficial (frame 3:281, 200 pt).
class _OrbitalMascot extends StatelessWidget {
  final Animation<double> spin;
  const _OrbitalMascot({required this.spin});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              BldrColorsV2.gold.withValues(alpha: 0.12),
              BldrColorsV2.gold.withValues(alpha: 0),
            ]),
          ),
        ),
        RotationTransition(
          turns: spin,
          child: const SizedBox(
            width: 168,
            height: 168,
            child: CustomPaint(painter: _ArcPainter()),
          ),
        ),
        Container(
          width: 128,
          height: 128,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: BldrOnboardingColorsV2.card,
          ),
        ),
        Image.asset(kHavokMascotAsset,
            width: 104, height: 104, excludeFromSemantics: true),
      ]),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawArc(
        rect.deflate(1),
        0,
        6.2832,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = BldrOnboardingColorsV2.heroRingInner);
    canvas.drawArc(
        rect.deflate(1.5),
        -1.5708,
        2.4,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = BldrColorsV2.gold);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => false;
}

class _GoalBanner extends StatelessWidget {
  final String label;
  final String? trailing;
  const _GoalBanner({required this.label, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: BldrOnboardingColorsV2.selectedBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BldrOnboardingColorsV2.bannerBorder),
      ),
      child: Row(children: [
        const Icon(TablerIcons.target, size: 18, color: BldrColorsV2.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BldrTextV2.scale(
                  15, FontWeight.w700, BldrOnboardingColorsV2.textPrimary)),
        ),
        if (trailing != null)
          Text(trailing!,
              style: BldrTextV2.scale(12, FontWeight.w600, BldrColorsV2.gold)),
      ]),
    );
  }
}

class _Metric extends StatelessWidget {
  final String value;
  final String label;
  const _Metric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: BldrOnboardingColorsV2.iconBox,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                maxLines: 1,
                style:
                    BldrTextV2.scale(17, FontWeight.w700, BldrColorsV2.gold)),
          ),
          const SizedBox(height: 3),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BldrTextV2.scale(
                  11, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
        ]),
      ),
    );
  }
}

class _FeaturedWorkout extends StatelessWidget {
  final String eyebrow;
  final WorkoutTemplate template;
  final String Function(WorkoutTemplate) meta;
  final VoidCallback onTap;

  const _FeaturedWorkout({
    required this.eyebrow,
    required this.template,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: BldrOnboardingCard(
          radius: 18,
          borderColor: BldrOnboardingColorsV2.selectedBorderSoft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrTextV2.scale(
                          11, FontWeight.w600, BldrColorsV2.gold,
                          letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(template.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrTextV2.scale(17, FontWeight.w700,
                          BldrOnboardingColorsV2.textPrimary)),
                  const SizedBox(height: 4),
                  Text(meta(template),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrTextV2.scale(12, FontWeight.w400,
                          BldrOnboardingColorsV2.textSecondary)),
                ],
              ),
            ),
            const Icon(TablerIcons.chevron_right,
                size: 20, color: BldrColorsV2.gold),
          ]),
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  final String day;
  final String value;
  final bool rest;
  final bool selected;
  final VoidCallback onTap;

  const _DayTile({
    required this.day,
    required this.value,
    required this.rest,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gold = selected;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 60,
          decoration: BoxDecoration(
            color: gold
                ? BldrOnboardingColorsV2.selectedBg
                : BldrOnboardingColorsV2.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: gold
                    ? BldrColorsV2.gold
                    : BldrOnboardingColorsV2.cardBorder),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(day,
                maxLines: 1,
                style: BldrTextV2.scale(
                    11,
                    FontWeight.w500,
                    gold
                        ? BldrColorsV2.gold
                        : BldrOnboardingColorsV2.textMuted)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  maxLines: 1,
                  style: BldrTextV2.scale(
                      13,
                      FontWeight.w700,
                      gold
                          ? BldrColorsV2.gold
                          : rest
                              ? BldrOnboardingColorsV2.textMuted
                              : BldrOnboardingColorsV2.textPrimary)),
            ),
          ]),
        ),
      ),
    );
  }
}
