import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_logo_mark.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/library_plan_card.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_exercise_labels.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_exercise_row.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_glass_button.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Detalhe da ficha (Figma 31:251 / 27:251).
///
/// Cabeçalho FIXO (sem colapso): o conteúdo rola por baixo dele, como o
/// recorte de fundo 30:50 do frame 27:251. O botão "Adicionar a Meus
/// Treinos" aparece após [WlibSizes.addButtonThreshold] de rolagem e fica.
class PlanDetailScreen extends StatefulWidget {
  const PlanDetailScreen({
    super.key,
    required this.plan,
    this.headerExtras,
    this.belowHowTo,
    this.addButton,
    this.edition,
  });

  final LibraryPlan plan;

  /// Edição exibida (P-U1). Null = edição padrão.
  final PlanEdition? edition;

  /// Itens extras na 2ª linha de metadados (P-U1).
  final List<InlineSpan> Function(BuildContext context)? headerExtras;

  /// Conteúdo logo abaixo do "Como usar" (P-U2).
  final Widget? belowHowTo;

  /// Botão flutuante (B6). Null = botão padrão sem ação.
  final Widget? addButton;

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  bool _showAdd = false;

  /// Mostra após o limiar; em fichas curtas (rolagem máxima abaixo do
  /// limiar) mostra de imediato, senão o botão nunca apareceria.
  bool _onScroll(Notification n) {
    final m = switch (n) {
      ScrollNotification(:final metrics) => metrics,
      ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    if (_showAdd || m == null || m.axis != Axis.vertical) return false;
    if (m.pixels > WlibSizes.addButtonThreshold ||
        m.maxScrollExtent <= WlibSizes.addButtonThreshold) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_showAdd) setState(() => _showAdd = true);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = widget.plan;
    final edition = widget.edition ?? plan.defaultEdition;
    final sessions = edition?.sessions ?? const <LibrarySession>[];
    final mq = MediaQuery.of(context);
    final padX = WlibSizes.detailPageX *
        (mq.size.width >= 440 ? 1 : mq.size.width / 440);
    final reduced = mq.disableAnimations;

    return Scaffold(
      backgroundColor: BldrColorsV2.bg,
      body: BldrBackground(
        child: Stack(
          children: [
            Column(
              children: [
                _DetailHeader(plan: plan, extras: widget.headerExtras),
                Expanded(
                  child: NotificationListener<Notification>(
                    onNotification: _onScroll,
                    child: CustomScrollView(
                      key: PageStorageKey('workout_library/detail/${plan.id}'),
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding:
                              EdgeInsets.fromLTRB(padX - 20, 4, padX - 20, 0),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              plan.description,
                              textAlign: TextAlign.center,
                              style: BldrTextV2.scale(BldrTextV2.s13,
                                  FontWeight.w400, WlibColors.textMuted),
                            ),
                          ),
                        ),
                        if (edition?.howToUse != null)
                          SliverPadding(
                            padding:
                                EdgeInsets.fromLTRB(padX + 7, 14, padX + 7, 0),
                            sliver: SliverToBoxAdapter(
                                child: _HowToCard(text: edition!.howToUse!)),
                          ),
                        if (widget.belowHowTo != null)
                          SliverPadding(
                            padding:
                                EdgeInsets.fromLTRB(padX + 7, 6, padX + 7, 0),
                            sliver:
                                SliverToBoxAdapter(child: widget.belowHowTo),
                          ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(padX, 16, padX,
                              WlibSizes.addButtonH + mq.padding.bottom + 40),
                          sliver: SliverList.separated(
                            itemCount: sessions.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 15),
                            itemBuilder: (_, i) =>
                                WlibSessionCard(session: sessions[i]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: mq.padding.bottom + 16,
              child: IgnorePointer(
                ignoring: !_showAdd,
                child: AnimatedSlide(
                  offset: _showAdd ? Offset.zero : const Offset(0, 0.4),
                  duration: reduced
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _showAdd ? 1 : 0,
                    duration: reduced
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    child: Center(
                      child: widget.addButton ??
                          WlibAddButton(label: l.wlib_add_to_my_workouts),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.plan, this.extras});
  final LibraryPlan plan;
  final List<InlineSpan> Function(BuildContext context)? extras;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final padX = WlibSizes.pageX(context) -
        (WlibSizes.glassHit - WlibSizes.glassVisual) / 2;
    final meta =
        BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400, WlibColors.gold);
    final equipment = switch (plan.equipment) {
      LibraryEquipment.gym => l.wlib_equipment_label_gym,
      LibraryEquipment.bodyweight => l.wlib_equipment_label_bodyweight,
      LibraryEquipment.dumbbells => l.wlib_equipment_label_dumbbells,
      LibraryEquipment.bands => l.wlib_equipment_label_bands,
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(padX, mq.padding.top + 8, padX, 10),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: WlibSizes.glassHit),
            child: Row(
              children: [
                WlibGlassButton(
                  icon: TablerIcons.chevron_left,
                  semanticLabel: l.wlib_back,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      plan.title.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BldrTextV2.scale(
                          BldrTextV2.s13, FontWeight.w600, WlibColors.gold),
                    ),
                  ),
                ),
                const SizedBox(
                  width: WlibSizes.glassHit,
                  child: Center(
                    child: ExcludeSemantics(
                        child: BldrLogoMark(height: WlibSizes.headerLogo)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(WlibLabels.info(l, plan),
              textAlign: TextAlign.center, style: meta),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '$equipment • ${WlibLabels.goal(l, plan.goal)}'),
              ...?extras?.call(context),
            ]),
            textAlign: TextAlign.center,
            style: meta,
          ),
        ],
      ),
    );
  }
}

class _HowToCard extends StatelessWidget {
  const _HowToCard({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
      decoration: BoxDecoration(
        color: WlibColors.cardBg,
        borderRadius: BorderRadius.circular(WlibSizes.howToRadius),
        border: Border.all(color: WlibColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(l.wlib_how_to_use.toUpperCase(),
                style: BldrTextV2.scale(
                    BldrTextV2.s11, FontWeight.w500, WlibColors.gold,
                    letterSpacing: 0.4)),
          ),
          const SizedBox(height: 3),
          Text(text,
              style: BldrTextV2.scale(
                      BldrTextV2.s11, FontWeight.w400, WlibColors.textMuted)
                  .copyWith(height: 1.25)),
        ],
      ),
    );
  }
}

/// Card de sessão (Figma 27:82).
class WlibSessionCard extends StatelessWidget {
  const WlibSessionCard({super.key, required this.session});
  final LibrarySession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final meta = [
      l.wlib_exercise_count(session.exercises.length),
      ...wlibGroupLabels(l, session.muscles),
    ].join(' • ');
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
      decoration: BoxDecoration(
        color: WlibColors.cardBg,
        borderRadius: BorderRadius.circular(WlibSizes.sessionRadius),
        border: Border.all(color: WlibColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: WlibSizes.sessionLetter,
                height: WlibSizes.sessionLetter,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: WlibColors.gold, width: 0.5),
                ),
                child: Text(session.key,
                    textScaler: TextScaler.noScaling,
                    style: BldrTextV2.scale(
                        BldrTextV2.s15, FontWeight.w400, WlibColors.gold)),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(session.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BldrTextV2.scale(BldrTextV2.s12, FontWeight.w700,
                            BldrColorsV2.textWhite)),
                    Text(meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400,
                            WlibColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(l.wlib_minutes(session.estimatedMinutes),
                  style: BldrTextV2.scale(
                      BldrTextV2.s11, FontWeight.w400, WlibColors.textMuted)),
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 4),
          for (final x in session.exercises)
            Padding(
              padding: const EdgeInsets.only(left: 2),
              child: WlibExerciseRow(exercise: x),
            ),
        ],
      ),
    );
  }
}

/// Botão flutuante (Figma 25:253): 265×52, raio 20, borda ouro, "+" Tabler.
class WlibAddButton extends StatelessWidget {
  const WlibAddButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon = TablerIcons.plus,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final width = (w - 2 * WlibSizes.pageX(context))
        .clamp(0.0, WlibSizes.addButtonW)
        .toDouble();
    return Semantics(
      button: true,
      enabled: onPressed != null && !busy,
      child: Material(
        color: WlibColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WlibSizes.addButtonRadius),
          side: const BorderSide(color: WlibColors.gold),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(WlibSizes.addButtonRadius),
          onTap: busy ? null : onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minWidth: width,
                maxWidth: width,
                minHeight: WlibSizes.addButtonH),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 1.5, color: WlibColors.gold),
                    )
                  else
                    Icon(icon, size: 24, color: WlibColors.gold),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: BldrTextV2.scale(
                            BldrTextV2.s12, FontWeight.w400, WlibColors.gold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
