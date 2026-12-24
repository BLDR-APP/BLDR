import 'package:flutter/painting.dart';

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Tokens LOCAIS da Biblioteca de Treinos, lidos do Figma (8:34, 14:454,
/// 31:251, 27:251). Ficam na feature porque `bldr_tokens.dart` está fora do
/// escopo autorizado da Frente 1; candidatos a promoção para a seção v2.
abstract final class WlibColors {
  static const gold = BldrColorsV2.gold; // #D4AF37
  static const cardBg = Color(0xFF000000);
  static const textMuted = Color(0xFF9A9BA0);
  static const divider = Color(0xFF303030);
  static const dotRing = BldrColorsV2.gold;
  static const devBadgeBg = Color(0x29D4AF37);
}

abstract final class WlibSizes {
  /// Margem lateral do frame (card 348 em 440 → 46).
  static const pageX = 46.0;
  static const cardRadius = 17.0;
  static const cardPadX = 16.0;

  /// Logo 44 no canto do card (Figma 14:332).
  static const logo = 44.0;

  /// Botão de vidro: 29 visual, 44 de alvo.
  static const glassVisual = 29.0;
  static const glassHit = 44.0;

  /// Ponto de sessão: 12 no Figma; 15 para caber a letra em 11.
  static const dot = 15.0;
  static const dotGap = 3.0;
}
