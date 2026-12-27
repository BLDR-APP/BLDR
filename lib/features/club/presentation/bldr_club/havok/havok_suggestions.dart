import 'package:flutter/material.dart';

import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// "CONTINUAR CONVERSA" (Figma 69:171): lista vertical de largura total,
/// texto em até 2 linhas com reticências e seta dourada. Só aparece abaixo
/// da última resposta; o sheet limpa a lista ao enviar a próxima mensagem.
class HavokSuggestions extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onSelected;
  final String? label;

  const HavokSuggestions({
    super.key,
    required this.suggestions,
    required this.onSelected,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('havok-continue'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Text(label!,
              style: BldrTextV2.scale(BldrTextV2.s11, FontWeight.w600,
                  BldrHavokChatColorsV2.continueLabel,
                  letterSpacing: 0.9)),
          const SizedBox(height: 10),
        ],
        for (var i = 0; i < suggestions.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          HavokV2ContinueButton(
            key: ValueKey('havok-continue-$i'),
            text: suggestions[i],
            onTap: () => onSelected(suggestions[i]),
          ),
        ],
      ],
    );
  }
}
