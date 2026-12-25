import 'package:flutter/material.dart';

/// Regra permanente do Design System: todo campo de entrada tem UMA única
/// camada responsável pela decoração (borda, fundo, raio).
///
/// Causa do "campo dentro de campo": o tema global
/// (`AppTheme.darkTheme.inputDecorationTheme`) define `filled: true`,
/// `enabledBorder` e `focusedBorder`. No Flutter, `enabledBorder` e
/// `focusedBorder` têm prioridade sobre `border`, então
/// `InputDecoration(border: InputBorder.none)` NÃO remove o contorno nem o
/// fundo do tema — eles aparecem por dentro do container que já desenha a
/// moldura do campo.
abstract final class BldrInputDecoration {
  /// Para campos cuja moldura é desenhada por fora (container do componente)
  /// ou que são inline sem moldura por desenho. Zera TODAS as bordas e o
  /// fundo herdados do tema; mantém hint, padding, contador, prefixos,
  /// sufixos e mensagens de erro do [base].
  static InputDecoration bare(InputDecoration base) => base.copyWith(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        filled: false,
      );
}
