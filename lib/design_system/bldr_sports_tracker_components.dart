import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Componentes dos trackers de Esportes V2 (Round Timer 27:1977–1981 e
/// Match Tracker 27:1984–1987).

/// Voltar + título centralizado.
class BldrTrackerHeader extends StatelessWidget {
  final String title;
  final String backSemantics;
  const BldrTrackerHeader({super.key, required this.title, required this.backSemantics});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(alignment: Alignment.center, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            label: backSemantics,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(TablerIcons.chevron_left, size: 26, color: BldrSportsColorsV2.text),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Text(title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BldrSportsTextV2.trackerTitle),
        ),
      ]),
    );
  }
}

/// Modalidades (Boxe · MMA · …): pílulas que se ajustam ao texto.
class BldrTrackerModalityRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String>? onSelect;
  const BldrTrackerModalityRow(
      {super.key, required this.options, required this.selected, this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(width: 7),
        Expanded(
          flex: (options[i].length + 4),
          child: Semantics(
            button: true,
            selected: options[i] == selected,
            enabled: onSelect != null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSelect == null ? null : () => onSelect!(options[i]),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Center(
                  child: Container(
                    height: 39,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: options[i] == selected ? null : BldrSportsColorsV2.pillIdle,
                      borderRadius: BorderRadius.circular(19.5),
                      border: options[i] == selected
                          ? Border.all(color: BldrSportsColorsV2.goldBright, width: 1.3)
                          : null,
                    ),
                    child: Text(options[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: options[i] == selected
                            ? BldrSportsTextV2.trackerModalitySelected
                            : BldrSportsTextV2.trackerModality),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ]);
  }
}

/// Mostrador: selo de fase, relógio/placar e legenda (44:66–70).
class BldrTrackerDisplay extends StatelessWidget {
  final String badge;
  final String value;
  final String? caption;
  final Widget? valueWidget;

  /// Match Tracker (48:107): painel de 157 com borda dourada escura.
  final bool compact;
  const BldrTrackerDisplay(
      {super.key,
      required this.badge,
      required this.value,
      this.caption,
      this.valueWidget,
      this.compact = false});

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 20.0 : 34.0;
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 157 : 272),
      padding: compact
          ? const EdgeInsets.fromLTRB(20, 19, 20, 22)
          : const EdgeInsets.fromLTRB(20, 27, 20, 30),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(compact ? 22 : 25),
        border: compact ? Border.all(color: BldrSportsColorsV2.trackerGoldBorder) : null,
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(
          constraints: const BoxConstraints(minWidth: 230),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: BldrSportsColorsV2.trackerBadge,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(badge.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerBadge),
          ),
        ),
        SizedBox(height: gap),
        valueWidget ??
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, maxLines: 1, style: BldrSportsTextV2.trackerClock),
            ),
        if (caption != null) ...[
          SizedBox(height: gap),

          Text(caption!,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerCaption),
        ],
      ]),
    );
  }
}

/// Indicadores de round (44:71–72). Até 10 visíveis; acima disso, "n / N".
class BldrTrackerRoundDots extends StatelessWidget {
  final int total;
  final int current;
  final int done;
  const BldrTrackerRoundDots(
      {super.key, required this.total, required this.current, required this.done});

  @override
  Widget build(BuildContext context) {
    if (total > 10) {
      return Center(child: Text('$current / $total', style: BldrSportsTextV2.trackerDot));
    }
    return Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
      for (var i = 1; i <= total; i++)
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == current || i <= done
                ? BldrSportsColorsV2.trackerBadge
                : BldrSportsColorsV2.pillIdle,
            border: i == current ? Border.all(color: BldrSportsColorsV2.goldBright) : null,
          ),
          child: Text('$i',
              style: i == current || i <= done
                  ? BldrSportsTextV2.trackerDot
                  : BldrSportsTextV2.trackerDotIdle),
        ),
    ]);
  }
}

/// Caixa de ajuste com − / + (44:73–84).
class BldrTrackerStepper extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String decreaseLabel;
  final String increaseLabel;
  const BldrTrackerStepper({
    super.key,
    required this.label,
    required this.value,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.onMinus,
    this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, String sem, VoidCallback? onTap) => Semantics(
          button: true,
          enabled: onTap != null,
          label: '$sem $label',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon,
                  size: 18,
                  color: onTap == null ? BldrSportsColorsV2.trackerDisabled : BldrSportsColorsV2.text),
            ),
          ),
        );
    return Container(
      height: 122,
      padding: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: BldrSportsColorsV2.trackerBorder),
      ),
      child: Column(children: [
        Text(label.toUpperCase(),
            maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerStepLabel),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, maxLines: 1, style: BldrSportsTextV2.trackerStepValue),
        ),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            btn(TablerIcons.minus, decreaseLabel, onMinus),
            const SizedBox(width: 8),
            btn(TablerIcons.plus, increaseLabel, onPlus),
          ]),
        ),
      ]),
    );
  }
}

/// Linha de "Últimas sessões" (44:86–88).
class BldrTrackerHistoryRow extends StatelessWidget {
  final String date;
  final String detail;
  const BldrTrackerHistoryRow({super.key, required this.date, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 51),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(children: [
        Text(date, style: BldrSportsTextV2.trackerHistoryDate),
        const SizedBox(width: 12),
        Expanded(
          child: Text(detail,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BldrSportsTextV2.trackerHistoryDetail),
        ),
      ]),
    );
  }
}

/// CTA de 52: dourado (borda) ou neutro (fundo).
class BldrTrackerButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback? onTap;
  const BldrTrackerButton({super.key, required this.label, this.primary = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: primary ? null : BldrSportsColorsV2.pillIdle,
            borderRadius: BorderRadius.circular(26),
            border: primary
                ? Border.all(color: BldrSportsColorsV2.gold, width: 1.5)
                : Border.all(color: BldrSportsColorsV2.trackerNeutralBorder),
          ),
          child: Text(label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: primary ? BldrSportsTextV2.trackerCta : BldrSportsTextV2.trackerCtaNeutral),
        ),
      ),
    );
  }
}

/// Bloco de resultado do resumo (27:1981).
class BldrTrackerStatTile extends StatelessWidget {
  final String value;
  final String label;
  const BldrTrackerStatTile({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 81,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: BldrSportsTextV2.trackerStatValue)),
        const SizedBox(height: 8),
        Text(label.toUpperCase(),
            maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerStatLabel),
      ]),
    );
  }
}

/// "SESSÃO TOTAL · 35 s" (27:1981).
class BldrTrackerTotalRow extends StatelessWidget {
  final String label;
  final String value;
  const BldrTrackerTotalRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(children: [
        Expanded(
          child: Text(label.toUpperCase(),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerStatLabel),
        ),
        Text(value, style: BldrSportsTextV2.trackerTotal),
      ]),
    );
  }
}

/// Placar por set (48:111–120): só o set ativo é editável.
class BldrTrackerScorePanel extends StatelessWidget {
  final String title, setLabel, meLabel, oppLabel, addSetLabel;
  final String decreaseLabel, increaseLabel;
  final int me, opp;
  final void Function(bool isMe, int delta)? onPoint;
  final VoidCallback? onAddSet;
  const BldrTrackerScorePanel({
    super.key,
    required this.title,
    required this.setLabel,
    required this.meLabel,
    required this.oppLabel,
    required this.addSetLabel,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.me,
    required this.opp,
    this.onPoint,
    this.onAddSet,
  });

  Widget _side(String label, int v, bool isMe) {
    Widget b(IconData i, String sem, int d) => Semantics(
          button: true,
          enabled: onPoint != null,
          label: '$sem $label',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPoint == null || (d < 0 && v == 0) ? null : () => onPoint!(isMe, d),
            child: SizedBox(
                width: 48,
                height: 44,
                child: Icon(i,
                    size: 20,
                    color: onPoint == null ? BldrSportsColorsV2.trackerDisabled : BldrSportsColorsV2.goldBright)),
          ),
        );
    return Expanded(
      child: Column(children: [
        Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerScoreLabel),
        const SizedBox(height: 14),
        Semantics(
          label: '$label $v',
          child: Text('$v', style: BldrSportsTextV2.trackerScore),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            b(TablerIcons.minus, decreaseLabel, -1),
            const SizedBox(width: 40),
            b(TablerIcons.plus, increaseLabel, 1),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 20, 17, 12),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: BldrSportsColorsV2.trackerBorder),
      ),
      child: Column(children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(title.toUpperCase(), style: BldrSportsTextV2.filterLabel),
        ),
        const SizedBox(height: 18),
        Text(setLabel.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerModalitySelected),
        const SizedBox(height: 26),
        Row(children: [_side(meLabel, me, true), _side(oppLabel, opp, false)]),
        Semantics(
          button: true,
          enabled: onAddSet != null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAddSet,
            child: SizedBox(
              height: 44,
              child: Center(
                child: Text('+  ${addSetLabel.toUpperCase()}',
                    style: onAddSet == null ? BldrSportsTextV2.trackerHistoryDate : BldrSportsTextV2.trackerModalitySelected),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Intensidade percebida 1–10 (48:121–126).
class BldrTrackerIntensity extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double>? onChanged;
  const BldrTrackerIntensity({super.key, required this.label, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 110),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(label.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.filterLabel),
          ),
          Text('${value.round()}/10', style: BldrSportsTextV2.trackerIntensity),
        ]),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 5,
            activeTrackColor: BldrSportsColorsV2.goldBright,
            inactiveTrackColor: BldrSportsColorsV2.trackerTrack,
            thumbColor: BldrSportsColorsV2.goldBright,
            overlayColor: BldrSportsColorsV2.trackerBadge,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9.5),
            trackShape: const RoundedRectSliderTrackShape(),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: value,
            min: 1,
            max: 10,
            divisions: 9,
            semanticFormatterCallback: (v) => '$label ${v.round()}/10',
            onChanged: onChanged,
          ),
        ),
      ]),
    );
  }
}

/// Bloco rótulo/valor do resumo da partida (27:1987).
class BldrTrackerInfoTile extends StatelessWidget {
  final String label;
  final String value;
  const BldrTrackerInfoTile({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.fromLTRB(11, 12, 11, 12),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.listBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerStatLabel),
        const Spacer(),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.trackerStatValue),
      ]),
    );
  }
}
