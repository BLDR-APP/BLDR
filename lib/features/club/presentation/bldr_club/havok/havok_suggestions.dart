import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/design_system/bldr_components.dart';

/// Sugestões de continuação do HAVOK (QA 01 / HAVOK-05).
///
/// Cada chip ocupa no máximo a largura disponível e quebra o texto em até
/// duas linhas com reticências — sem RenderFlex overflow em 320 px, no sheet
/// ou na versão expandida, e com escala de fonte ampliada.
class HavokSuggestions extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  const HavokSuggestions({
    super.key,
    required this.suggestions,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in suggestions)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: BldrChip(
                label: s,
                maxLines: 2,
                onTap: () => onSelected(s),
              ),
            ),
        ],
      ),
    );
  }
}
