import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ios_liquid_glass/ios_liquid_glass.dart';

import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Botão de vidro LOCAL da Biblioteca (Liquid Glass Regular Small do Figma).
///
/// - Visual 29×29; área de toque 44×44 (centralizada, sem crescer o visual).
/// - iOS com vidro nativo: `LiquidGlassSurface`. Android/sem suporte:
///   fallback com blur + gradiente dos tokens da NavBar v3 (mesma receita,
///   sem alterar a NavBar).
/// - [showDot]: indicador dourado de filtro ativo (P-U3).
class WlibGlassButton extends StatelessWidget {
  const WlibGlassButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.showDot = false,
    this.forceFallback = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool showDot;

  /// Só para testes/renders: força o fallback do Android.
  final bool forceFallback;

  @override
  Widget build(BuildContext context) {
    const v = WlibSizes.glassVisual;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox.square(
          dimension: WlibSizes.glassHit,
          child: Center(
            child: SizedBox.square(
              dimension: v,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: _glass()),
                  Center(
                    child: Icon(icon,
                        size: 20, color: BldrColorsV2.textWhite),
                  ),
                  if (showDot)
                    const Positioned(
                      top: 0,
                      right: 0,
                      child: SizedBox.square(
                        dimension: 6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: WlibColors.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glass() {
    const radius = WlibSizes.glassVisual / 2;
    if (!forceFallback && LiquidGlassPlatform.supportsNativeGlass) {
      return const LiquidGlassSurface(
        borderRadius: radius,
        style: LiquidGlassStyle(
          nativeInterfaceStyle: LiquidGlassInterfaceStyle.dark,
        ),
      );
    }
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [BldrColorsV2.navGlassSheen, BldrColorsV2.navGlassTint],
            ),
            border: Border.all(color: BldrColorsV2.navGlassEdge, width: 0.5),
          ),
        ),
      ),
    );
  }
}
