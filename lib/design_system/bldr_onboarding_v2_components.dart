import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Componentes do Onboarding V2 (Figma mkRHTqXTGtkkmrhiTD2ZQz). Geometria
/// do frame de 430 pt; tipografia sempre em degraus de [BldrTextV2.scale].
typedef _C = BldrOnboardingColorsV2;

TextStyle _t(double s, FontWeight w, Color c, {double? ls}) =>
    BldrTextV2.scale(s, w, c, letterSpacing: ls);

/// Mascote HAVOK oficial (asset exportado — nunca redesenhar).
const kHavokMascotAsset = 'assets/images/havok_v2/havok_mascot.png';

// ─────────────────────────────────────────────────────────────
// ESTRUTURA
// ─────────────────────────────────────────────────────────────

/// Casca de cada etapa: fundo v2, cabeçalho opcional, corpo rolável e
/// rodapé fixo (voltar + CTA).
class BldrOnboardingScaffold extends StatelessWidget {
  final Widget? header;
  final Widget body;
  final Widget footer;
  final bool scrollBody;

  const BldrOnboardingScaffold({
    super.key,
    this.header,
    required this.body,
    required this.footer,
    this.scrollBody = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BldrColorsV2.bg,
      body: BldrBackground(
        v2: true,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) header!,
              Expanded(
                child: scrollBody
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                        child: body,
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: body,
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                child: footer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "ETAPA X DE 8" + porcentagem (ou "Pular") e barra de progresso.
class BldrOnboardingProgress extends StatelessWidget {
  final String label;
  final double fraction;
  final String? percentLabel;
  final String? skipLabel;
  final VoidCallback? onSkip;

  const BldrOnboardingProgress({
    super.key,
    required this.label,
    required this.fraction,
    this.percentLabel,
    this.skipLabel,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 20,
            child: Row(
              children: [
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          _t(11, FontWeight.w600, BldrColorsV2.gold, ls: 1.2)),
                ),
                if (skipLabel != null)
                  GestureDetector(
                    onTap: onSkip,
                    behavior: HitTestBehavior.opaque,
                    child: Text(skipLabel!,
                        style: _t(13, FontWeight.w500, _C.textSecondary)),
                  )
                else if (percentLabel != null)
                  Text(percentLabel!,
                      style: _t(12, FontWeight.w500, _C.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 3,
              child: Stack(children: [
                const Positioned.fill(
                    child: ColoredBox(color: _C.progressTrack)),
                FractionallySizedBox(
                  widthFactor: fraction.clamp(0, 1).toDouble(),
                  child: const ColoredBox(color: BldrColorsV2.gold),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Título + subtítulo da etapa.
class BldrOnboardingTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const BldrOnboardingTitle(
      {super.key, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child:
                  Text(title, style: _t(28, FontWeight.w700, _C.textPrimary)),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, style: _t(13, FontWeight.w400, _C.textSecondary)),
        ],
      ],
    );
  }
}

/// Rótulo de seção em caixa alta ("RITMO DESEJADO").
class BldrOnboardingSectionLabel extends StatelessWidget {
  final String label;
  final String? trailing;

  const BldrOnboardingSectionLabel(this.label, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(11, FontWeight.w600, _C.textSecondary, ls: 1.1)),
        ),
        if (trailing != null)
          Text(trailing!, style: _t(11, FontWeight.w400, _C.textMuted)),
      ],
    );
  }
}

/// Divider oficial com o respiro do mockup.
class BldrOnboardingDivider extends StatelessWidget {
  const BldrOnboardingDivider({super.key});

  @override
  Widget build(BuildContext context) => const BldrOfficialDivider(height: 1);
}

// ─────────────────────────────────────────────────────────────
// AÇÕES
// ─────────────────────────────────────────────────────────────

/// CTA do onboarding: 56 pt, raio 30, borda dourada de 1 px, sem fundo,
/// texto dourado em caixa alta.
class BldrOnboardingCta extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const BldrOnboardingCta(
      {super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled || loading ? 1 : 0.4,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: BldrColorsV2.gold),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: BldrColorsV2.gold))
                : Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(15, FontWeight.w700, BldrColorsV2.gold, ls: 0.6)),
          ),
        ),
      ),
    );
  }
}

/// Botão circular de voltar (56 pt, borda cinza).
class BldrOnboardingBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String semanticLabel;

  const BldrOnboardingBackButton(
      {super.key, required this.onPressed, required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _C.cardBorder),
          ),
          child: const Icon(TablerIcons.arrow_left,
              size: 20, color: _C.textPrimary),
        ),
      ),
    );
  }
}

/// Rodapé: voltar (opcional) + CTA.
class BldrOnboardingFooter extends StatelessWidget {
  final Widget cta;
  final Widget? back;

  const BldrOnboardingFooter({super.key, required this.cta, this.back});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      if (back != null) ...[back!, const SizedBox(width: 12)],
      Expanded(child: cta),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────
// SELEÇÃO
// ─────────────────────────────────────────────────────────────

BoxDecoration _optionDecoration(bool selected, double radius) => BoxDecoration(
      color: selected ? _C.selectedBg : _C.card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: selected ? BldrColorsV2.gold : _C.cardBorder),
    );

class _Radio extends StatelessWidget {
  final bool selected;
  const _Radio(this.selected);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: selected ? BldrColorsV2.gold : _C.cardBorder, width: 1.25),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: BldrColorsV2.gold))
          : null,
    );
  }
}

/// Opção em lista: caixa de ícone 40, título, descrição e rádio
/// (frames 2:141, 2:431, 3:11, 3:207).
class BldrOnboardingOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const BldrOnboardingOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: _optionDecoration(selected, 18),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? _C.iconBoxSelected : _C.iconBox,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon,
                  size: 20,
                  color: selected ? BldrColorsV2.gold : _C.textSecondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(15, FontWeight.w600, _C.textPrimary)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _t(12, FontWeight.w400, _C.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            _Radio(selected),
          ]),
        ),
      ),
    );
  }
}

/// Cartão compacto centralizado (ritmo, nível, dias, dias da semana).
class BldrOnboardingTile extends StatelessWidget {
  final String title;
  final String? value;
  final String? caption;
  final bool selected;
  final VoidCallback? onTap;
  final double height;
  final double titleSize;
  final bool highlightCaption;

  const BldrOnboardingTile({
    super.key,
    required this.title,
    this.value,
    this.caption,
    required this.selected,
    this.onTap,
    this.height = 96,
    this.titleSize = 15,
    this.highlightCaption = false,
  });

  @override
  Widget build(BuildContext context) {
    final gold = selected;
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: _optionDecoration(selected, 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: _t(titleSize, FontWeight.w700,
                      gold ? BldrColorsV2.gold : _C.textPrimary)),
              if (value != null) ...[
                const SizedBox(height: 4),
                Text(value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(12, FontWeight.w600, _C.textPrimary)),
              ],
              if (caption != null) ...[
                const SizedBox(height: 4),
                Text(caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _t(
                        11,
                        FontWeight.w400,
                        gold && highlightCaption
                            ? BldrColorsV2.gold
                            : gold
                                ? BldrColorsV2.gold
                                : _C.textMuted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip de múltipla escolha (raio 20, ✓ quando marcado).
class BldrOnboardingChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const BldrOnboardingChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});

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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: _optionDecoration(selected, 20),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (selected) ...[
              const Icon(TablerIcons.check, size: 13, color: BldrColorsV2.gold),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _t(12, selected ? FontWeight.w600 : FontWeight.w500,
                      selected ? BldrColorsV2.gold : _C.textPrimary)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Linha "Todos os músculos (equilibrado)" (frame 3:107).
class BldrOnboardingToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const BldrOnboardingToggleRow({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? BldrColorsV2.gold : _C.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: _optionDecoration(selected, 16),
          child: Row(children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _t(15, FontWeight.w600, fg)),
            ),
            if (selected)
              const Icon(TablerIcons.check, size: 16, color: BldrColorsV2.gold),
          ]),
        ),
      ),
    );
  }
}

/// Alternador de unidades "kg · cm | lb · ft" (frame 2:235).
class BldrOnboardingSegmented extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const BldrOnboardingSegmented({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: i == selected
                      ? BoxDecoration(
                          color: _C.selectedBg,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: _C.selectedBorderSoft),
                        )
                      : null,
                  child: Text(labels[i],
                      style: _t(
                          11,
                          i == selected ? FontWeight.w600 : FontWeight.w500,
                          i == selected ? BldrColorsV2.gold : _C.textMuted)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Seletor numérico com tambor (anterior · atual · próximo) e − / +.
/// Arrastar na horizontal também muda o valor (sem sliders).
class BldrOnboardingStepper extends StatelessWidget {
  final String label;
  final String unit;
  final String previous;
  final String current;
  final String next;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String decrementLabel;
  final String incrementLabel;

  const BldrOnboardingStepper({
    super.key,
    required this.label,
    required this.unit,
    required this.previous,
    required this.current,
    required this.next,
    required this.onDecrement,
    required this.onIncrement,
    required this.decrementLabel,
    required this.incrementLabel,
  });

  Widget _round(IconData icon, VoidCallback? onTap, String semantic) =>
      Semantics(
        button: true,
        enabled: onTap != null,
        label: semantic,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Opacity(
            opacity: onTap == null ? 0.35 : 1,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _C.iconBox,
                shape: BoxShape.circle,
                border: Border.all(color: _C.cardBorder),
              ),
              child: Icon(icon, size: 16, color: _C.textSecondary),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    double drag = 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.cardBorder),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(11, FontWeight.w600, _C.textSecondary, ls: 1)),
          ),
          Text(unit, style: _t(11, FontWeight.w500, BldrColorsV2.gold)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _round(TablerIcons.minus, onDecrement, decrementLabel),
          Expanded(
            child: GestureDetector(
              onHorizontalDragStart: (_) => drag = 0,
              onHorizontalDragUpdate: (d) {
                drag += d.delta.dx;
                if (drag <= -18) {
                  drag = 0;
                  onIncrement?.call();
                } else if (drag >= 18) {
                  drag = 0;
                  onDecrement?.call();
                }
              },
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(previous,
                        maxLines: 1,
                        style: _t(15, FontWeight.w500, _C.textMuted)),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 6),
                      decoration: BoxDecoration(
                        color: _C.selectedBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _C.selectedBorderSoft),
                      ),
                      child: Text(current,
                          maxLines: 1,
                          style: _t(24, FontWeight.w700, _C.textPrimary)),
                    ),
                    const SizedBox(width: 16),
                    Text(next,
                        maxLines: 1,
                        style: _t(15, FontWeight.w500, _C.textMuted)),
                  ],
                ),
              ),
            ),
          ),
          _round(TablerIcons.plus, onIncrement, incrementLabel),
        ]),
      ]),
    );
  }
}

/// Régua de precisão do peso alvo (frame 2:341): 4 subdivisões por unidade
/// inteira; arrastar move o valor em passos.
class BldrOnboardingRuler extends StatefulWidget {
  final double value;
  final double step;
  final ValueChanged<double> onChanged;
  final String Function(double) labelFor;

  const BldrOnboardingRuler({
    super.key,
    required this.value,
    required this.step,
    required this.onChanged,
    required this.labelFor,
  });

  @override
  State<BldrOnboardingRuler> createState() => _BldrOnboardingRulerState();
}

class _BldrOnboardingRulerState extends State<BldrOnboardingRuler> {
  double _drag = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: (_) => _drag = 0,
      onHorizontalDragUpdate: (d) {
        _drag += d.delta.dx;
        const px = 14.0; // distância entre traços
        final steps = (_drag / px).truncate();
        if (steps != 0) {
          _drag -= steps * px;
          // arrastar para a esquerda aumenta (a régua anda sob o cursor)
          widget.onChanged(widget.value - steps * widget.step);
        }
      },
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: CustomPaint(
          painter: _RulerPainter(
              widget.value,
              widget.labelFor,
              BldrTextV2.scale(11, FontWeight.w400, _C.textMuted),
              BldrTextV2.scale(11, FontWeight.w700, BldrColorsV2.gold)),
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  final double value;
  final String Function(double) labelFor;
  final TextStyle labelStyle;
  final TextStyle activeStyle;

  _RulerPainter(this.value, this.labelFor, this.labelStyle, this.activeStyle);

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 14.2; // 4 subdivisões por unidade inteira (57 px)
    final center = size.width / 2;
    final minor = Paint()
      ..color = _C.rulerMinor
      ..strokeWidth = 1.2;
    final major = Paint()
      ..color = _C.rulerMajor
      ..strokeWidth = 1.2;
    final base = (value * 4).roundToDouble() / 4; // traço mais próximo
    final offset = (value - base) * 4 * spacing;
    final count = (size.width / spacing / 2).ceil() + 1;
    for (var i = -count; i <= count; i++) {
      final x = center + i * spacing - offset;
      if (x < 0 || x > size.width) continue;
      final v = base + i / 4;
      final isMajor = (v * 4).round() % 4 == 0;
      if (isMajor) {
        canvas.drawLine(Offset(x, 12), Offset(x, 32), major);
        final tp = TextPainter(
          text: TextSpan(text: labelFor(v), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        if (i != 0 || offset.abs() > 0.5) {
          tp.paint(canvas, Offset(x - tp.width / 2, 35));
        }
      } else {
        canvas.drawLine(Offset(x, 21), Offset(x, 32), minor);
      }
    }
    final indicator = Paint()
      ..color = BldrColorsV2.gold
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(center, 0), Offset(center, 32), indicator);
    final tp = TextPainter(
      text: TextSpan(text: labelFor(value.roundToDouble()), style: activeStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    if ((value - value.roundToDouble()).abs() < 0.13) {
      tp.paint(canvas, Offset(center - tp.width / 2, 35));
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.value != value;
}

/// Pílula pequena (±0,5 kg, "Atual … → …", "< 1 min").
class BldrOnboardingPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool gold;
  final VoidCallback? onTap;

  const BldrOnboardingPill(
      {super.key,
      required this.label,
      this.icon,
      this.gold = false,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = gold ? BldrColorsV2.gold : _C.textPrimary;
    final pill = Container(
      padding: EdgeInsets.symmetric(
          horizontal: gold ? 12 : 16, vertical: gold ? 6 : 8),
      decoration: BoxDecoration(
        color: gold ? _C.selectedBg : _C.iconBox,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold ? _C.pillBorder : _C.cardBorder),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(
                  gold ? 11 : 12, gold ? FontWeight.w600 : FontWeight.w500, fg,
                  ls: gold && icon != null ? 0.8 : null)),
        ),
      ]),
    );
    if (onTap == null) return pill;
    return Semantics(
      button: true,
      child: GestureDetector(
          onTap: onTap, behavior: HitTestBehavior.opaque, child: pill),
    );
  }
}

/// Cartão dourado com ícone (estimativa de prazo, meta, dica).
class BldrOnboardingInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const BldrOnboardingInfoCard(
      {super.key,
      required this.icon,
      required this.title,
      this.subtitle,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: _C.selectedBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.bannerBorder),
      ),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _C.iconBoxSelected,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: BldrColorsV2.gold),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _t(15, FontWeight.w700, _C.textPrimary)),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(subtitle!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: _t(12, FontWeight.w400, _C.textSecondary)),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// Mascote HAVOK em anéis dourados (frame 2:80 — 176 pt).
class BldrHavokMascotHero extends StatelessWidget {
  final double size;
  const BldrHavokMascotHero({super.key, this.size = 176});

  @override
  Widget build(BuildContext context) {
    final s = size / 176;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              BldrColorsV2.gold.withValues(alpha: 0.14),
              BldrColorsV2.gold.withValues(alpha: 0),
            ]),
          ),
        ),
        Container(
          width: 134 * s,
          height: 134 * s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _C.card,
            border: Border.all(color: _C.heroRing),
          ),
        ),
        Image.asset(kHavokMascotAsset,
            width: 112 * s,
            height: 112 * s,
            fit: BoxFit.contain,
            excludeFromSemantics: true),
      ]),
    );
  }
}

/// Linha de benefício do frame 2:80.
class BldrOnboardingBenefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const BldrOnboardingBenefit(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _C.benefitIconBox,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: BldrColorsV2.gold),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(15, FontWeight.w600, _C.textPrimary)),
            const SizedBox(height: 2),
            Text(subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _t(12, FontWeight.w400, _C.textSecondary)),
          ],
        ),
      ),
    ]);
  }
}

/// Cartão neutro padrão (#111113, borda #242429).
class BldrOnboardingCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;

  const BldrOnboardingCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 20,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? _C.cardBorder),
      ),
      child: child,
    );
  }
}
