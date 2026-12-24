import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_logo_mark.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_divider.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Textos derivados da ficha (nada fixo: tudo vem do domínio).
abstract final class WlibLabels {
  static String goal(AppLocalizations l, LibraryGoal g) => switch (g) {
        LibraryGoal.hypertrophy => l.wlib_goal_hypertrophy,
        LibraryGoal.strength => l.wlib_goal_strength,
        LibraryGoal.conditioning => l.wlib_goal_conditioning,
      };

  static String level(AppLocalizations l, LibraryLevel v) => switch (v) {
        LibraryLevel.beginner => l.wlib_level_beginner,
        LibraryLevel.intermediate => l.wlib_level_intermediate,
        LibraryLevel.advanced => l.wlib_level_advanced,
      };

  /// "3 dias na semana" ou, para rotativas, "Ciclo de 9 dias" (P-U5).
  static String schedule(AppLocalizations l, SchedulePattern p) => switch (p) {
        WeeklyPattern(:final daysPerWeek) => l.wlib_days_per_week(daysPerWeek),
        RotatingPattern(:final cycleLengthDays) =>
          l.wlib_cycle_days(cycleLengthDays),
      };

  static String info(AppLocalizations l, LibraryPlan p) => [
        schedule(l, p.pattern),
        level(l, p.level),
        if (p.splitLabel != null) l.wlib_split(p.splitLabel!),
        l.wlib_minutes(p.estimatedMinutes),
      ].join(' • ');
}

/// Card de ficha (Figma 13:326). Mínimo 11 (escala v2); a hierarquia do
/// mockup vem de cor, peso, caixa, opacidade e espaçamento:
/// objetivo (ouro, caixa alta, espaçado, 600) → nome (branco, 700) →
/// descrição (cinza #9A9BA0, 400) → metadados (ouro, 500).
class LibraryPlanCard extends StatelessWidget {
  const LibraryPlanCard(
      {super.key, required this.plan, this.onTap, this.added = false});

  final LibraryPlan plan;
  final VoidCallback? onTap;

  /// Já importada nesta sessão (estado só da Biblioteca; B6).
  final bool added;

  static const _textRight = WlibSizes.logoBox - 8;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final info = WlibLabels.info(l, plan);
    return Semantics(
      button: true,
      hint: l.wlib_card_open_hint,
      child: Material(
        color: WlibColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WlibSizes.cardRadius),
          side: const BorderSide(color: WlibColors.gold),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              const Positioned(
                top: WlibSizes.logoTop,
                right: WlibSizes.logoRight,
                child: ExcludeSemantics(
                    child: BldrLogoMark(height: WlibSizes.logoMark)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    WlibSizes.cardPadX, 7, WlibSizes.cardPadX, 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: _textRight),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              WlibLabels.goal(l, plan.goal).toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BldrTextV2.scale(BldrTextV2.s11,
                                      FontWeight.w600, WlibColors.gold,
                                      letterSpacing: 0.9)
                                  .copyWith(
                                      color: WlibColors.gold
                                          .withValues(alpha: 0.8)),
                            ),
                          ),
                          if (plan.isDevFixture) ...[
                            const SizedBox(width: 6),
                            _DevBadge(label: l.wlib_dev_badge),
                          ],
                          if (added) ...[
                            const SizedBox(width: 6),
                            _AddedBadge(label: l.wlib_added_badge),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 1),
                    Padding(
                      padding: const EdgeInsets.only(right: _textRight),
                      child: Text(
                        plan.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        // Figma 10 → 11 (mínimo).
                        style: BldrTextV2.scale(BldrTextV2.s11, FontWeight.w700,
                            BldrColorsV2.textWhite,
                            letterSpacing: 0.1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(right: _textRight),
                      child: Text(
                        plan.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400,
                                WlibColors.textMuted)
                            .copyWith(height: 1.15),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const WlibDivider(),
                    const SizedBox(height: 5),
                    _InfoRow(info: info, keys: plan.sessionKeys),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Metadados + pontos. Se não couberem numa linha (5–7 sessões, 320 px,
/// textScaler alto), os pontos descem para uma linha própria alinhada à
/// direita — os metadados nunca são truncados por causa dos pontos.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.info, required this.keys});
  final String info;
  final List<String> keys;

  @override
  Widget build(BuildContext context) {
    final style =
        BldrTextV2.scale(BldrTextV2.s11, FontWeight.w500, WlibColors.gold);
    return LayoutBuilder(builder: (context, c) {
      final tp = TextPainter(
        text: TextSpan(text: info, style: style),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final dotsW = SplitDots.widthFor(keys.length);
      // Folga de 6 px: arredondamento de glifos não pode gerar reticências.
      final fits = tp.width.ceilToDouble() + 8 + dotsW + 6 <= c.maxWidth;
      final text = Text(info,
          maxLines: fits ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: style);
      if (fits) {
        return Row(children: [
          Expanded(child: text),
          const SizedBox(width: 8),
          SplitDots(keys: keys),
        ]);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerRight, child: SplitDots(keys: keys)),
        ],
      );
    });
  }
}

/// Pontos A–G das sessões (Figma 13:327). Decorativos para leitores de tela:
/// a contagem já está no detalhe.
class SplitDots extends StatelessWidget {
  const SplitDots({super.key, required this.keys});
  final List<String> keys;

  static double widthFor(int n) =>
      n == 0 ? 0 : n * WlibSizes.dot + (n - 1) * WlibSizes.dotGap;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) const SizedBox(width: WlibSizes.dotGap),
            Container(
              width: WlibSizes.dot,
              height: WlibSizes.dot,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: WlibColors.dotRing, width: 0.75),
              ),
              child: Text(
                keys[i],
                textScaler: TextScaler.noScaling,
                style: BldrTextV2.scale(
                        BldrTextV2.s11, FontWeight.w700, WlibColors.gold)
                    .copyWith(height: 1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DevBadge extends StatelessWidget {
  const _DevBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: WlibColors.devBadgeBg,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: BldrTextV2.scale(
              BldrTextV2.s11, FontWeight.w700, WlibColors.gold),
        ),
      );
}

class _AddedBadge extends StatelessWidget {
  const _AddedBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: WlibColors.gold, width: 0.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(TablerIcons.check, size: 11, color: WlibColors.gold),
          const SizedBox(width: 2),
          Text(label,
              style: BldrTextV2.scale(
                  BldrTextV2.s11, FontWeight.w700, WlibColors.gold)),
        ]),
      );
}
