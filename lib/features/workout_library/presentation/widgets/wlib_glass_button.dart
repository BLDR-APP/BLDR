import 'package:flutter/material.dart';
import 'package:ios_liquid_glass/ios_liquid_glass.dart';

import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Botão de vidro da Biblioteca — "Liquid Glass · Regular · Small · Dark"
/// do Figma (8:168 / 8:183).
///
/// Usa o botão oficial do pacote `ios_liquid_glass` (o mesmo material
/// `UIGlassEffect` regular/dark da NavBar v3): vidro nativo no iOS 26+,
/// vidro fosco do pacote (blur, borda fina e reflexo superior) no Android e
/// iOS anteriores. Press com escala e háptico do próprio pacote.
///
/// - Visual 29×29; layout e toque 44×44 (o visual não cresce).
/// - Ícone Tabler branco (`textWhite`), como no Figma.
/// - [showDot]: indicador dourado de filtro ativo (P-U3).
class WlibGlassButton extends StatelessWidget {
  const WlibGlassButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.showDot = false,
    this.forceTier,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool showDot;

  /// Só para testes/renders.
  final GlassTier? forceTier;

  static const style = LiquidGlassStyle(
    nativeVariant: NativeGlassVariant.regular,
    nativeInterfaceStyle: LiquidGlassInterfaceStyle.dark,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: WlibSizes.glassHit,
      child: Center(
        child: LiquidGlassIconButton(
          icon: Icon(icon),
          onPressed: onPressed,
          size: WlibSizes.glassVisual,
          iconSize: WlibSizes.glassIcon,
          iconColor: BldrColorsV2.textWhite,
          style: style,
          semanticLabel: semanticLabel,
          forceTier: forceTier,
          minTapTargetSize: WlibSizes.glassHit,
          badge: showDot
              ? const SizedBox.square(
                  dimension: 6,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: WlibColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
              : null,
          badgeOffset: const Offset(-3, 3),
        ),
      ),
    );
  }
}
