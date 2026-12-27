import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:bldr_fitness/core/constants/onboarding_constants.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/design_system/bldr_onboarding_v2_components.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/achievements/presentation/achievements/achievement_provider.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/pending_username_listener.dart';
import 'package:bldr_fitness/features/onboarding/domain/onboarding_v2_rules.dart';
import 'package:bldr_fitness/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/onboarding_completion_screen.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Etapas do Onboarding V2 (Figma mkRHTqXTGtkkmrhiTD2ZQz).
enum OnboardingV2Step {
  welcome, // 2:80
  goal, // 2:141
  profile, // 2:235
  target, // 2:341 — só com perda/ganho
  routine, // 2:431
  week, // 2:529
  place, // 3:11
  sports, // 3:107
  injuries, // 3:207
}

/// Respostas do onboarding. Peso/altura sempre canônicos (kg/cm); a
/// unidade escolhida só muda a exibição.
class OnboardingV2Answers {
  String goal = OnboardingGoal.loseFat;
  String pace = OnboardingPace.moderate;
  OnboardingUnits units = OnboardingUnits.metric;
  String gender = OnboardingGender.male;
  int age = 28;
  double heightCm = 175;
  double weightKg = 75;
  double? targetWeightKg;
  String experience = OnboardingExperience.intermediate;
  String activity = OnboardingActivity.active;
  int days = 4;
  String duration = OnboardingDuration.all[1];
  String environment = OnboardingEnvironment.gym;
  final Set<String> equipment = {};
  final Set<String> sports = {};
  Set<String> muscleGroups = {}; // vazio = todos (equilibrado)
  List<String> injuries = const [OnboardingInjury.none];
  String injuryOther = '';
  String split = kDefaultSplitPreference;

  /// Mapa canônico gravado em `onboarding_data` e enviado ao
  /// `gerar-plano-havok` — mesmas chaves e valores do onboarding legado.
  Map<String, dynamic> toPayload(NutritionTargets? n) {
    final target = showsTargetWeightStep(goal) ? targetWeightKg : null;
    return {
      'onboarding_version': kCurrentOnboardingVersion,
      'gender': gender,
      'age': age.toDouble(),
      'height': double.parse(heightCm.toStringAsFixed(1)),
      'weight': double.parse(weightKg.toStringAsFixed(1)),
      'preferred_units':
          units == OnboardingUnits.metric ? 'metric' : 'imperial',
      'main_goal': goal,
      'goal_pace': goalHasPace(goal) ? pace : '',
      if (target != null)
        'target_weight': double.parse(target.toStringAsFixed(1)),
      'activity_level': activity,
      'experience_level': experience,
      'workout_frequency_days': days,
      'workout_duration_range': duration,
      'workout_environment': environment,
      'home_equipment': environment == OnboardingEnvironment.home
          ? [
              for (final e in OnboardingEquipment.all)
                if (equipment.contains(e)) e
            ]
          : <String>[],
      'regular_activities': [
        for (final s in OnboardingSports.all)
          if (sports.contains(s)) s
      ],
      'activity_details': <String, dynamic>{},
      'body_fat_image': '',
      'muscle_focus': muscleFocusIds(muscleGroups),
      'muscle_focus_all': muscleGroups.isEmpty,
      'injuries': injuriesWithOther(injuries, injuryOther),
      'injury_other_text': injuryOther.trim(),
      'split_preference': split,
      if (n != null) ...{
        'target_calories': n.calories,
        'target_protein': n.protein,
        'target_carbs': n.carbs,
        'target_fat': n.fat,
        'target_hydration_liters': n.hydrationLiters,
        'calculated_tdee': n.tdee,
      },
    };
  }

  NutritionTargets? nutrition() => calculateNutrition(
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        gender: gender,
        activityLevel: activity,
        goal: goal,
        pace: goalHasPace(goal) ? pace : '',
      );
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _a = OnboardingV2Answers();
  final _otherCtrl = TextEditingController();
  OnboardingV2Step _step = OnboardingV2Step.welcome;
  bool _saving = false;

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  List<OnboardingV2Step> get _visible => [
        for (final s in OnboardingV2Step.values)
          if (s != OnboardingV2Step.target || showsTargetWeightStep(_a.goal)) s
      ];

  void _go(int delta) {
    final v = _visible;
    final i = v.indexOf(_step) + delta;
    if (i < 0 || i >= v.length) return;
    final next = v[i];
    if (next == OnboardingV2Step.target) _ensureTarget();
    setState(() => _step = next);
  }

  void _ensureTarget() {
    final t = _a.targetWeightKg;
    if (t == null || !isValidTargetWeight(_a.goal, _a.weightKg, t)) {
      _a.targetWeightKg = defaultTargetWeightKg(_a.goal, _a.weightKg, _a.units);
    }
  }

  Future<bool> _onWillPop() async {
    if (_step == OnboardingV2Step.welcome) return true;
    _go(-1);
    return false;
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final n = _a.nutrition();
    final payload = _a.toPayload(n);
    final target = payload['target_weight'] as double?;
    final r =
        await getIt<CompleteOnboarding>()(payload, targetWeightKg: target);
    if (!mounted) return;
    if (r.failureOrNull != null) {
      setState(() => _saving = false);
      context.toast.error(AppLocalizations.of(context).onb2_save_error);
      return;
    }
    PendingUsernameListener.recheck();
    try {
      context.read<AchievementProvider>().checkAchievements('onboarding');
    } catch (_) {}
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) =>
          OnboardingCompletionScreen(onboardingData: payload),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  // ── formatação ───────────────────────────────────────────────────────────

  String get _loc => Localizations.localeOf(context).toLanguageTag();
  String _w(double kgValue, {bool unit = true}) {
    final v = UnitConversion.weightIn(_a.units, kgValue);
    final s = _a.units == OnboardingUnits.metric
        ? NumberFormat('0.0', _loc).format(v)
        : NumberFormat('0', _loc).format(v);
    return unit ? '$s $_unitW' : s;
  }

  String get _unitW => _a.units == OnboardingUnits.metric ? 'kg' : 'lb';

  String _h(double cm) {
    if (_a.units == OnboardingUnits.metric) return cm.round().toString();
    final (ft, inch) = UnitConversion.cmToFeetInches(cm);
    return "$ft'$inch\"";
  }

  // ── build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = _visible;
    final idx = v.indexOf(_step); // 0 = boas-vindas
    final total = v.length - 1;

    final Widget body = switch (_step) {
      OnboardingV2Step.welcome => _welcome(l),
      OnboardingV2Step.goal => _goal(l),
      OnboardingV2Step.profile => _profile(l),
      OnboardingV2Step.target => _target(l),
      OnboardingV2Step.routine => _routine(l),
      OnboardingV2Step.week => _week(l),
      OnboardingV2Step.place => _place(l),
      OnboardingV2Step.sports => _sports(l),
      OnboardingV2Step.injuries => _injuries(l),
    };

    final optional =
        _step == OnboardingV2Step.sports || _step == OnboardingV2Step.injuries;
    final last = _step == OnboardingV2Step.injuries;

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: _onWillPop,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BldrOnboardingScaffold(
          header: _step == OnboardingV2Step.welcome
              ? null
              : BldrOnboardingProgress(
                  label: l.onb2_step_of(idx, total),
                  fraction: idx / total,
                  percentLabel:
                      optional ? null : '${(idx / total * 100).round()}%',
                  skipLabel: optional ? l.onb2_skip : null,
                  onSkip: optional ? (last ? _finish : () => _go(1)) : null,
                ),
          body: KeyedSubtree(key: ValueKey(_step), child: body),
          footer: BldrOnboardingFooter(
            back: _step == OnboardingV2Step.welcome
                ? null
                : BldrOnboardingBackButton(
                    onPressed: () => _go(-1), semanticLabel: l.onb2_back),
            cta: BldrOnboardingCta(
              label: switch (_step) {
                OnboardingV2Step.welcome => l.onb2_start_now,
                OnboardingV2Step.injuries => l.onb2_generate,
                _ => l.onb2_continue,
              },
              loading: _saving,
              onPressed: !_canContinue ? null : (last ? _finish : () => _go(1)),
            ),
          ),
        ),
      ),
    );
  }

  bool get _canContinue => switch (_step) {
        OnboardingV2Step.target => _a.targetWeightKg != null &&
            isValidTargetWeight(_a.goal, _a.weightKg, _a.targetWeightKg!),
        _ => true,
      };

  Widget _gap(double h) => SizedBox(height: h);

  Widget _wrap(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);

  // 01 · Boas-vindas
  Widget _welcome(AppLocalizations l) {
    const c = BldrOnboardingColorsV2.textPrimary;
    return Column(children: [
      _gap(8),
      const BldrHavokMascotHero(),
      _gap(26),
      BldrOnboardingPill(
          label: l.onb2_welcome_pill, icon: TablerIcons.clock, gold: true),
      _gap(26),
      Text(l.onb2_welcome_title,
          textAlign: TextAlign.center,
          style: BldrTextV2.scale(28, FontWeight.w700, c)),
      _gap(10),
      Text(l.onb2_welcome_subtitle,
          textAlign: TextAlign.center,
          style: BldrTextV2.scale(
              15, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
      _gap(26),
      BldrOnboardingCard(
        child: Column(children: [
          BldrOnboardingBenefit(
              icon: TablerIcons.barbell,
              title: l.onb2_benefit_workouts,
              subtitle: l.onb2_benefit_workouts_sub),
          _gap(16),
          BldrOnboardingBenefit(
              icon: TablerIcons.tools_kitchen_2,
              title: l.onb2_benefit_macros,
              subtitle: l.onb2_benefit_macros_sub),
          _gap(16),
          BldrOnboardingBenefit(
              icon: TablerIcons.sparkles,
              title: l.onb2_benefit_havok,
              subtitle: l.onb2_benefit_havok_sub),
        ]),
      ),
    ]);
  }

  // 02 · Objetivo & Ritmo
  Widget _goal(AppLocalizations l) {
    final opts = [
      (
        OnboardingGoal.loseFat,
        TablerIcons.flame,
        l.onb2_goal_lose,
        l.onb2_goal_lose_sub
      ),
      (
        OnboardingGoal.maintain,
        TablerIcons.scale,
        l.onb2_goal_maintain,
        l.onb2_goal_maintain_sub
      ),
      (
        OnboardingGoal.gainMuscle,
        TablerIcons.barbell,
        l.onb2_goal_gain,
        l.onb2_goal_gain_sub
      ),
    ];
    final paces = [
      (OnboardingPace.light, l.onb2_pace_light, l.onb2_pace_light_sub),
      (OnboardingPace.moderate, l.onb2_pace_moderate, l.onb2_pace_moderate_sub),
      (
        OnboardingPace.aggressive,
        l.onb2_pace_aggressive,
        l.onb2_pace_aggressive_sub
      ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_goal_title, subtitle: l.onb2_goal_subtitle),
      _gap(22),
      for (final o in opts) ...[
        BldrOnboardingOption(
          icon: o.$2,
          title: o.$3,
          subtitle: o.$4,
          selected: _a.goal == o.$1,
          onTap: () => setState(() {
            if (_a.goal != o.$1) _a.targetWeightKg = null;
            _a.goal = o.$1;
          }),
        ),
        _gap(12),
      ],
      if (goalHasPace(_a.goal)) ...[
        _gap(10),
        const BldrOnboardingDivider(),
        _gap(22),
        BldrOnboardingSectionLabel(l.onb2_pace_label,
            trailing: l.onb2_pace_adjustable),
        _gap(12),
        Row(children: [
          for (var i = 0; i < paces.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: BldrOnboardingTile(
                title: paces[i].$2,
                value: l.onb2_rate_per_week(_rate(paces[i].$1)),
                caption: paces[i].$3,
                selected: _a.pace == paces[i].$1,
                highlightCaption: true,
                onTap: () => setState(() => _a.pace = paces[i].$1),
              ),
            ),
          ],
        ]),
      ],
    ]);
  }

  String _rate(String pace) {
    final kg = paceKgPerWeek(_a.goal, pace);
    final v = UnitConversion.weightIn(_a.units, kg);
    final sign = _a.goal == OnboardingGoal.loseFat ? '-' : '+';
    return '$sign${NumberFormat('0.0', _loc).format(v)} $_unitW';
  }

  // 03 · Seu Perfil
  Widget _profile(AppLocalizations l) {
    final metric = _a.units == OnboardingUnits.metric;
    // altura: 1 cm ou 1 polegada
    final hStep = metric ? 1.0 : UnitConversion.cmPerInch;
    final wStep = UnitConversion.weightToKg(
        _a.units, UnitConversion.weightStep(_a.units));
    void setH(double cm) => setState(() => _a.heightCm =
        cm.clamp(OnboardingLimits.minHeightCm, OnboardingLimits.maxHeightCm));
    void setW(double kg) => setState(() {
          _a.weightKg = kg.clamp(
              OnboardingLimits.minWeightKg, OnboardingLimits.maxWeightKg);
          _a.targetWeightKg = null;
        });
    double snapW(double kg) => UnitConversion.weightToKg(
        _a.units,
        (UnitConversion.weightIn(_a.units, kg) /
                    UnitConversion.weightStep(_a.units))
                .round() *
            UnitConversion.weightStep(_a.units));
    double snapH(double cm) => metric
        ? cm.roundToDouble()
        : UnitConversion.inchesToCm(
            UnitConversion.cmToInches(cm).roundToDouble());

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
        title: l.onb2_profile_title,
        trailing: BldrOnboardingSegmented(
          labels: [l.onb2_units_metric, l.onb2_units_imperial],
          selected: metric ? 0 : 1,
          onChanged: (i) => setState(() {
            _a.units =
                i == 0 ? OnboardingUnits.metric : OnboardingUnits.imperial;
            _a.targetWeightKg = null;
          }),
        ),
      ),
      _gap(18),
      Text(l.onb2_profile_subtitle,
          style: BldrTextV2.scale(
              13, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
      _gap(18),
      Row(children: [
        for (final g in [
          (OnboardingGender.male, TablerIcons.gender_male, l.onb2_gender_male),
          (
            OnboardingGender.female,
            TablerIcons.gender_female,
            l.onb2_gender_female
          ),
        ]) ...[
          if (g.$1 == OnboardingGender.female) const SizedBox(width: 12),
          Expanded(
            child: _GenderTile(
              icon: g.$2,
              label: g.$3,
              selected: _a.gender == g.$1,
              onTap: () => setState(() => _a.gender = g.$1),
            ),
          ),
        ],
      ]),
      _gap(18),
      BldrOnboardingStepper(
        label: l.onb2_age,
        unit: l.onb2_age_unit,
        previous: _a.age > OnboardingLimits.minAge ? '${_a.age - 1}' : '',
        current: '${_a.age}',
        next: _a.age < OnboardingLimits.maxAge ? '${_a.age + 1}' : '',
        onDecrement: _a.age > OnboardingLimits.minAge
            ? () => setState(() => _a.age--)
            : null,
        onIncrement: _a.age < OnboardingLimits.maxAge
            ? () => setState(() => _a.age++)
            : null,
        decrementLabel: l.onb2_decrease,
        incrementLabel: l.onb2_increase,
      ),
      _gap(18),
      BldrOnboardingStepper(
        label: l.onb2_height,
        unit: metric ? 'cm' : 'ft',
        previous: _h(snapH(_a.heightCm) - hStep),
        current: _h(snapH(_a.heightCm)),
        next: _h(snapH(_a.heightCm) + hStep),
        onDecrement: _a.heightCm - hStep >= OnboardingLimits.minHeightCm
            ? () => setH(snapH(_a.heightCm) - hStep)
            : null,
        onIncrement: _a.heightCm + hStep <= OnboardingLimits.maxHeightCm
            ? () => setH(snapH(_a.heightCm) + hStep)
            : null,
        decrementLabel: l.onb2_decrease,
        incrementLabel: l.onb2_increase,
      ),
      _gap(18),
      BldrOnboardingStepper(
        label: l.onb2_weight,
        unit: _unitW,
        previous: _w(snapW(_a.weightKg) - wStep, unit: false),
        current: _w(snapW(_a.weightKg), unit: false),
        next: _w(snapW(_a.weightKg) + wStep, unit: false),
        onDecrement: _a.weightKg - wStep >= OnboardingLimits.minWeightKg
            ? () => setW(snapW(_a.weightKg) - wStep)
            : null,
        onIncrement: _a.weightKg + wStep <= OnboardingLimits.maxWeightKg
            ? () => setW(snapW(_a.weightKg) + wStep)
            : null,
        decrementLabel: l.onb2_decrease,
        incrementLabel: l.onb2_increase,
      ),
    ]);
  }

  // 04 · Peso Alvo
  Widget _target(AppLocalizations l) {
    _ensureTarget();
    final target = _a.targetWeightKg!;
    final shown = UnitConversion.weightIn(_a.units, target);
    final step = UnitConversion.weightStep(_a.units);
    final delta = UnitConversion.weightIn(_a.units, target) -
        UnitConversion.weightIn(_a.units, _a.weightKg);
    final deltaStr =
        '${delta > 0 ? '+' : ''}${_a.units == OnboardingUnits.metric ? NumberFormat('0.0', _loc).format(delta) : NumberFormat('0', _loc).format(delta)} $_unitW';
    final weeks = weeksToGoal(_a.goal, _a.pace, _a.weightKg, target);
    void setShown(double v) =>
        setState(() => _a.targetWeightKg = clampTargetWeightKg(_a.goal,
            _a.weightKg, UnitConversion.weightToKg(_a.units, v), _a.units));
    final paceName = switch (_a.pace) {
      OnboardingPace.light => l.onb2_pace_light,
      OnboardingPace.aggressive => l.onb2_pace_aggressive,
      _ => l.onb2_pace_moderate,
    }
        .toLowerCase();
    final date = weeks == null
        ? ''
        : DateFormat.yMMM(_loc)
            .format(DateTime.now().add(Duration(days: weeks * 7)));
    final stepLabel = _a.units == OnboardingUnits.metric
        ? NumberFormat('0.0', _loc).format(step)
        : NumberFormat('0', _loc).format(step);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_target_title, subtitle: l.onb2_target_subtitle),
      _gap(26),
      BldrOnboardingCard(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        child: Column(children: [
          BldrOnboardingPill(
              label: l.onb2_target_current(_w(_a.weightKg), deltaStr),
              gold: true),
          _gap(18),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(_w(target, unit: false),
                    style: BldrTextV2.scale(32, FontWeight.w800,
                        BldrOnboardingColorsV2.textPrimary)),
                const SizedBox(width: 6),
                Text(_unitW,
                    style: BldrTextV2.scale(
                        24, FontWeight.w600, BldrColorsV2.gold)),
              ],
            ),
          ),
          _gap(18),
          BldrOnboardingRuler(
            value: shown,
            step: step,
            onChanged: setShown,
            labelFor: (v) => v.round().toString(),
          ),
          _gap(18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(
              child: BldrOnboardingPill(
                  label: '-$stepLabel $_unitW',
                  onTap: () => setShown(shown - step)),
            ),
            const SizedBox(width: 14),
            Flexible(
              child: BldrOnboardingPill(
                  label: '+$stepLabel $_unitW',
                  onTap: () => setShown(shown + step)),
            ),
          ]),
        ]),
      ),
      if (weeks != null) ...[
        _gap(26),
        BldrOnboardingInfoCard(
          icon: TablerIcons.calendar,
          title: l.onb2_target_weeks(weeks),
          subtitle: l.onb2_target_forecast(paceName,
              l.onb2_rate_per_week(_rate(_a.pace).substring(1)), date),
        ),
      ],
    ]);
  }

  // 05 · Rotina & Experiência
  Widget _routine(AppLocalizations l) {
    final levels = [
      (
        OnboardingExperience.beginner,
        l.onb2_level_beginner,
        l.onb2_level_beginner_sub
      ),
      (
        OnboardingExperience.intermediate,
        l.onb2_level_intermediate,
        l.onb2_level_intermediate_sub
      ),
      (
        OnboardingExperience.advanced,
        l.onb2_level_advanced,
        l.onb2_level_advanced_sub
      ),
    ];
    final acts = [
      (
        OnboardingActivity.sedentary,
        TablerIcons.armchair,
        l.onb2_activity_sedentary,
        l.onb2_activity_sedentary_sub
      ),
      (
        OnboardingActivity.light,
        TablerIcons.walk,
        l.onb2_activity_light,
        l.onb2_activity_light_sub
      ),
      (
        OnboardingActivity.active,
        TablerIcons.run,
        l.onb2_activity_active,
        l.onb2_activity_active_sub
      ),
      (
        OnboardingActivity.veryActive,
        TablerIcons.bolt,
        l.onb2_activity_very,
        l.onb2_activity_very_sub
      ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_routine_title, subtitle: l.onb2_routine_subtitle),
      _gap(18),
      BldrOnboardingSectionLabel(l.onb2_level_label),
      _gap(10),
      Row(children: [
        for (var i = 0; i < levels.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: BldrOnboardingTile(
              title: levels[i].$2,
              caption: levels[i].$3,
              titleSize: 13,
              height: 72,
              selected: _a.experience == levels[i].$1,
              onTap: () => setState(() => _a.experience = levels[i].$1),
            ),
          ),
        ],
      ]),
      _gap(18),
      const BldrOnboardingDivider(),
      _gap(18),
      BldrOnboardingSectionLabel(l.onb2_activity_label),
      _gap(10),
      for (final a in acts) ...[
        BldrOnboardingOption(
          icon: a.$2,
          title: a.$3,
          subtitle: a.$4,
          selected: _a.activity == a.$1,
          onTap: () => setState(() => _a.activity = a.$1),
        ),
        _gap(10),
      ],
    ]);
  }

  // 06 · Sua Semana
  Widget _week(AppLocalizations l) {
    final hints = {
      2: l.onb2_days_hint_2,
      3: l.onb2_days_hint_3,
      4: l.onb2_days_hint_4,
      5: l.onb2_days_hint_5,
      6: l.onb2_days_hint_6,
    };
    final durations = [
      (l.onb2_duration_30, l.onb2_duration_30_sub),
      (l.onb2_duration_45, l.onb2_duration_45_sub),
      (l.onb2_duration_60, l.onb2_duration_60_sub),
      (l.onb2_duration_90, l.onb2_duration_90_sub),
    ];
    Widget duration(int i) {
      final selected = _a.duration == OnboardingDuration.all[i];
      final fg =
          selected ? BldrColorsV2.gold : BldrOnboardingColorsV2.textPrimary;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: GestureDetector(
            onTap: () =>
                setState(() => _a.duration = OnboardingDuration.all[i]),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected
                    ? BldrOnboardingColorsV2.selectedBg
                    : BldrOnboardingColorsV2.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: selected
                        ? BldrColorsV2.gold
                        : BldrOnboardingColorsV2.cardBorder),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(TablerIcons.clock, size: 16, color: fg),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(durations[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BldrTextV2.scale(15, FontWeight.w700, fg)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(durations[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BldrTextV2.scale(12, FontWeight.w400,
                            BldrOnboardingColorsV2.textSecondary)),
                  ]),
            ),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_week_title, subtitle: l.onb2_week_subtitle),
      _gap(26),
      BldrOnboardingSectionLabel(l.onb2_days_label),
      _gap(12),
      Row(children: [
        for (var d = 2; d <= 6; d++) ...[
          if (d > 2) const SizedBox(width: 10),
          Expanded(
            child: BldrOnboardingTile(
              title: '$d',
              caption: l.onb2_days_unit,
              titleSize: 24,
              height: 68,
              selected: _a.days == d,
              onTap: () => setState(() => _a.days = d),
            ),
          ),
        ],
      ]),
      _gap(12),
      BldrOnboardingCard(
        radius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          const Icon(TablerIcons.sparkles, size: 15, color: BldrColorsV2.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(hints[_a.days]!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BldrTextV2.scale(
                    12, FontWeight.w400, BldrOnboardingColorsV2.textSecondary)),
          ),
        ]),
      ),
      _gap(26),
      const BldrOnboardingDivider(),
      _gap(26),
      BldrOnboardingSectionLabel(l.onb2_duration_label),
      _gap(12),
      Row(children: [duration(0), const SizedBox(width: 12), duration(1)]),
      _gap(12),
      Row(children: [duration(2), const SizedBox(width: 12), duration(3)]),
    ]);
  }

  // 07 · Local & Equipamentos
  Widget _place(AppLocalizations l) {
    final places = [
      (
        OnboardingEnvironment.gym,
        TablerIcons.building,
        l.onb2_place_gym,
        l.onb2_place_gym_sub
      ),
      (
        OnboardingEnvironment.home,
        TablerIcons.home,
        l.onb2_place_home,
        l.onb2_place_home_sub
      ),
      (
        OnboardingEnvironment.bodyweight,
        TablerIcons.user,
        l.onb2_place_bodyweight,
        l.onb2_place_bodyweight_sub
      ),
    ];
    final eqLabels = [
      l.onb2_eq_dumbbells,
      l.onb2_eq_kettlebell,
      l.onb2_eq_bands,
      l.onb2_eq_pullup,
      l.onb2_eq_bench,
      l.onb2_other,
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_place_title, subtitle: l.onb2_place_subtitle),
      _gap(20),
      for (final p in places) ...[
        BldrOnboardingOption(
          icon: p.$2,
          title: p.$3,
          subtitle: p.$4,
          selected: _a.environment == p.$1,
          onTap: () => setState(() => _a.environment = p.$1),
        ),
        _gap(12),
      ],
      if (_a.environment == OnboardingEnvironment.home) ...[
        _gap(8),
        const BldrOnboardingDivider(),
        _gap(20),
        BldrOnboardingSectionLabel(l.onb2_equipment_label),
        _gap(12),
        _wrap([
          for (var i = 0; i < OnboardingEquipment.all.length; i++)
            BldrOnboardingChip(
              label: eqLabels[i],
              selected: _a.equipment.contains(OnboardingEquipment.all[i]),
              onTap: () => setState(() {
                final e = OnboardingEquipment.all[i];
                if (!_a.equipment.remove(e)) _a.equipment.add(e);
              }),
            ),
        ]),
      ],
    ]);
  }

  // 08 · Esportes & Foco Muscular
  Widget _sports(AppLocalizations l) {
    final sportLabels = [
      l.onb2_sport_weights,
      l.onb2_sport_crossfit,
      l.onb2_sport_running,
      l.onb2_sport_cycling,
      l.onb2_sport_soccer,
      l.onb2_sport_swimming,
      l.onb2_other,
    ];
    final muscleLabels = {
      'chest': l.onb2_muscle_chest,
      'back': l.onb2_muscle_back,
      'shoulders': l.onb2_muscle_shoulders,
      'biceps': l.onb2_muscle_biceps,
      'triceps': l.onb2_muscle_triceps,
      'abs': l.onb2_muscle_abs,
      'quads': l.onb2_muscle_quads,
      'hamstrings': l.onb2_muscle_hamstrings,
      'glutes': l.onb2_muscle_glutes,
      'lower_back': l.onb2_muscle_lower_back,
      'calves': l.onb2_muscle_calves,
      'forearm': l.onb2_muscle_forearm,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_sports_title, subtitle: l.onb2_sports_subtitle),
      _gap(16),
      BldrOnboardingSectionLabel(l.onb2_sports_label),
      _gap(10),
      _wrap([
        for (var i = 0; i < OnboardingSports.all.length; i++)
          BldrOnboardingChip(
            label: sportLabels[i],
            selected: _a.sports.contains(OnboardingSports.all[i]),
            onTap: () => setState(() {
              final s = OnboardingSports.all[i];
              if (!_a.sports.remove(s)) _a.sports.add(s);
            }),
          ),
      ]),
      _gap(16),
      const BldrOnboardingDivider(),
      _gap(16),
      BldrOnboardingSectionLabel(l.onb2_muscle_label),
      _gap(10),
      BldrOnboardingToggleRow(
        key: const ValueKey('onb2-muscle-all'),
        icon: TablerIcons.sparkles,
        label: l.onb2_muscle_all,
        selected: _a.muscleGroups.isEmpty,
        onTap: () => setState(() => _a.muscleGroups = {}),
      ),
      _gap(10),
      Text(l.onb2_muscle_or,
          style: BldrTextV2.scale(
              12, FontWeight.w400, BldrOnboardingColorsV2.textMuted)),
      _gap(10),
      _wrap([
        for (final g in kMuscleGroups.keys)
          BldrOnboardingChip(
            key: ValueKey('onb2-muscle-$g'),
            label: muscleLabels[g]!,
            selected: _a.muscleGroups.contains(g),
            onTap: () => setState(
                () => _a.muscleGroups = toggleMuscleGroup(_a.muscleGroups, g)),
          ),
      ]),
    ]);
  }

  // 09 · Lesões & Adaptação
  Widget _injuries(AppLocalizations l) {
    final regionLabels = [
      l.onb2_injury_shoulder,
      l.onb2_injury_knee,
      l.onb2_injury_lower_back,
      l.onb2_injury_hip,
      l.onb2_injury_elbow,
      l.onb2_injury_ankle,
    ];
    final none = _a.injuries.contains(OnboardingInjury.none) &&
        _a.injuryOther.trim().isEmpty;
    final splits = {
      kDefaultSplitPreference: l.onb2_split_havok,
      'Full Body': l.onb2_split_full,
      'Upper/Lower': l.onb2_split_upper,
      'Push/Pull/Legs': l.onb2_split_ppl,
      'ABCDE': l.onb2_split_abcde,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BldrOnboardingTitle(
          title: l.onb2_injury_title, subtitle: l.onb2_injury_subtitle),
      _gap(18),
      BldrOnboardingOption(
        key: const ValueKey('onb2-injury-none'),
        icon: TablerIcons.shield_check,
        title: l.onb2_injury_none,
        subtitle: l.onb2_injury_none_sub,
        selected: none,
        onTap: () => setState(() {
          _a.injuries = toggleInjury(_a.injuries, OnboardingInjury.none);
          _a.injuryOther = '';
          _otherCtrl.clear();
        }),
      ),
      _gap(18),
      const BldrOnboardingDivider(),
      _gap(18),
      BldrOnboardingSectionLabel(l.onb2_injury_regions),
      _gap(12),
      _wrap([
        for (var i = 0; i < OnboardingInjury.regions.length; i++)
          BldrOnboardingChip(
            key: ValueKey('onb2-injury-$i'),
            label: regionLabels[i],
            selected: _a.injuries.contains(OnboardingInjury.regions[i]),
            onTap: () => setState(() => _a.injuries =
                toggleInjury(_a.injuries, OnboardingInjury.regions[i])),
          ),
      ]),
      _gap(12),
      Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: BldrOnboardingColorsV2.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BldrOnboardingColorsV2.cardBorder),
        ),
        alignment: Alignment.centerLeft,
        child: TextField(
          controller: _otherCtrl,
          maxLength: 120,
          onChanged: (v) => setState(() => _a.injuryOther = v),
          style: BldrTextV2.scale(
              13, FontWeight.w400, BldrOnboardingColorsV2.textPrimary),
          cursorColor: BldrColorsV2.gold,
          decoration: BldrInputDecoration.bare(InputDecoration(
            hintText: l.onb2_injury_other_hint,
            hintStyle: BldrTextV2.scale(
                13, FontWeight.w400, BldrOnboardingColorsV2.textMuted),
            counterText: '',
            isDense: true,
          )),
        ),
      ),
      _gap(18),
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => BldrV2Sheet.show<void>(
            context,
            title: l.onb2_split_label.replaceAll(':', ''),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final e in splits.entries)
                BldrV2SheetOption(
                  icon: _a.split == e.key
                      ? TablerIcons.circle_check
                      : TablerIcons.circle,
                  label: e.value,
                  onTap: () {
                    setState(() => _a.split = e.key);
                    Navigator.of(context).pop();
                  },
                ),
            ]),
          ),
          child: BldrOnboardingCard(
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Flexible(
                child: Text(l.onb2_split_label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrTextV2.scale(12, FontWeight.w400,
                        BldrOnboardingColorsV2.textSecondary)),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(splits[_a.split] ?? _a.split,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrTextV2.scale(
                        12, FontWeight.w600, BldrColorsV2.gold)),
              ),
              const Icon(TablerIcons.chevron_down,
                  size: 16, color: BldrOnboardingColorsV2.textSecondary),
            ]),
          ),
        ),
      ),
    ]);
  }
}

class _GenderTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenderTile(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg =
        selected ? BldrColorsV2.gold : BldrOnboardingColorsV2.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 58,
          decoration: BoxDecoration(
            color: selected
                ? BldrOnboardingColorsV2.selectedBg
                : BldrOnboardingColorsV2.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: selected
                    ? BldrColorsV2.gold
                    : BldrOnboardingColorsV2.cardBorder),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 10),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrTextV2.scale(15, FontWeight.w600, fg)),
            ),
          ]),
        ),
      ),
    );
  }
}
