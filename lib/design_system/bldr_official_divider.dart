import 'package:flutter/material.dart';

import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Divider oficial do BLDR — espelho de
/// **Assets > BLDR OFFICIAL COMPONENTS > Divider** (node 27:31 do arquivo
/// `i7tNK50cQOCmGJkVQvjLoN`).
///
/// Única divisória permitida em telas novas (regra permanente do CLAUDE.md).
/// Preserva gradiente, cores, opacidade, espessura (0,5 px) e pontas
/// arredondadas; só a largura se adapta ao espaço disponível. Não substituir
/// por `Divider`, `Container` sólido ou `BorderSide`.
class BldrOfficialDivider extends StatelessWidget {
  /// Espaço vertical total ocupado (a linha fica centralizada). Padrão: só a
  /// espessura da linha.
  final double height;

  /// Recuo horizontal opcional, para alinhar com o conteúdo da linha.
  final double indent;
  final double endIndent;

  const BldrOfficialDivider({
    super.key,
    this.height = BldrColorsV2.officialDividerThickness,
    this.indent = 0,
    this.endIndent = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height < BldrColorsV2.officialDividerThickness
            ? BldrColorsV2.officialDividerThickness
            : height,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
          child: const CustomPaint(
            key: ValueKey('bldr-official-divider'),
            painter: _OfficialDividerPainter(),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _OfficialDividerPainter extends CustomPainter {
  const _OfficialDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final y = size.height / 2;
    final paint = Paint()
      ..strokeWidth = BldrColorsV2.officialDividerThickness
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          BldrColorsV2.officialDividerEdge,
          BldrColorsV2.officialDividerCenter,
          BldrColorsV2.officialDividerEdge,
        ],
        stops: [0, BldrColorsV2.officialDividerStop, 1],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
  }

  @override
  bool shouldRepaint(_OfficialDividerPainter oldDelegate) => false;
}
