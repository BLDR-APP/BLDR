import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/features/workout_library/domain/entities/library_filter.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/library_plan_card.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Abre o popover de filtros ancorado ao botão de [anchorContext]
/// (Figma 16:46 "BLDR / Filter Popover — Expanded"). Edição em rascunho:
/// só "Aplicar filtros" devolve o novo filtro; × / toque fora descartam.
Future<LibraryFilter?> showWlibFilterPopover(
  BuildContext anchorContext, {
  required LibraryFilter current,
}) {
  final box = anchorContext.findRenderObject()! as RenderBox;
  final anchor = box.localToGlobal(Offset.zero) & box.size;
  final l = AppLocalizations.of(anchorContext);
  return showGeneralDialog<LibraryFilter>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: l.wlib_close,
    barrierColor: WlibColors.scrim,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => _PopoverLayout(
      anchor: anchor,
      child: WlibFilterPanel(initial: current),
    ),
    transitionBuilder: (ctx, a, _, child) {
      final reduced = MediaQuery.of(ctx).disableAnimations;
      if (reduced) return child;
      final t = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: t,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(t),
          alignment: Alignment.topRight,
          child: child,
        ),
      );
    },
  );
}

/// Posiciona o painel: topo alinhado ao botão, borda direita alinhada à
/// direita do botão de vidro (como no frame), largura 342 limitada à tela.
class _PopoverLayout extends StatelessWidget {
  const _PopoverLayout({required this.anchor, required this.child});
  final Rect anchor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final margin = WlibSizes.pageX(context) - 8;
    final width = (mq.size.width - margin * 2)
        .clamp(0.0, WlibSizes.popoverWidth)
        .toDouble();
    final glassInset = (WlibSizes.glassHit - WlibSizes.glassVisual) / 2;
    final right = (mq.size.width - anchor.right + glassInset - 2)
        .clamp(margin, double.infinity)
        .toDouble();
    final top = anchor.top + glassInset - 1;
    final maxHeight = mq.size.height - top - mq.padding.bottom - 12;
    return Stack(children: [
      Positioned(
        top: top,
        right: right,
        width: width,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: child,
        ),
      ),
    ]);
  }
}

/// Conteúdo do popover (público para testes e renders).
class WlibFilterPanel extends StatefulWidget {
  const WlibFilterPanel({super.key, required this.initial, this.onApply});
  final LibraryFilter initial;

  /// Se null, devolve o filtro via `Navigator.pop`.
  final ValueChanged<LibraryFilter>? onApply;

  @override
  State<WlibFilterPanel> createState() => _WlibFilterPanelState();
}

class _WlibFilterPanelState extends State<WlibFilterPanel> {
  late LibraryFilter _draft = widget.initial;

  Set<T> _toggle<T>(Set<T> s, T v) =>
      s.contains(v) ? ({...s}..remove(v)) : {...s, v};

  void _apply() {
    if (widget.onApply != null) {
      widget.onApply!(_draft);
    } else {
      Navigator.of(context).pop(_draft);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sectionStyle = BldrTextV2.scale(
        BldrTextV2.s12, FontWeight.w600, WlibColors.popoverText);
    return Material(
      color: WlibColors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WlibSizes.popoverRadius),
        side: const BorderSide(color: WlibColors.popoverBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(l.wlib_filter_title,
                            style: BldrTextV2.scale(BldrTextV2.s17,
                                FontWeight.w600, WlibColors.popoverText)),
                      ),
                      const SizedBox(height: 4),
                      Text(l.wlib_filter_subtitle,
                          style: BldrTextV2.scale(BldrTextV2.s11,
                              FontWeight.w400, WlibColors.popoverMuted)),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: l.wlib_close,
                  child: InkResponse(
                    radius: 22,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox.square(
                      dimension: 44,
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Icon(TablerIcons.x,
                            size: 20, color: WlibColors.popoverMuted),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const _Rule(),
            const SizedBox(height: 14),
            Text(l.wlib_filter_days, style: sectionStyle),
            const SizedBox(height: 10),
            Wrap(spacing: 7, runSpacing: 7, children: [
              for (final d in const [2, 3, 4, 5, 6])
                _Chip(
                  label: '$d',
                  width: WlibSizes.dayChipWidth,
                  selected: _draft.days.contains(d),
                  onTap: () => setState(() =>
                      _draft = _draft.copyWith(days: _toggle(_draft.days, d))),
                ),
            ]),
            const SizedBox(height: 14),
            Text(l.wlib_filter_goal, style: sectionStyle),
            const SizedBox(height: 10),
            Wrap(spacing: 7, runSpacing: 7, children: [
              for (final g in LibraryGoal.values)
                _Chip(
                  label: WlibLabels.goal(l, g),
                  selected: _draft.goals.contains(g),
                  onTap: () => setState(() => _draft =
                      _draft.copyWith(goals: _toggle(_draft.goals, g))),
                ),
            ]),
            const SizedBox(height: 14),
            Text(l.wlib_filter_level, style: sectionStyle),
            const SizedBox(height: 10),
            Wrap(spacing: 7, runSpacing: 7, children: [
              for (final v in LibraryLevel.values)
                _Chip(
                  label: WlibLabels.level(l, v),
                  selected: _draft.levels.contains(v),
                  onTap: () => setState(() => _draft =
                      _draft.copyWith(levels: _toggle(_draft.levels, v))),
                ),
            ]),
            const SizedBox(height: 14),
            Text(l.wlib_filter_equipment, style: sectionStyle),
            const SizedBox(height: 10),
            for (final e in EquipmentFilter.values)
              _Radio(
                label: switch (e) {
                  EquipmentFilter.all => l.wlib_equipment_all,
                  EquipmentFilter.fullGym => l.wlib_equipment_gym,
                  EquipmentFilter.homeLimited => l.wlib_equipment_home,
                },
                selected: _draft.equipment == e,
                onTap: () =>
                    setState(() => _draft = _draft.copyWith(equipment: e)),
              ),
            const SizedBox(height: 10),
            const _Rule(),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                flex: 100,
                child: _Action(
                  label: l.wlib_filter_clear,
                  border: WlibColors.clearBorder,
                  color: WlibColors.popoverText,
                  weight: FontWeight.w500,
                  onTap: () => setState(() => _draft = LibraryFilter.none),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                flex: 199,
                child: _Action(
                  label: l.wlib_filter_apply,
                  border: WlibColors.gold,
                  color: WlibColors.gold,
                  weight: FontWeight.w600,
                  onTap: _apply,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();
  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 1,
        width: double.infinity,
        child: ColoredBox(color: WlibColors.popoverRule),
      );
}

/// Chip local (Figma 16:56). `BldrFilterChipV2` tem outro visual
/// (preenchimento e raio), por isso a variante fica na feature.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.width,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final color = selected ? WlibColors.gold : WlibColors.chipText;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WlibSizes.chipRadius),
        child: Container(
          constraints: BoxConstraints(
              minHeight: WlibSizes.chipHeight, minWidth: width ?? 0),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(WlibSizes.chipRadius),
            border: Border.all(
                color: selected ? WlibColors.gold : WlibColors.chipBorder),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(label,
                textAlign: TextAlign.center,
                style:
                    BldrTextV2.scale(BldrTextV2.s11, FontWeight.w500, color)),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Container(
              width: WlibSizes.radio,
              height: WlibSizes.radio,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? WlibColors.gold : null,
                border: selected
                    ? null
                    : Border.all(color: WlibColors.chipBorder, width: 1.2),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(label,
                  style: BldrTextV2.scale(
                      BldrTextV2.s11,
                      FontWeight.w400,
                      selected
                          ? WlibColors.popoverText
                          : WlibColors.popoverMuted)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.border,
    required this.color,
    required this.weight,
    required this.onTap,
  });

  final String label;
  final Color border;
  final Color color;
  final FontWeight weight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(WlibSizes.popoverRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: WlibSizes.actionHeight),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(WlibSizes.popoverRadius),
            border: Border.all(color: border),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: BldrTextV2.scale(BldrTextV2.s12, weight, color)),
        ),
      ),
    );
  }
}
