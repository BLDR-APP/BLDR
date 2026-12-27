import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/bldr_workout_v2_components.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_run_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/match_tracker_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/round_timer_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/trackers/tracker_storage.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_agenda_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_evolution_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_routes_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_format.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Esportes HUB v2 (Figma 27:1970) — conteúdo da aba Esportes do Workout
/// HUB. O acesso (BLDR CLUB) já foi decidido pelo WorkoutsScreen.
class SportsHubV2 extends StatefulWidget {
  /// Troca de aba Treino/Esportes (o WorkoutsScreen aplica o gating).
  final ValueChanged<int> onHubTab;
  const SportsHubV2({super.key, required this.onHubTab});

  static const double px = 27;

  @override
  State<SportsHubV2> createState() => _SportsHubV2State();
}

class _SportsHubV2State extends State<SportsHubV2> {
  SportKind _modality = SportKind.run;

  @override
  void initState() {
    super.initState();
    _restoreModality();
  }

  // A última modalidade escolhida (já salva localmente pelo BLDR RUN).
  Future<void> _restoreModality() async {
    final saved = await TrackerStorage.getRunModality();
    final k = switch (saved) {
      'caminhada' || 'walk' => SportKind.walk,
      'ciclismo' || 'ride' => SportKind.ride,
      _ => SportKind.run,
    };
    if (mounted) setState(() => _modality = k);
  }

  Future<void> _chooseModality() async {
    final f = SportsFormat(context);
    final picked = await BldrV2Sheet.show<SportKind>(
      context,
      title: f.l10n.sport2_modality_sheet_title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final k in const [SportKind.run, SportKind.walk, SportKind.ride])
            BldrV2SheetOption(
              icon: SportsIcons.kind(k),
              label: f.kind(k),
              subtitle: k == _modality ? f.startLabel(k) : null,
              onTap: () => Navigator.of(context).pop(k),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _modality = picked);
    await TrackerStorage.saveRunModality(picked.db);
  }

  void _push(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = SportsFormat(context);
    final top = MediaQuery.viewPaddingOf(context).top;
    return ColoredBox(
      color: BldrColorsV2.bg,
      child: CustomScrollView(
        key: const PageStorageKey('sports-hub-v2'),
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(SportsHubV2.px, top + 8, SportsHubV2.px, 0),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                height: 49,
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: BldrHubTabs(
                            labels: [l10n.hub_tab_workout, l10n.hub_tab_sports],
                            selected: 1,
                            onChanged: widget.onHubTab,
                          ),
                        ),
                      ),
                    ),
                    BldrGoldCircleButton(
                      icon: TablerIcons.search,
                      semanticLabel: l10n.sport2_search_hint,
                      onTap: () => _push(const SportsActivitiesScreen(openSearch: true)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(SportsHubV2.px, 6, SportsHubV2.px, 0),
            sliver: SliverList.list(children: [
              Text(l10n.sport2_tagline,
                  textAlign: TextAlign.center, style: BldrSportsTextV2.tagline),
              const SizedBox(height: 1),
              Text(l10n.sport2_hub_subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: BldrSportsTextV2.subtitle),
              const SizedBox(height: 28),
              BldrSportsHeroCard(
                label: l10n.sport2_outdoor_label,
                caption: l10n.sport2_run_caption,
                modalityLabel: f.kind(_modality),
                modalitySemantics: '${l10n.sport2_modality_choose}: ${f.kind(_modality)}',
                onModality: _chooseModality,
                ctaLabel: f.startLabel(_modality),
                onStart: () => _push(SportsRunScreen(kind: _modality)),
              ),
              const SizedBox(height: 41),
              BldrSportSectionHeader(
                title: l10n.sport2_more_sports,
                actionLabel: l10n.sport2_explore,
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: BldrSportToolCard(
                      icon: TablerIcons.clock_hour_3,
                      title: l10n.sport2_kind_rounds,
                      caption: l10n.sport2_round_caption,
                      onTap: () => _push(const RoundTimerScreen()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BldrSportToolCard(
                      icon: TablerIcons.trophy,
                      title: l10n.sport2_kind_match,
                      caption: l10n.sport2_match_caption,
                      onTap: () => _push(const MatchTrackerScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const BldrOfficialDivider(),
              const SizedBox(height: 10),
              BldrSportSectionHeader(
                title: l10n.sport2_your_activities,
                caption: l10n.sport2_your_activities_caption,
                titleStyle: BldrSportsTextV2.sectionSmall,
                arrow: true,
                onTap: () => _push(const SportsActivitiesScreen()),
              ),
              const SizedBox(height: 6),
              const BldrOfficialDivider(),
              const SizedBox(height: 20),
              BldrSportSectionHeader(title: l10n.sport2_explore_more),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: BldrSportExploreTile(
                      icon: TablerIcons.calendar_event,
                      title: l10n.sport2_agenda,
                      caption: l10n.sport2_agenda_caption,
                      onTap: () => _push(const SportsAgendaScreen()),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: BldrSportExploreTile(
                      icon: TablerIcons.route,
                      title: l10n.sport2_routes,
                      caption: l10n.sport2_routes_caption,
                      onTap: () => _push(const SportsRoutesScreen()),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: BldrSportExploreTile(
                      icon: TablerIcons.chart_bar,
                      title: l10n.sport2_stats,
                      caption: l10n.sport2_stats_caption,
                      onTap: () => _push(const SportsEvolutionScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BldrSpacing.navClearance + 16),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Ícones Tabler por modalidade (seletor, agenda, listas).
abstract final class SportsIcons {
  static IconData kind(SportKind k) => switch (k) {
        SportKind.run => TablerIcons.run,
        SportKind.walk => TablerIcons.walk,
        SportKind.ride => TablerIcons.bike,
        SportKind.rounds => TablerIcons.clock_hour_3,
        SportKind.match => TablerIcons.trophy,
      };
}
