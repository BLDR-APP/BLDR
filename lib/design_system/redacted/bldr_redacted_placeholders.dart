import 'package:flutter/material.dart';

import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';

/// Placeholders ESTRUTURAIS de apresentação (Rev 2.1 / C2) para usar DENTRO
/// de [BldrRedacted] quando montar o widget real exigiria entidades de
/// domínio fictícias. Não são outro sistema de loading: só reproduzem a
/// forma (linhas, avatar, cards) da tela que carrega, com o mesmo padding.
///
/// Uso:
/// ```dart
/// BldrRedacted(loading: true, child: BldrRedactedRows(count: 6))
/// ```

/// Formato do elemento à esquerda de cada linha.
enum BldrRedactedLeading { none, avatar, square }

/// Lista de linhas (ex.: notificações, membros, comentários, busca).
class BldrRedactedRows extends StatelessWidget {
  const BldrRedactedRows({
    super.key,
    this.count = 6,
    this.leading = BldrRedactedLeading.avatar,
    this.leadingSize = 40,
    this.padding = EdgeInsets.zero,
    this.rowSpacing = 16,
    this.lines = 2,
    this.scrollable = false,
  });

  final int count;
  final BldrRedactedLeading leading;
  final double leadingSize;
  final EdgeInsetsGeometry padding;
  final double rowSpacing;

  /// Linhas de texto por item (1–3).
  final int lines;

  /// true → [ListView] (ocupa um `Expanded`/corpo); false → [Column].
  final bool scrollable;

  Widget _row() => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != BldrRedactedLeading.none) ...[
            Bone(
              width: leadingSize,
              height: leadingSize,
              borderRadius: BorderRadius.circular(
                  leading == BldrRedactedLeading.avatar ? leadingSize / 2 : 10),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Bone.text(words: 3),
                for (var i = 1; i < lines.clamp(1, 3); i++) ...[
                  const SizedBox(height: 6),
                  const Bone.text(words: 5, fontSize: 12),
                ],
              ],
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) SizedBox(height: rowSpacing),
        _row(),
      ],
    ];
    return scrollable
        ? ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: padding,
            children: items,
          )
        : Padding(
            padding: padding,
            child: Column(mainAxisSize: MainAxisSize.min, children: items),
          );
  }
}

/// Cards empilhados (ex.: listas de desafios, programas, treinos, receitas).
class BldrRedactedCards extends StatelessWidget {
  const BldrRedactedCards({
    super.key,
    this.count = 3,
    this.height = 96,
    this.radius = 16,
    this.spacing = 12,
    this.padding = EdgeInsets.zero,
    this.scrollable = false,
  });

  final int count;
  final double height;
  final double radius;
  final double spacing;
  final EdgeInsetsGeometry padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) SizedBox(height: spacing),
        Bone(
          height: height,
          width: double.infinity,
          borderRadius: BorderRadius.circular(radius),
        ),
      ],
    ];
    return scrollable
        ? ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: padding,
            children: items,
          )
        : Padding(
            padding: padding,
            child: Column(mainAxisSize: MainAxisSize.min, children: items),
          );
  }
}
