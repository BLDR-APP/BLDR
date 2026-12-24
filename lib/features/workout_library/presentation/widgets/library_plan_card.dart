import 'package:flutter/material.dart';

import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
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

/// Card de ficha (Figma 13:326). Tipografia mínima 11 (escala v2); a
/// hierarquia vem de peso, cor e caixa, como no mockup.
class LibraryPlanCard extends StatelessWidget {
  const LibraryPlanCard({super.key, required this.plan, this.onTap});

  final LibraryPlan plan;
  final VoidCallback? onTap;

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
              const Positioned(top: -2, right: 2, child: _Logo()),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    WlibSizes.cardPadX, 7, WlibSizes.cardPadX, 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: WlibSizes.logo),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              WlibLabels.goal(l, plan.goal).toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BldrTextV2.scale(
                                  BldrTextV2.s11, FontWeight.w700,
                                  WlibColors.gold,
                                  letterSpacing: 0.4),
                            ),
                          ),
                          if (plan.isDevFixture) ...[
                            const SizedBox(width: 6),
                            _DevBadge(label: l.wlib_dev_badge),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: WlibSizes.logo),
                      child: Text(
                        plan.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        // Figma 10 → 11 (mínimo); hierarquia por peso e cor.
                        style: BldrTextV2.scale(BldrTextV2.s11,
                            FontWeight.w700, BldrColorsV2.textWhite),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Padding(
                      padding: const EdgeInsets.only(right: WlibSizes.logo),
                      child: Text(
                        plan.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BldrTextV2.scale(BldrTextV2.s11,
                                FontWeight.w400, WlibColors.textMuted)
                            .copyWith(height: 1.15),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Divider(
                        height: 1, thickness: 0.5, color: WlibColors.divider),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            info,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BldrTextV2.scale(BldrTextV2.s11,
                                FontWeight.w400, WlibColors.gold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SplitDots(keys: plan.sessionKeys),
                      ],
                    ),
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

/// Pontos A–G das sessões (Figma 13:327). Decorativos para leitores de tela:
/// a contagem já está no detalhe.
class SplitDots extends StatelessWidget {
  const SplitDots({super.key, required this.keys});
  final List<String> keys;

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
                border: Border.all(color: WlibColors.dotRing, width: 0.6),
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

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
        child: Image(
          image: AssetImage('assets/images/BLDR_CLEAN_BGLESS.png'),
          width: WlibSizes.logo,
          height: WlibSizes.logo,
          fit: BoxFit.contain,
        ),
      );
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
