import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_filter.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/library_plan_route.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/library_plan_card.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_import_button.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_filter_popover.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_glass_button.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Biblioteca de Treinos — tela principal (Figma 8:34).
///
/// Substitui a antiga "Biblioteca BLDR" no mesmo item do menu do FAB.
/// Dados via [GetLibraryPlans]; em release o catálogo é vazio ("Em breve")
/// até a Frente 2.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.onOpenPlan});

  /// Abre o detalhe (B4). Null = sem navegação ainda.
  final void Function(LibraryPlan plan)? onOpenPlan;

  static const cacheKey = 'workout_library/catalog';

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SwrStateMixin {
  List<LibraryPlan>? _plans;
  bool _error = false;
  LibraryFilter _filter = LibraryFilter.none;

  /// Fichas já importadas nesta sessão (só exibição na Biblioteca).
  final Set<String> _added = {};

  Future<void> _openFilter(BuildContext anchor) async {
    final next = await showWlibFilterPopover(anchor, current: _filter);
    if (next != null && mounted) setState(() => _filter = next);
  }

  Future<void> _openDetail(LibraryPlan plan) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => LibraryPlanRoute(
              plan: plan,
              addButtonBuilder: (ctx, edition) => WlibImportButton(
                plan: plan,
                edition: edition,
                onImported: () {
                  if (mounted) setState(() => _added.add(plan.id));
                },
              ),
            )));
  }

  void _clearFilter() => setState(() => _filter = LibraryFilter.none);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({bool force = false}) {
    swrLoad<List<LibraryPlan>>(
      section: 'catalog',
      key: LibraryScreen.cacheKey,
      fetch: () => getIt<GetLibraryPlans>()(),
      ttl: SwrTtl.medium,
      force: force,
      onData: (p) {
        _plans = p;
        _error = false;
      },
      onError: (f, hadData) {
        if (!mounted) return;
        if (hadData) {
          context.toast.error(f.message, onRetry: () => _load(force: true));
        } else {
          setState(() => _error = true);
        }
      },
    );
  }

  void _retry() {
    setState(() => _error = false);
    _load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loading = _plans == null && !_error;
    final plans = _plans ?? _placeholder;
    final view = FilterLibraryPlans.apply(plans, _filter);

    return Scaffold(
      backgroundColor: BldrColorsV2.bg,
      body: BldrBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            key: const PageStorageKey('workout_library/scroll'),
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Header(title: l.wlib_title)),
              if (_error)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Message(
                    icon: TablerIcons.wifi_off,
                    title: l.wlib_error_title,
                    body: l.wlib_error_body,
                    action: l.wlib_retry,
                    onAction: _retry,
                  ),
                )
              else if (!loading && plans.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Message(
                    icon: TablerIcons.books,
                    title: l.wlib_empty_title,
                    body: l.wlib_empty_body,
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: BldrRedacted(
                    loading: loading,
                    child: _Subtitle(
                      view: view,
                      filterActive: _filter.isActive,
                      onFilter: loading ? null : _openFilter,
                    ),
                  ),
                ),
                if (!loading && view.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Message(
                      icon: TablerIcons.filter_off,
                      title: l.wlib_no_results_title,
                      body: l.wlib_no_results_body,
                      action: l.wlib_clear_filters,
                      onAction: _clearFilter,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        WlibSizes.pageX(context),
                        0,
                        WlibSizes.pageX(context),
                        24 + MediaQuery.paddingOf(context).bottom),
                    sliver: SliverToBoxAdapter(
                      child: BldrRedacted(
                        loading: loading,
                        child: _Sections(
                          view: view,
                          added: _added,
                          onOpen: loading
                              ? null
                              : (widget.onOpenPlan ?? _openDetail),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          WlibSizes.pageX(context) -
              (WlibSizes.glassHit - WlibSizes.glassVisual) / 2,
          8,
          WlibSizes.pageX(context),
          0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WlibSizes.glassHit),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: WlibGlassButton(
                icon: TablerIcons.chevron_left,
                semanticLabel: l.wlib_back,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: WlibSizes.glassHit),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: BldrTextV2.scale(
                      BldrTextV2.s13, FontWeight.w600, WlibColors.gold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({
    required this.view,
    required this.filterActive,
    required this.onFilter,
  });

  final LibraryView view;
  final bool filterActive;
  final void Function(BuildContext anchor)? onFilter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final counter = filterActive
        ? l.wlib_count_filtered(view.visible, view.total)
        : l.wlib_count_available(view.total);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          WlibSizes.pageX(context),
          10,
          WlibSizes.pageX(context) -
              (WlibSizes.glassHit - WlibSizes.glassVisual) / 2,
          10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.wlib_subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrTextV2.scale(
                      BldrTextV2.s13, FontWeight.w700, BldrColorsV2.textWhite),
                ),
                const SizedBox(height: 2),
                Text(
                  counter,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrTextV2.scale(
                      BldrTextV2.s11, FontWeight.w400, WlibColors.textMuted),
                ),
              ],
            ),
          ),
          Builder(
            builder: (anchor) => WlibGlassButton(
              icon: TablerIcons.adjustments_alt,
              semanticLabel:
                  filterActive ? l.wlib_filter_active : l.wlib_filter_button,
              showDot: filterActive,
              onPressed: () => onFilter?.call(anchor),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sections extends StatelessWidget {
  const _Sections(
      {required this.view, required this.onOpen, this.added = const {}});
  final LibraryView view;
  final Set<String> added;
  final void Function(LibraryPlan plan)? onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final children = <Widget>[];
    var first = true;
    for (final entry in view.sections.entries) {
      children.add(Padding(
        padding: EdgeInsets.only(top: first ? 0 : 10, bottom: 6),
        child: Row(
          children: [
            Semantics(
              header: true,
              child: Text(
                switch (entry.key) {
                  LibraryCollection.classic => l.wlib_section_classic,
                  LibraryCollection.goat => l.wlib_section_goat,
                  LibraryCollection.home => l.wlib_section_home,
                },
                style: BldrTextV2.scale(
                    BldrTextV2.s11, FontWeight.w700, BldrColorsV2.textWhite),
              ),
            ),
            if (first) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.wlib_tap_hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: BldrTextV2.scale(
                      BldrTextV2.s11, FontWeight.w400, WlibColors.textMuted),
                ),
              ),
            ],
          ],
        ),
      ));
      for (final p in entry.value) {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: LibraryPlanCard(
            plan: p,
            added: added.contains(p.id),
            onTap: onOpen == null ? null : () => onOpen!(p),
          ),
        ));
      }
      first = false;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: WlibSizes.pageX(context)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: WlibColors.gold),
          const SizedBox(height: 12),
          Text(title,
              textAlign: TextAlign.center,
              style: BldrTextV2.scale(
                  BldrTextV2.s15, FontWeight.w700, BldrColorsV2.textWhite)),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: BldrTextV2.scale(
                  BldrTextV2.s12, FontWeight.w400, WlibColors.textMuted)),
          if (action != null) ...[
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: WlibColors.gold),
                shape: const StadiumBorder(),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
              child: Text(action!.toUpperCase(),
                  style: BldrTextV2.scale(
                      BldrTextV2.s12, FontWeight.w700, WlibColors.gold)),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

/// Placeholder constante e inerte do skeleton (não é fixture: existe em
/// release, nunca é exibido como dado).
const _phSession =
    LibrarySession(key: 'A', name: '', estimatedMinutes: 0, exercises: []);
LibraryPlan _ph(String id, LibraryCollection c, List<String> keys) =>
    LibraryPlan(
      id: id,
      collection: c,
      title: 'Ficha da biblioteca',
      description:
          'Descrição da ficha com duas linhas de texto para o esqueleto.',
      goal: LibraryGoal.hypertrophy,
      level: LibraryLevel.intermediate,
      equipment: LibraryEquipment.gym,
      pattern: const WeeklyPattern(daysPerWeek: 3),
      estimatedMinutes: 50,
      editions: [
        PlanEdition(
          kind: EditionKind.adapted,
          status: EditionStatus.available,
          version: '',
          sessions: [
            for (final k in keys)
              LibrarySession(
                  key: k,
                  name: '',
                  estimatedMinutes: 0,
                  exercises: _phSession.exercises),
          ],
        ),
      ],
    );

final _placeholder = [
  _ph('ph1', LibraryCollection.classic, ['A', 'B', 'C']),
  _ph('ph2', LibraryCollection.classic, ['A', 'B', 'C']),
  _ph('ph3', LibraryCollection.classic, ['A', 'B', 'C', 'D']),
  _ph('ph4', LibraryCollection.goat, ['A', 'B']),
];
