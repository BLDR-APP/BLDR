import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Componentes do Profile & Settings V2 (Figma SjwwcElLqGd80gK0Iy604p).

/// Ícone do header com alvo de 44 pt.
class BldrProfileIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;

  const BldrProfileIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.size = 25,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Icon(icon, size: size, color: BldrColorsV2.gold),
          ),
        ),
      ),
    );
  }
}

/// Divider oficial (BldrOfficialDivider) com largura fixa centralizada.
class BldrProfileDivider extends StatelessWidget {
  final double width;
  const BldrProfileDivider({super.key, this.width = 186});

  @override
  Widget build(BuildContext context) {
    // Instância do Divider oficial com largura do contexto.
    return Center(
      child: SizedBox(width: width, child: const BldrOfficialDivider()),
    );
  }
}

/// Card de destaque do HUB (treinos / tempo / dias / conquistas).
class BldrProfileStatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String unit;

  const BldrProfileStatChip({
    super.key,
    required this.icon,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$value $unit',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: BldrProfileV2.statHeight),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: BldrProfileColorsV2.statBg,
          borderRadius: BorderRadius.circular(BldrProfileV2.statRadius),
          border: Border.all(
              color: BldrProfileColorsV2.statBorder,
              width: BldrProfileV2.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: BldrColorsV2.gold),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: BldrProfileTextV2.statValue),
                  const SizedBox(width: 3),
                  Text(unit, style: BldrProfileTextV2.statUnit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cabeçalho de seção com ação opcional à direita ("Ver tudo →").
class BldrProfileSectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const BldrProfileSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BldrProfileTextV2.section),
        ),
        if (action != null)
          Semantics(
            button: onAction != null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(action!, style: BldrProfileTextV2.link),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Card sólido do perfil (fundo #060606b8, borda #292929d9).
class BldrProfileCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const BldrProfileCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: BldrProfileColorsV2.cardBg,
        borderRadius: BorderRadius.circular(BldrProfileV2.cardRadius),
        border: Border.all(
            color: BldrProfileColorsV2.cardBorder, width: BldrProfileV2.border),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: onTap, child: card);
  }
}

/// Linha de tendência do peso (dourada, sem eixos).
class BldrProfileSparkline extends StatelessWidget {
  final List<double> values;
  final double height;
  const BldrProfileSparkline(
      {super.key, required this.values, this.height = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _SparkPainter(values)),
    );
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> values;
  _SparkPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..color = BldrProfileColorsV2.chartBaseline
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height - 0.5),
        Offset(size.width, size.height - 0.5), base);
    if (values.length < 2) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = (hi - lo).abs() < 0.001 ? 1.0 : hi - lo;
    final usable = size.height - 6;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = 2 + usable - ((values[i] - lo) / span) * usable;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = BldrColorsV2.goldBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values;
}

/// Barra de XP (trilho #242424, preenchimento em degradê dourado).
class BldrProfileXpBar extends StatelessWidget {
  final double progress;
  const BldrProfileXpBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(1.5),
      child: SizedBox(
        height: 3,
        child: Stack(
          children: [
            const Positioned.fill(
                child: ColoredBox(color: BldrProfileColorsV2.xpTrack)),
            FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    BldrProfileColorsV2.xpFrom,
                    BldrColorsV2.gold,
                  ]),
                ),
                child: SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Conquista (desbloqueada em dourado, bloqueada em cinza).
class BldrProfileBadge extends StatelessWidget {
  final String label;
  final bool unlocked;
  const BldrProfileBadge(
      {super.key, required this.label, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
      decoration: BoxDecoration(
        color: unlocked
            ? BldrProfileColorsV2.badgeOnBg
            : BldrProfileColorsV2.badgeOffBg,
        borderRadius: BorderRadius.circular(BldrProfileV2.badgeRadius),
        border: Border.all(
          color: unlocked
              ? BldrProfileColorsV2.badgeOnBorder
              : BldrProfileColorsV2.badgeOffBorder,
          width: BldrProfileV2.border,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(TablerIcons.medal,
              size: 22,
              color: unlocked
                  ? BldrColorsV2.gold
                  : BldrProfileColorsV2.badgeOffLabel),
          const SizedBox(height: 6),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: unlocked
                  ? BldrProfileTextV2.badgeOn
                  : BldrProfileTextV2.badgeOff),
        ],
      ),
    );
  }
}

/// Bolinha do dia na seção Consistência.
class BldrProfileDayDot extends StatelessWidget {
  final String letter;
  final bool done;
  final String semanticLabel;

  const BldrProfileDayDot({
    super.key,
    required this.letter,
    required this.done,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        width: BldrProfileV2.dayDot,
        height: BldrProfileV2.dayDot,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? null : BldrProfileColorsV2.dayOffBg,
          border: done
              ? Border.all(color: BldrColorsV2.gold, width: BldrProfileV2.border)
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(letter,
              style:
                  done ? BldrProfileTextV2.dayOn : BldrProfileTextV2.dayOff),
        ),
      ),
    );
  }
}

// ─── Configurações ─────────────────────────────────────────────────────────

/// Grupo de linhas das Configurações v2 (título + card sólido).
class BldrSettingsGroupV2 extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const BldrSettingsGroupV2(
      {super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(const BldrOfficialDivider(height: 1, indent: 52));
      }
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title.toUpperCase(), style: BldrProfileTextV2.section),
        ),
        Container(
          decoration: BoxDecoration(
            color: BldrProfileColorsV2.rowBg,
            borderRadius: BorderRadius.circular(BldrProfileV2.cardRadius),
            border: Border.all(
                color: BldrProfileColorsV2.rowBorder,
                width: BldrProfileV2.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
      ],
    );
  }
}

/// Linha das Configurações v2: ícone Tabler, título, subtítulo e trailing.
class BldrSettingsRowV2 extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showChevron;

  const BldrSettingsRowV2({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        destructive ? BldrProfileColorsV2.danger : BldrColorsV2.gold;
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: destructive
                              ? BldrProfileTextV2.rowDanger
                              : BldrProfileTextV2.rowTitle),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: BldrProfileTextV2.rowSub),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
                if (showChevron && onTap != null) ...[
                  const SizedBox(width: 6),
                  const Icon(TablerIcons.chevron_right,
                      size: 18, color: BldrProfileColorsV2.muted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interruptor v2 (dourado) com alvo de 44 pt.
class BldrSwitchV2 extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  /// Visual do frame: `solid` (Notificações) ou `soft` (Privacidade 183:121
  /// — trilho dourado translúcido e botão dourado; desligado #3D3D3D/#8C8C8C).
  final BldrSwitchStyle style;

  const BldrSwitchV2({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style = BldrSwitchStyle.solid,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final soft = style == BldrSwitchStyle.soft;
    final track = value
        ? (soft ? BldrProfileColorsV2.switchSoftTrackOn : BldrColorsV2.goldBright)
        : (soft ? BldrProfileColorsV2.switchSoftTrackOff : BldrProfileColorsV2.switchOff);
    final knob = value
        ? (soft ? BldrColorsV2.goldBright : BldrColorsV2.bg)
        : (soft ? BldrProfileColorsV2.switchSoftKnobOff : BldrProfileColorsV2.muted);
    final knobSize = soft ? 20.0 : 18.0;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onChanged!(!value);
              }
            : null,
        child: SizedBox(
          width: 52,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44,
              height: 26,
              padding: EdgeInsets.all((26 - knobSize) / 2),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: track,
              ),
              child: Opacity(
                opacity: enabled ? 1 : 0.4,
                child: Container(
                  width: knobSize,
                  height: knobSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: knob,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum BldrSwitchStyle { solid, soft }

/// Campo de texto v2 com rótulo em caixa alta e contador opcional.
class BldrTextFieldV2 extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final int? maxLength;
  final int maxLines;
  final bool enabled;
  final String? errorText;
  final String? helperText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final String Function(int length, int max)? counterBuilder;
  final bool obscureText;

  const BldrTextFieldV2({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.errorText,
    this.helperText,
    this.suffix,
    this.keyboardType,
    this.onChanged,
    this.inputFormatters,
    this.counterBuilder,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: BldrProfileTextV2.fieldLabel),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          minLines: maxLines > 1 ? 3 : 1,
          keyboardType: keyboardType,
          obscureText: obscureText,
          autocorrect: !obscureText,
          enableSuggestions: !obscureText,
          onChanged: onChanged,
          inputFormatters: [
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
            ...?inputFormatters,
          ],
          style: BldrProfileTextV2.field,
          cursorColor: BldrColorsV2.gold,
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: BldrProfileTextV2.counter,
            filled: true,
            fillColor: BldrProfileColorsV2.fieldBg,
            suffixIcon: suffix,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: errorText != null
                    ? BldrProfileColorsV2.danger
                    : BldrProfileColorsV2.fieldBorder,
                width: BldrProfileV2.border,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                  color: BldrProfileColorsV2.fieldBorder,
                  width: BldrProfileV2.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: errorText != null
                    ? BldrProfileColorsV2.danger
                    : BldrColorsV2.gold,
                width: 1,
              ),
            ),
          ),
        ),
        if (errorText != null || helperText != null || maxLength != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    errorText ?? helperText ?? '',
                    style: errorText != null
                        ? BldrProfileTextV2.counter
                            .copyWith(color: BldrProfileColorsV2.danger)
                        : BldrProfileTextV2.counter,
                  ),
                ),
                if (maxLength != null)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (_, v, __) {
                      final len = v.text.runes.length;
                      return Text(
                        counterBuilder?.call(len, maxLength!) ??
                            '$len / $maxLength',
                        style: BldrProfileTextV2.counter,
                      );
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
