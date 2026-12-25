import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bldr_fitness/core/providers/locale_provider.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Sheet de Idioma (Figma 158:126). Mesma lógica do seletor anterior:
/// `LocaleProvider.setLocale`. O italiano continua marcado "Em breve" como no
/// legado (decisão de produto pendente — ver PARIDADE_FUNCIONAL).
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  static Future<void> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BldrV2Sheet.show<void>(
      context,
      title: l10n.pv2_lang_title,
      subtitle: l10n.pv2_lang_subtitle,
      child: const LanguageSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = context.watch<LocaleProvider>().locale.languageCode;
    final options = [
      ('pt', 'Português', true),
      ('en', 'English', true),
      ('it', 'Italiano', false),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0)
            const Divider(
                height: 1,
                thickness: 0.6,
                color: BldrProfileColorsV2.sheetDivider),
          _LanguageRow(
            name: options[i].$2,
            selected: current == options[i].$1,
            badge: options[i].$3 ? null : l10n.language_soon_badge,
            onTap: options[i].$3
                ? () => context
                    .read<LocaleProvider>()
                    .setLocale(Locale(options[i].$1))
                : null,
          ),
        ],
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  final String name;
  final bool selected;
  final String? badge;
  final VoidCallback? onTap;

  const _LanguageRow({
    required this.name,
    required this.selected,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 62),
          child: Row(
            children: [
              Expanded(
                child: Opacity(
                  opacity: onTap == null ? 0.45 : 1,
                  child: Text(name, style: BldrProfileTextV2.toggleTitle),
                ),
              ),
              if (badge != null) ...[
                Text(badge!, style: BldrProfileTextV2.rowSub),
                const SizedBox(width: 12),
              ],
              Container(
                width: 20,
                height: 20,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? BldrColorsV2.goldBright
                        : BldrProfileColorsV2.muted,
                    width: 1.4,
                  ),
                ),
                child: selected
                    ? const DecoratedBox(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: BldrColorsV2.goldBright))
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
