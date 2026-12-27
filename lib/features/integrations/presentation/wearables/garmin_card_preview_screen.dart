import 'package:flutter/material.dart';

import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_integrations_v2_components.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_garmin_card.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Preview do card Garmin para aprovação visual (Ajuste Pontual 01).
///
/// Só existe em build de QA com `--dart-define=GARMIN_CARD_PREVIEW=true`
/// (constante de compilação: a versão pública não tem a entrada). Usa só
/// fixtures locais deste arquivo — nada vai ao Supabase, ao HAVOK ou ao BAE,
/// e não depende de `GARMIN_SIMULATION_MODE`.
const garminCardPreviewEnabled = bool.fromEnvironment('GARMIN_CARD_PREVIEW');

/// Fixtures sintéticas (exclusivas do preview).
class GarminCardPreviewFixture {
  final String Function(AppLocalizations) label;
  final int? bodyBattery;
  final int? restingHr;
  final int? sleepScore;
  final String Function(AppLocalizations) status;
  final bool showToday;
  const GarminCardPreviewFixture(this.label, this.status,
      {this.bodyBattery, this.restingHr, this.sleepScore, this.showToday = false});
}

final garminCardPreviewFixtures = <GarminCardPreviewFixture>[
  GarminCardPreviewFixture((l) => l.garmin_preview_full,
      (l) => l.garmin_status_updated_at('07:42'),
      bodyBattery: 72, restingHr: 54, sleepScore: 81, showToday: true),
  GarminCardPreviewFixture((l) => l.garmin_preview_partial,
      (l) => l.garmin_status_updated_at('07:42'),
      bodyBattery: 64, showToday: true),
  GarminCardPreviewFixture(
      (l) => l.garmin_preview_empty, (l) => l.garmin_status_awaiting),
  GarminCardPreviewFixture(
      (l) => l.garmin_preview_syncing, (l) => l.garmin_status_syncing),
  GarminCardPreviewFixture(
      (l) => l.garmin_preview_error, (l) => l.garmin_status_error),
  GarminCardPreviewFixture((l) => l.garmin_preview_permissions,
      (l) => l.garmin_status_permissions),
];

class GarminCardPreviewScreen extends StatelessWidget {
  const GarminCardPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            key: const PageStorageKey('garmin_card_preview'),
            padding: const EdgeInsets.fromLTRB(
                BldrIntegrationsV2.pageX - 8, 0, BldrIntegrationsV2.pageX, 48),
            children: [
              BldrV2PageHeader(
                  title: l.garmin_preview_title, subtitle: l.garmin_preview_note),
              for (final f in garminCardPreviewFixtures) ...[
                const SizedBox(height: 24),
                BldrV2SectionLabel(f.label(l)),
                BldrGarminCard(
                  bodyBattery: f.bodyBattery,
                  restingHr: f.restingHr,
                  sleepScore: f.sleepScore,
                  showToday: f.showToday,
                  statusText: f.status(l),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
