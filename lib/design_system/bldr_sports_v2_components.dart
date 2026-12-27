import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Componentes da Frente Esportes V2 (Figma TA8zZWuvvFvKonTxhB47me).
/// Telas de Esportes compõem a partir daqui; nenhuma cor solta em widget.

// ─────────────────────────────────────────────────────────────
// WORDMARK "BLDR RUN" (asset exportado do node 9:34 — fonte CODEX)
// ─────────────────────────────────────────────────────────────

class BldrRunWordmark extends StatelessWidget {
  final double height;

  /// Cor do desenho; `null` mantém o dourado oficial do asset.
  final Color? color;
  const BldrRunWordmark({super.key, this.height = 21, this.color});

  static const asset = 'assets/images/v2/sports_bldr_run_wordmark.svg';
  static const double _ratio = 143 / 21;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'BLDR RUN',
      child: SvgPicture.asset(
        asset,
        height: height,
        width: height * _ratio,
        colorFilter:
            color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HUB — HERO BLDR RUN (9:31, 386 × 206, raio 20)
// ─────────────────────────────────────────────────────────────

class BldrSportsHeroCard extends StatelessWidget {
  final String label;
  final String caption;
  final String modalityLabel;
  final VoidCallback onModality;
  final String ctaLabel;
  final VoidCallback onStart;
  final String modalitySemantics;

  const BldrSportsHeroCard({
    super.key,
    required this.label,
    required this.caption,
    required this.modalityLabel,
    required this.onModality,
    required this.ctaLabel,
    required this.onStart,
    required this.modalitySemantics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 206),
      decoration: BoxDecoration(
        color: BldrSportsColorsV2.heroBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BldrSportsColorsV2.heroBorder),
      ),
      child: Stack(
        children: [
          // Acento dourado à esquerda (9:32: 3 × 53, top 19).
          Positioned(
            left: 0,
            top: 19,
            child: Container(
              width: 3,
              height: 53,
              decoration: BoxDecoration(
                color: BldrSportsColorsV2.goldBright,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 18, 19, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.heroLabel),
                const SizedBox(height: 12),
                const BldrRunWordmark(height: 21),
                const SizedBox(height: 14),
                Text(caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.heroCaption),
                const SizedBox(height: 10),
                Semantics(
                  button: true,
                  label: modalitySemantics,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onModality,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: 1,
                        child: Container(
                          height: 24,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: BldrSportsColorsV2.gold, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(modalityLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: BldrSportsTextV2.pill),
                              ),
                              const SizedBox(width: 6),
                              const Icon(TablerIcons.chevron_down,
                                  size: 12, color: BldrSportsColorsV2.gold),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: FractionallySizedBox(
                    widthFactor: 246 / 348,
                    child: BldrSportsOutlineCta(label: ctaLabel, onTap: onStart),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// CTA com borda dourada em cápsula (9:36: 246 × 39, borda 0,7).
class BldrSportsOutlineCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double height;
  const BldrSportsOutlineCta(
      {super.key, required this.label, this.onTap, this.height = 39});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: Opacity(
              opacity: onTap == null ? 0.5 : 1,
              child: Container(
                height: height,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(height / 2),
                  border: Border.all(color: BldrSportsColorsV2.gold, width: 0.7),
                ),
                child: Text(label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: BldrSportsTextV2.cta),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HUB — CARDS
// ─────────────────────────────────────────────────────────────

/// Card de ferramenta (Round Timer / Match Tracker — 13:30, 188 × 173).
class BldrSportToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;
  const BldrSportToolCard({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 173,
          padding: const EdgeInsets.fromLTRB(15, 16, 13, 14),
          decoration: BoxDecoration(
            color: BldrSportsColorsV2.toolBg,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: BldrSportsColorsV2.toolBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: BldrSportsColorsV2.goldBright),
                  const Spacer(),
                  const Icon(TablerIcons.arrow_up_right,
                      size: 18, color: BldrSportsColorsV2.mutedAlt),
                ],
              ),
              const Spacer(),
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrSportsTextV2.toolTitle),
              const SizedBox(height: 12),
              Text(caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: BldrSportsTextV2.toolCaption),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card "Explore mais" (17:28, 120 × 93).
class BldrSportExploreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;
  const BldrSportExploreTile({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 93),
          padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
          decoration: BoxDecoration(
            color: BldrSportsColorsV2.toolBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BldrSportsColorsV2.exploreBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: BldrSportsColorsV2.goldBright),
              const SizedBox(height: 10),
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: BldrSportsTextV2.exploreTitle),
              const SizedBox(height: 6),
              Text(caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: BldrSportsTextV2.exploreCaption),
            ],
          ),
        ),
      ),
    );
  }
}

/// Título de seção com ação à direita ("Mais esportes · EXPLORE",
/// "Suas atividades →").
class BldrSportSectionHeader extends StatelessWidget {
  final String title;
  final String? caption;
  final String? actionLabel;
  final bool arrow;
  final VoidCallback? onTap;
  final TextStyle? titleStyle;
  const BldrSportSectionHeader({
    super.key,
    required this.title,
    this.caption,
    this.actionLabel,
    this.arrow = false,
    this.onTap,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle ?? BldrSportsTextV2.section),
              if (caption != null) ...[
                const SizedBox(height: 2),
                Text(caption!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.rowCaption),
              ],
            ],
          ),
        ),
        if (actionLabel != null)
          Text(actionLabel!.toUpperCase(), style: BldrSportsTextV2.sectionAction),
        if (arrow)
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Icon(TablerIcons.arrow_right,
                size: 22, color: BldrSportsColorsV2.goldBright),
          ),
      ],
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44), child: row),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TELAS INTERNAS — casca, filtros, cards de lista, métricas
// ─────────────────────────────────────────────────────────────

/// Casca das telas internas de Esportes: fundo #080808, voltar ‹, título e
/// subtítulo (27:1997 / 27:1991 / 27:1992). [centerTitle] segue o frame.
class BldrSportsScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool centerTitle;
  final Widget? trailing;
  final String backSemantics;
  const BldrSportsScreenHeader({
    super.key,
    required this.title,
    required this.backSemantics,
    this.subtitle,
    this.centerTitle = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final back = Semantics(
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
            child: Icon(TablerIcons.chevron_left,
                size: 26, color: BldrSportsColorsV2.text),
          ),
        ),
      ),
    );
    final titleText = Text(title.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: centerTitle ? TextAlign.center : TextAlign.start,
        style: BldrSportsTextV2.screenTitle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: centerTitle
              ? Stack(children: [
                  Align(alignment: Alignment.centerLeft, child: back),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Center(child: titleText),
                  ),
                  if (trailing != null)
                    Align(alignment: Alignment.centerRight, child: trailing),
                ])
              : Row(children: [
                  back,
                  const SizedBox(width: 9),
                  Expanded(child: titleText),
                  if (trailing != null) trailing!,
                ]),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 24),
          Text(subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: BldrSportsTextV2.screenSubtitle),
        ],
      ],
    );
  }
}

/// Pílula de filtro (56:174 / 51:150): selecionada = borda dourada;
/// demais = #222. Área de toque mínima de 44.
class BldrSportPill extends StatelessWidget {
  final String? label;
  final Widget? child;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  const BldrSportPill({
    super.key,
    this.label,
    this.child,
    required this.selected,
    required this.onTap,
    this.height = 39,
  }) : assert(label != null || child != null);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? null : BldrSportsColorsV2.pillIdle,
                borderRadius: BorderRadius.circular(height / 2),
                border: selected
                    ? Border.all(color: BldrSportsColorsV2.gold, width: 1.3)
                    : null,
              ),
              child: child ??
                  Text(label!.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: selected
                          ? BldrSportsTextV2.filterSelected
                          : BldrSportsTextV2.filter),
            ),
          ),
        ),
      ),
    );
  }
}

/// Linha de pílulas que divide a largura igualmente (filtros dos frames).
class BldrSportPillRow extends StatelessWidget {
  final List<Widget> pills;
  final List<int> flex;
  const BldrSportPillRow({super.key, required this.pills, required this.flex});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < pills.length; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(flex: flex[i], child: pills[i]),
        ],
      ],
    );
  }
}

/// Card sólido de resumo/lista (#1C1C1C, borda #343434, raio 16–18).
class BldrSportPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final Color border;
  final VoidCallback? onTap;
  const BldrSportPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.color = BldrSportsColorsV2.listBg,
    this.border = BldrSportsColorsV2.listBorderAlt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: onTap, child: box);
  }
}

/// Valor grande + rótulo (resumos de Suas atividades e Evolução).
class BldrSportMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool labelFirst;
  const BldrSportMetric(
      {super.key, required this.label, required this.value, this.labelFirst = false});

  @override
  Widget build(BuildContext context) {
    final v = Text(value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BldrSportsTextV2.metricValue);
    final l = Text(label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BldrSportsTextV2.metricLabel);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: labelFirst
            ? [l, const SizedBox(height: 8), v]
            : [v, const SizedBox(height: 10), l],
      ),
    );
  }
}

/// Card de atividade (56:184, 386 × 97): meta · status / tipo / título /
/// detalhe.
class BldrSportActivityCard extends StatelessWidget {
  final String meta;
  final String? status;
  final Widget kind;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  final Widget? trailing;
  const BldrSportActivityCard({
    super.key,
    required this.meta,
    required this.kind,
    required this.title,
    required this.detail,
    this.status,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return BldrSportPanel(
      radius: 16,
      border: BldrSportsColorsV2.listBorder,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(meta.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrSportsTextV2.cardMeta),
                    ),
                    if (status != null)
                      Text(status!.toUpperCase(),
                          maxLines: 1, style: BldrSportsTextV2.cardStatus),
                  ],
                ),
                const SizedBox(height: 8),
                kind,
                const SizedBox(height: 3),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.cardTitle),
                const SizedBox(height: 5),
                Text(detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSportsTextV2.cardDetail),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Rótulo de modalidade no card: BLDR RUN usa o wordmark; demais, texto.
class BldrSportKindLabel extends StatelessWidget {
  final String? text;
  final bool runWordmark;
  const BldrSportKindLabel.text(String this.text, {super.key}) : runWordmark = false;
  const BldrSportKindLabel.run({super.key})
      : text = null,
        runWordmark = true;

  @override
  Widget build(BuildContext context) {
    if (runWordmark) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: BldrRunWordmark(height: 11, color: BldrSportsColorsV2.goldBright),
      );
    }
    return Text(text!.toUpperCase(),
        maxLines: 1, overflow: TextOverflow.ellipsis, style: BldrSportsTextV2.cardKind);
  }
}

/// Barras da Evolução (51:170–176): idle #665524, última dourada, raio 7.
class BldrSportBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final int? highlight;
  final double height;
  final String semantics;
  const BldrSportBarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.semantics,
    this.highlight,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(0, (m, v) => v > m ? v : m);
    final hi = highlight ?? (values.isEmpty ? null : values.length - 1);
    // Muitas barras (90D/1A): mais finas; rótulos só em parte delas.
    final many = values.length > 8;
    final step = many ? (values.length / 6).ceil() : 1;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: SizedBox(
        height: height + 30,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FractionallySizedBox(
                      widthFactor: many ? 0.6 : 0.45,
                      child: Container(
                        height: maxV <= 0
                            ? 4
                            : (values[i] / maxV * height).clamp(4, height),
                        decoration: BoxDecoration(
                          color: i == hi
                              ? BldrSportsColorsV2.barActive
                              : BldrSportsColorsV2.barIdle,
                          borderRadius: BorderRadius.circular(many ? 4 : 7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 18,
                      child: (i % step == 0 || i == values.length - 1)
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(labels[i].toUpperCase(),
                                  maxLines: 1, style: BldrSportsTextV2.chartAxis),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Estado vazio/erro das listas de Esportes (texto real, sem placeholder).
class BldrSportEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const BldrSportEmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return BldrSportPanel(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        children: [
          Icon(icon, size: 26, color: BldrSportsColorsV2.goldBright),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: BldrSportsTextV2.empty),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: 220,
              child: BldrSportsOutlineCta(label: actionLabel!, onTap: onAction),
            ),
          ],
        ],
      ),
    );
  }
}
