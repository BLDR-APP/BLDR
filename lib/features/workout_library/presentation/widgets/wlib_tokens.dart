import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Tokens LOCAIS da Biblioteca de Treinos, lidos do Figma (8:34, 14:454,
/// 31:251, 27:251). Ficam na feature porque `bldr_tokens.dart` está fora do
/// escopo autorizado da Frente 1; candidatos a promoção para a seção v2.
abstract final class WlibColors {
  static const gold = BldrColorsV2.gold; // #D4AF37
  static const cardBg = Color(0xFF000000);
  static const textMuted = Color(0xFF9A9BA0);
  static const dotRing = BldrColorsV2.gold;
  static const devBadgeBg = Color(0x29D4AF37);

  /// Divider oficial (BLDR OFFICIAL COMPONENTS 27:31): #353535 0% →
  /// #D4AF37 em 49% → #353535 0%, traço 1, pontas arredondadas.
  static const dividerEdge = Color(0x00353535);
  static const dividerCenter = BldrColorsV2.gold;

  // Popover de filtros (Figma 16:46).
  static const popoverBorder = Color(0xFFC9A227);
  static const popoverRule = Color(0xFF303030);
  static const popoverText = Color(0xFFF5F5F5);
  static const popoverMuted = Color(0xFF9B9B9B);
  static const chipBorder = Color(0xFF383838);
  static const chipText = Color(0xFFC4C4C4);
  static const clearBorder = Color(0xFF555555);
  static const scrim = Color(0x66000000);
}

abstract final class WlibSizes {
  /// Margem lateral do frame (card 348 em 440 → 46); proporcional abaixo
  /// de 440 (CLAUDE.md: em telas menores adapta proporcionalmente).
  static const pageXFrame = 46.0;
  static double pageX(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return w >= 440 ? pageXFrame : pageXFrame * w / 440;
  }

  static const cardRadius = 17.0;
  static const cardPadX = 16.0;

  /// Monograma BL/DR (Figma 14:332): caixa 44 no canto; desenho ~18 de
  /// altura, centrado em (−24, 20) a partir do canto superior direito.
  static const logoBox = 44.0;
  static const logoMark = 18.0;
  static const logoTop = 11.0;
  static const logoRight = 15.0;

  /// Botão de vidro: 29 visual, 44 de alvo.
  static const glassVisual = 29.0;
  static const glassHit = 44.0;
  static const glassIcon = 24.0; // tabler 24 no Figma

  /// Ponto de sessão: 12 no Figma; 14 para caber a letra em 11.
  static const dot = 14.0;
  static const dotGap = 2.0;

  // Popover de filtros (Figma 16:46).
  static const popoverWidth = 342.0;
  static const popoverRadius = 24.0;
  static const chipHeight = 29.0;
  static const chipRadius = 20.0;
  static const dayChipWidth = 53.0;
  static const actionHeight = 39.0;
  static const radio = 14.0;

  // Detalhe (Figma 27:251 / 31:251).
  static const detailPageX = 53.0; // card 333 em 440
  static const sessionRadius = 18.0;
  static const sessionLetter = 30.0;
  static const howToRadius = 16.0;
  static const mediaW = 28.0;
  static const mediaH = 24.0;
  static const mediaRadius = 7.0;
  static const mediaGap = 4.0;
  static const headerLogo = 22.0; // caixa 55 no Figma
  static const addButtonW = 265.0;
  static const addButtonH = 52.0;
  static const addButtonRadius = 20.0;

  /// Rolagem a partir da qual o botão flutuante aparece (e fica).
  static const addButtonThreshold = 120.0;
}
