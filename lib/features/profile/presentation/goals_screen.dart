import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/nutrition/domain/entities/user_goals.dart';
import 'package:bldr_fitness/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';

/// Metas (Figma 158:132 / 133 / 134). Só visual + edição por sheet: o
/// carregamento, os valores salvos (peso alvo, ritmo Leve/Moderado/Agressivo,
/// calorias, macros, `customCalories`), a tolerância de 50 kcal e os use
/// cases `GetUserGoals`/`SaveUserGoals` são os mesmos da tela anterior.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

/// Regras preservadas da tela anterior (testáveis sem widget).
class GoalsMath {
  static const toleranceKcal = 50;
  static int macroCalories(int p, int c, int f) => p * 4 + c * 4 + f * 9;
  static bool macrosValid(int p, int c, int f, int cal) =>
      macroCalories(p, c, f) <= cal + toleranceKcal;
  static double percent(int grams, int calPerGram, int cal) =>
      cal == 0 ? 0 : (grams * calPerGram) / cal;
}

class _GoalsScreenState extends State<GoalsScreen> {
  static const _paces = ['Leve', 'Moderado', 'Agressivo'];

  bool _loading = true;
  bool _saving = false;
  String? _error;
  bool _dirty = false;

  double? _currentWeight;
  double? _targetWeight;
  String _pace = 'Moderado';
  bool _customCalories = false;
  int _calculatedCalories = 0;
  int _cal = 0;
  int _prot = 0;
  int _carb = 0;
  int _fat = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = getIt<GetCurrentUser>()()?.id;
    if (uid == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await getIt<GetUserGoals>()(uid);
    if (!mounted) return;
    result.fold(
      onFailure: (f) => setState(() {
        _error = f.message;
        _loading = false;
      }),
      onSuccess: (goals) => setState(() {
        _loading = false;
        _dirty = false;
        _currentWeight = goals.currentWeightKg;
        _targetWeight = goals.targetWeightKg;
        _pace = goals.goalPace;
        _customCalories = goals.customCalories;
        _calculatedCalories = goals.calories;
        _cal = goals.calories;
        _prot = goals.protein;
        _carb = goals.carbs;
        _fat = goals.fat;
      }),
    );
  }

  bool get _macrosValid => GoalsMath.macrosValid(_prot, _carb, _fat, _cal);

  void _edit(VoidCallback change) => setState(() {
        change();
        _dirty = true;
      });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_macrosValid) {
      context.toast.warning(l10n.goals_macros_exceed);
      return;
    }
    final uid = getIt<GetCurrentUser>()()?.id;
    if (uid == null) return;
    setState(() => _saving = true);
    final goals = UserGoals(
      calories: _cal,
      protein: _prot,
      carbs: _carb,
      fat: _fat,
      targetWeightKg: _targetWeight,
      goalPace: _pace,
      customCalories: _customCalories,
    );
    final result = await getIt<SaveUserGoals>()(uid, goals);
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      onFailure: (f) => context.toast.error(f.message),
      onSuccess: (_) {
        setState(() => _dirty = false);
        context.toast.success(l10n.nutri2_toast_targets_updated);
      },
    );
  }

  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final discard = await BldrV2ConfirmDialog.show(
      context,
      title: l10n.pv2_goals_discard_title,
      message: l10n.pv2_goals_discard_msg,
      confirmLabel: l10n.pv2_goals_discard,
      cancelLabel: l10n.pv2_goals_keep,
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  String _locale(BuildContext c) => Localizations.localeOf(c).toLanguageTag();
  String _kg(double v) =>
      '${NumberFormat('0.0', _locale(context)).format(v)} kg';
  String _kcal(int v) =>
      '${NumberFormat.decimalPattern(_locale(context)).format(v)} kcal';

  String _paceLabel(AppLocalizations l10n, String p) => switch (p) {
        'Leve' => l10n.pv2_goals_pace_light,
        'Agressivo' => l10n.pv2_goals_pace_aggressive,
        _ => l10n.pv2_goals_pace_moderate,
      };

  Future<void> _editTarget() async {
    final l10n = AppLocalizations.of(context);
    final r = await _GoalValueSheet.show(
      context,
      title: l10n.pv2_goals_edit_target_title,
      subtitle: l10n.pv2_goals_edit_target_sub,
      label: l10n.pv2_goals_edit_target_label,
      help: l10n.pv2_goals_edit_target_help,
      suffix: 'kg',
      decimal: true,
      initial: _targetWeight == null
          ? ''
          : NumberFormat('0.0', _locale(context)).format(_targetWeight),
    );
    if (r is _Value) _edit(() => _targetWeight = r.value);
  }

  Future<void> _editCalories() async {
    final l10n = AppLocalizations.of(context);
    final r = await _GoalValueSheet.show(
      context,
      title: l10n.pv2_goals_edit_cal_title,
      subtitle: _customCalories
          ? l10n.pv2_goals_edit_cal_sub_custom
          : l10n.pv2_goals_edit_cal_sub,
      label: l10n.pv2_goals_edit_cal_label,
      help: l10n.pv2_goals_edit_cal_help,
      suffix: 'kcal',
      initial: '$_cal',
      secondaryLabel: _customCalories ? l10n.pv2_goals_use_havok : null,
    );
    if (r is _Value) {
      _edit(() {
        _customCalories = true;
        _cal = r.value.round();
      });
    } else if (r is _UseRecommendation) {
      // Mesmo efeito do antigo "Usar calculado".
      _edit(() {
        _customCalories = false;
        _cal = _calculatedCalories;
      });
    }
  }

  Future<void> _editMacro(String name, int current, void Function(int) set) async {
    final l10n = AppLocalizations.of(context);
    final r = await _GoalValueSheet.show(
      context,
      title: l10n.pv2_goals_edit_macro_title(name.toLowerCase()),
      subtitle: l10n.pv2_goals_edit_macro_sub,
      label: l10n.pv2_goals_edit_macro_label,
      suffix: 'g',
      initial: '$current',
    );
    if (r is _Value) _edit(() => set(r.value.round()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: BldrBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: _error != null
                ? _errorState(l10n)
                : BldrRedacted(
                    loading: _loading,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(34, 0, 34, 48),
                      children: _content(l10n),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _errorState(AppLocalizations l10n) => Column(
        children: [
          _header(l10n),
          const Spacer(),
          Text(_error!,
              textAlign: TextAlign.center, style: BldrProfileTextV2.empty),
          TextButton(
            onPressed: _load,
            child: Text(l10n.common_retry, style: BldrProfileTextV2.link),
          ),
          const Spacer(),
        ],
      );

  Widget _header(AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.only(left: 0, right: 0),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              Semantics(
                button: true,
                label: MaterialLocalizations.of(context).backButtonTooltip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: const SizedBox(
                    width: 38,
                    height: 44,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(TablerIcons.chevron_left,
                          size: 22, color: BldrColorsV2.gold),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(l10n.goals_screen_title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrProfileTextV2.title),
              ),
              if (_saving)
                const SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: BldrColorsV2.gold),
                    ),
                  ),
                )
              else
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _loading ? null : _save,
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      child: Center(
                        child: Text(l10n.goals_save_btn,
                            style: BldrProfileTextV2.goalsSave),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  List<Widget> _content(AppLocalizations l10n) {
    final valid = _macrosValid;
    return [
      _header(l10n),
      Padding(
        padding: const EdgeInsets.only(left: 38),
        child: Text(l10n.pv2_goals_subtitle,
            style: BldrProfileTextV2.settingsSub),
      ),
      const SizedBox(height: 28),
      _section(l10n.goals_section_weight),
      _row(
        title: l10n.goals_current_weight_label,
        subtitle: l10n.pv2_goals_current_sub,
        value: _currentWeight != null ? _kg(_currentWeight!) : '—',
        muted: true,
      ),
      const _GoalsDivider(),
      _row(
        title: l10n.goals_target_weight_label,
        subtitle: l10n.pv2_goals_target_sub,
        value: _targetWeight != null ? _kg(_targetWeight!) : '—',
        onTap: _editTarget,
      ),
      const SizedBox(height: 20),
      _section(l10n.goals_pace_title.toUpperCase()),
      Text(l10n.goals_pace_subtitle, style: BldrProfileTextV2.settingsSub),
      const SizedBox(height: 16),
      Row(
        children: [
          for (var i = 0; i < _paces.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _PaceChip(
                label: _paceLabel(l10n, _paces[i]),
                selected: _paces[i] == _pace,
                onTap: () => _edit(() => _pace = _paces[i]),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 40),
      _section(l10n.goals_section_nutrition),
      _row(
        title: l10n.goals_calorie_goal_label,
        subtitle: _customCalories
            ? l10n.pv2_goals_custom_sub
            : l10n.goals_calorie_calculated,
        value: _kcal(_cal),
        onTap: _editCalories,
      ),
      const _GoalsDivider(),
      Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(l10n.goals_macros_title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrProfileTextV2.goalsRowTitle),
            ),
            Text(
              '${NumberFormat.decimalPattern(_locale(context)).format(GoalsMath.macroCalories(_prot, _carb, _fat))}'
              ' / ${_kcal(_cal)}',
              style: valid
                  ? BldrProfileTextV2.settingsSub
                  : BldrProfileTextV2.settingsSub
                      .copyWith(color: BldrProfileColorsV2.danger),
            ),
          ],
        ),
      ),
      if (!valid)
        Text(l10n.goals_macros_exceed,
            style: BldrProfileTextV2.settingsSub
                .copyWith(color: BldrProfileColorsV2.danger)),
      _macroRow(l10n.goals_macro_protein, _prot, 4, (v) => _prot = v),
      const _GoalsDivider(),
      _macroRow(l10n.goals_macro_carbs, _carb, 4, (v) => _carb = v),
      const _GoalsDivider(),
      _macroRow(l10n.goals_macro_fat, _fat, 9, (v) => _fat = v),
      const SizedBox(height: 40),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: BldrProfileColorsV2.goalsNoteBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BldrProfileColorsV2.goalsNoteBorder),
        ),
        child: Text(l10n.goals_footer_note,
            textAlign: TextAlign.center, style: BldrProfileTextV2.settingsSub),
      ),
    ];
  }

  Widget _macroRow(String name, int grams, int calPerGram, void Function(int) set) {
    final l10n = AppLocalizations.of(context);
    final pct = GoalsMath.percent(grams, calPerGram, _cal);
    return _row(
      title: name,
      subtitle: l10n.goals_macro_pct_calories((pct * 100).toStringAsFixed(0)),
      value: '$grams g',
      small: true,
      onTap: () => _editMacro(name, grams, set),
    );
  }

  Widget _section(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label.toUpperCase(), style: BldrProfileTextV2.goalsSection),
      );

  Widget _row({
    required String title,
    required String subtitle,
    required String value,
    VoidCallback? onTap,
    bool muted = false,
    bool small = false,
  }) {
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: small
                              ? BldrProfileTextV2.goalsMacroTitle
                              : BldrProfileTextV2.goalsRowTitle),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrProfileTextV2.goalsRowSub),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(value,
                    style: muted
                        ? BldrProfileTextV2.goalsValueMuted
                        : BldrProfileTextV2.goalsValue),
                SizedBox(
                  width: 28,
                  child: onTap == null
                      ? null
                      : const Align(
                          alignment: Alignment.centerRight,
                          child: Icon(TablerIcons.chevron_right,
                              size: 16, color: BldrProfileColorsV2.muted),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalsDivider extends StatelessWidget {
  const _GoalsDivider();
  @override
  Widget build(BuildContext context) => const BldrOfficialDivider(height: 1);
}

class _PaceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PaceChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 44),
          height: 42,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: BldrProfileColorsV2.statBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? BldrColorsV2.gold
                  : BldrProfileColorsV2.fieldBorder,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label,
                style: selected
                    ? BldrProfileTextV2.goalsChipOn
                    : BldrProfileTextV2.goalsChip),
          ),
        ),
      ),
    );
  }
}

sealed class _SheetResult {}

class _Value extends _SheetResult {
  final double value;
  _Value(this.value);
}

class _UseRecommendation extends _SheetResult {}

class _GoalValueSheet extends StatefulWidget {
  final String label;
  final String? help;
  final String suffix;
  final bool decimal;
  final String initial;
  final String? secondaryLabel;

  const _GoalValueSheet({
    required this.label,
    this.help,
    required this.suffix,
    this.decimal = false,
    required this.initial,
    this.secondaryLabel,
  });

  static Future<_SheetResult?> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String label,
    String? help,
    required String suffix,
    bool decimal = false,
    required String initial,
    String? secondaryLabel,
  }) =>
      BldrV2Sheet.show<_SheetResult>(
        context,
        title: title,
        subtitle: subtitle,
        child: _GoalValueSheet(
          label: label,
          help: help,
          suffix: suffix,
          decimal: decimal,
          initial: initial,
          secondaryLabel: secondaryLabel,
        ),
      );

  @override
  State<_GoalValueSheet> createState() => _GoalValueSheetState();
}

class _GoalValueSheetState extends State<_GoalValueSheet> {
  late final _ctrl = TextEditingController(text: widget.initial);
  // Foco na moldura externa (única camada de decoração do campo).
  late final _focus = FocusNode()..addListener(_onFocus);

  void _onFocus() {
    if (mounted) setState(() {});
  }
  String? _error;

  @override
  void dispose() {
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final raw = _ctrl.text.trim().replaceAll(' ', '');
    // Aceita "85,5" e "85.5"; em inteiros ignora separador de milhar.
    final normalized = widget.decimal
        ? raw.replaceAll(',', '.')
        : raw.replaceAll(RegExp(r'[.,]'), '');
    final v = double.tryParse(normalized);
    if (v == null || v <= 0 || v > 20000) {
      setState(() => _error = AppLocalizations.of(context).pv2_goals_invalid);
      return;
    }
    Navigator.of(context).pop(_Value(v));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: BldrProfileTextV2.goalsFieldLabel),
        const SizedBox(height: 12),
        Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: BldrProfileColorsV2.fieldBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: _error != null
                    ? BldrProfileColorsV2.danger
                    : _focus.hasFocus
                        ? BldrColorsV2.goldBright
                        : BldrProfileColorsV2.fieldBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  autofocus: true,
                  keyboardType: TextInputType.numberWithOptions(
                      decimal: widget.decimal),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    LengthLimitingTextInputFormatter(8),
                  ],
                  style: BldrProfileTextV2.goalsFieldValue,
                  cursorColor: BldrColorsV2.gold,
                  decoration: BldrInputDecoration.bare(const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  )),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  onSubmitted: (_) => _submit(),
                ),
              ),
              Text(widget.suffix, style: BldrProfileTextV2.goalsRowSub),
            ],
          ),
        ),
        if (_error != null || widget.help != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              _error ?? widget.help!,
              style: _error != null
                  ? BldrProfileTextV2.goalsRowSub
                      .copyWith(color: BldrProfileColorsV2.danger)
                  : BldrProfileTextV2.goalsRowSub,
            ),
          ),
        const SizedBox(height: 40),
        BldrOutlineCta(
          label: l10n.pv2_goals_update,
          icon: null,
          onPressed: _submit,
        ),
        if (widget.secondaryLabel != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop(_UseRecommendation()),
            child: Text(widget.secondaryLabel!,
                style: BldrProfileTextV2.goalsSave.copyWith(fontSize: 12)),
          ),
      ],
    );
  }
}
