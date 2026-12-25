import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Componentes das telas Profile V2 de Integrações, Wearables e Plano
/// (Figma Profile 158:129, 158:130, 158:131, 158:135).

/// Cabeçalho: voltar (44 pt) + título; subtítulo alinhado à página
/// (Integrações) ou ao título (Plano).
class BldrV2PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool subtitleUnderTitle;
  const BldrV2PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.subtitleUnderTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Semantics(
                button: true,
                label: MaterialLocalizations.of(context).backButtonTooltip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Align(
                      alignment: Alignment(-0.45, 0),
                      child: Icon(TablerIcons.chevron_left,
                          size: 24, color: BldrIntegrationsColorsV2.accent),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrIntegrationsTextV2.title),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
              left: subtitleUnderTitle ? 40 : 8, top: subtitleUnderTitle ? 2 : 14),
          child: Text(subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: BldrIntegrationsTextV2.subtitle),
        ),
      ],
    );
  }
}

class BldrV2SectionLabel extends StatelessWidget {
  final String text;
  final bool gold;
  const BldrV2SectionLabel(this.text, {super.key, this.gold = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gold
                ? BldrIntegrationsTextV2.sectionGold
                : BldrIntegrationsTextV2.section),
      );
}

/// Card sólido do rebranding (G2): fundo escuro + borda fina.
class BldrV2SolidCard extends StatelessWidget {
  final Widget child;
  final Color background;
  final Color border;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double minHeight;

  const BldrV2SolidCard({
    super.key,
    required this.child,
    this.background = BldrIntegrationsColorsV2.cardBgAlt,
    this.border = BldrIntegrationsColorsV2.borderNeutralSoft,
    this.radius = BldrIntegrationsV2.radius,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    this.onTap,
    this.minHeight = 0,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: border, width: BldrIntegrationsV2.border),
    );
    return Material(
      color: background,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Ícone de provedor (SVG do Figma, já dourado).
class BldrWearableIcon extends StatelessWidget {
  final String asset;
  final double size;
  const BldrWearableIcon(this.asset, {super.key, this.size = 26});

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset(asset, width: size, height: size);
}

/// Linha de 82 pt das listas de Integrações e Wearables.
class BldrIntegrationRowV2 extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final String? status;
  final bool statusHighlighted;
  final bool linked;
  final bool showChevron;
  final VoidCallback? onTap;
  final bool busy;

  const BldrIntegrationRowV2({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.status,
    this.statusHighlighted = false,
    this.linked = false,
    this.showChevron = true,
    this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: status == null ? title : '$title, $status',
      excludeSemantics: true,
      child: BldrV2SolidCard(
        onTap: onTap,
        minHeight: BldrIntegrationsV2.rowHeight,
        background: linked
            ? BldrIntegrationsColorsV2.cardBg
            : BldrIntegrationsColorsV2.cardBgAlt,
        border: linked
            ? BldrIntegrationsColorsV2.borderGold
            : BldrIntegrationsColorsV2.borderNeutralSoft,
        padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
        child: Row(
          children: [
            SizedBox(width: 26, height: 26, child: leading),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrIntegrationsTextV2.rowTitle),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BldrIntegrationsTextV2.rowSub),
                ],
              ),
            ),
            if (busy)
              const _Spinner()
            else if (status != null) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(status!,
                    maxLines: 2,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: statusHighlighted
                        ? BldrIntegrationsTextV2.rowStatus
                        : BldrIntegrationsTextV2.rowStatusMuted),
              ),
            ],
            if (showChevron) ...[
              const SizedBox(width: 6),
              const Icon(TablerIcons.chevron_right,
                  size: 16, color: BldrIntegrationsColorsV2.muted),
            ],
          ],
        ),
      ),
    );
  }
}

/// Card de ação de 64 pt (Sincronizar agora, Desconectar…).
class BldrV2ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool destructive;
  final bool showChevron;
  final bool busy;
  final VoidCallback? onTap;

  const BldrV2ActionCard({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    this.destructive = false,
    this.showChevron = false,
    this.busy = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? BldrIntegrationsColorsV2.danger
        : BldrIntegrationsColorsV2.accent;
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: BldrV2SolidCard(
        onTap: busy ? null : onTap,
        minHeight: 64,
        padding: const EdgeInsets.fromLTRB(20, 12, 14, 12),
        child: Row(
          children: [
            Icon(icon, size: 21, color: color),
            const SizedBox(width: 17),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: destructive
                          ? BldrIntegrationsTextV2.actionDanger
                          : BldrIntegrationsTextV2.action),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: BldrIntegrationsTextV2.rowSub),
                  ],
                ],
              ),
            ),
            if (busy)
              const _Spinner()
            else if (showChevron)
              const Icon(TablerIcons.chevron_right,
                  size: 15, color: BldrIntegrationsColorsV2.muted),
          ],
        ),
      ),
    );
  }
}

/// Texto auxiliar no rodapé das telas.
class BldrV2HelperText extends StatelessWidget {
  final List<String> lines;
  const BldrV2HelperText(this.lines, {super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(l, style: BldrIntegrationsTextV2.rowSub),
            ),
        ],
      );
}

class _Spinner extends StatelessWidget {
  const _Spinner();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(left: 8),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: BldrIntegrationsColorsV2.accent),
        ),
      );
}
