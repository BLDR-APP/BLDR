import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/presentation/plan_detail_screen.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Rota do detalhe com estado de edição (P-U1) e referências (P-U2).
/// A edição selecionada determina sessões, prescrições, "Como usar" e
/// referências exibidos. [addButtonBuilder] é preenchido pela B6.
class LibraryPlanRoute extends StatefulWidget {
  const LibraryPlanRoute({
    super.key,
    required this.plan,
    this.addButtonBuilder,
  });

  final LibraryPlan plan;
  final Widget Function(BuildContext context, PlanEdition? edition)?
      addButtonBuilder;

  @override
  State<LibraryPlanRoute> createState() => _LibraryPlanRouteState();
}

class _LibraryPlanRouteState extends State<LibraryPlanRoute> {
  late PlanEdition? _edition = widget.plan.defaultEdition;

  static String editionLabel(AppLocalizations l, EditionKind k) => switch (k) {
        EditionKind.adapted => l.wlib_edition_adapted,
        EditionKind.historical => l.wlib_edition_historical,
      };

  Future<void> _pickEdition() async {
    final l = AppLocalizations.of(context);
    final picked = await BldrV2Sheet.show<PlanEdition>(
      context,
      title: l.wlib_editions_title,
      closeLabel: l.wlib_close,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in widget.plan.editions)
              _EditionTile(
                edition: e,
                selected: identical(e, _edition),
                title: editionLabel(l, e.kind),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _edition = picked);
  }

  void _openReferences(List<LibrarySource> sources) {
    final l = AppLocalizations.of(context);
    BldrV2Sheet.show<void>(
      context,
      title: l.wlib_references,
      closeLabel: l.wlib_close,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final s in sources) _SourceTile(source: s),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = widget.plan;
    final hasChoice = plan.editions.length > 1;
    final sources = _edition?.sources ?? const <LibrarySource>[];
    final meta =
        BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400, WlibColors.gold);
    return PlanDetailScreen(
      plan: plan,
      edition: _edition,
      headerExtras: !hasChoice || _edition == null
          ? null
          : (ctx) => [
                const TextSpan(text: ' • '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Semantics(
                    button: true,
                    hint: l.wlib_edition_select_hint,
                    child: InkWell(
                      onTap: _pickEdition,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(editionLabel(l, _edition!.kind),
                              style:
                                  meta.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(width: 2),
                          const Icon(TablerIcons.chevron_down,
                              size: 12, color: WlibColors.gold),
                        ]),
                      ),
                    ),
                  ),
                ),
              ],
      belowHowTo: sources.isEmpty
          ? null
          : Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => _openReferences(sources),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(l.wlib_references,
                          style: BldrTextV2.scale(BldrTextV2.s11,
                              FontWeight.w400, WlibColors.textMuted)),
                      const Icon(TablerIcons.chevron_right,
                          size: 14, color: WlibColors.textMuted),
                    ]),
                  ),
                ),
              ),
            ),
      addButton: widget.addButtonBuilder?.call(context, _edition),
    );
  }
}

class _EditionTile extends StatelessWidget {
  const _EditionTile({
    required this.edition,
    required this.selected,
    required this.title,
  });

  final PlanEdition edition;
  final bool selected;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final usable = edition.isUsable;
    final desc = switch (edition.kind) {
      EditionKind.adapted => l.wlib_edition_adapted_desc,
      EditionKind.historical => l.wlib_edition_historical_desc,
    };
    final fg = usable ? BldrColorsV2.textWhite : WlibColors.textMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        enabled: usable,
        selected: selected,
        child: InkWell(
          onTap: usable ? () => Navigator.of(context).pop(edition) : null,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: selected ? WlibColors.gold : WlibColors.chipBorder),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(TextSpan(children: [
                      TextSpan(
                          text: title,
                          style: BldrTextV2.scale(
                              BldrTextV2.s15, FontWeight.w700, fg)),
                      if (!usable)
                        TextSpan(
                            text: ' • ${l.wlib_edition_unavailable}',
                            style: BldrTextV2.scale(BldrTextV2.s12,
                                FontWeight.w400, WlibColors.textMuted)),
                    ])),
                    const SizedBox(height: 2),
                    Text(desc,
                        style: BldrTextV2.scale(BldrTextV2.s12, FontWeight.w400,
                            WlibColors.textMuted)),
                  ],
                ),
              ),
              if (selected)
                Icon(TablerIcons.check,
                    size: 20,
                    color: WlibColors.gold,
                    semanticLabel: l.wlib_selected),
            ]),
          ),
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.source});
  final LibrarySource source;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kind = switch (source.kind) {
      SourceKind.primary => l.wlib_source_primary,
      SourceKind.secondary => l.wlib_source_secondary,
      SourceKind.editorial => l.wlib_source_editorial_kind,
    };
    final cls = switch (source.classification) {
      SourceClassification.documented => l.wlib_source_documented,
      SourceClassification.editorialReconstruction => l.wlib_source_editorial,
      SourceClassification.bldrAdaptation => l.wlib_source_adaptation,
      SourceClassification.unavailable => l.wlib_source_unavailable,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(source.title,
              style: BldrTextV2.scale(
                  BldrTextV2.s15, FontWeight.w600, BldrColorsV2.textWhite)),
          const SizedBox(height: 2),
          Text('$kind • $cls',
              style: BldrTextV2.scale(
                  BldrTextV2.s12, FontWeight.w400, WlibColors.gold)),
          if (source.url != null)
            Text(source.url!,
                style: BldrTextV2.scale(
                    BldrTextV2.s12, FontWeight.w400, WlibColors.textMuted)),
        ],
      ),
    );
  }
}
