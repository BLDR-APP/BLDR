import 'package:flutter/material.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/domain/home/garmin_home_state.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_management_screen.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_garmin_card.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

const garminHomeMetricsSwrKey = 'home/wearable/garmin/metrics';

/// Card Garmin da Home com dados reais (Rev 2.5). Estado da conexão vem do
/// snapshot do [GarminHomeProvider] (`home/wearable/garmin`, sempre
/// revalidado); métricas de `garmin_health_summaries` (últimos 7 dias).
class GarminHomeCardSection extends StatefulWidget {
  final String statusKey;
  final DateTime Function()? now;
  const GarminHomeCardSection(
      {super.key, required this.statusKey, this.now});

  @override
  State<GarminHomeCardSection> createState() => _GarminHomeCardSectionState();
}

class _GarminHomeCardSectionState extends State<GarminHomeCardSection>
    with SwrStateMixin {
  GarminLatestMetrics? _metrics;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final now = (widget.now ?? DateTime.now)();
    swrLoad<List<GarminDailyMetrics>>(
      section: 'garmin_metrics',
      key: garminHomeMetricsSwrKey,
      ttl: SwrTtl.short,
      fetch: () => getIt<GetGarminDailyMetrics>()(
          from: now.subtract(const Duration(days: 7)), to: now),
      onData: (days) {
        _failed = false;
        _metrics = GarminLatestMetrics.from(days);
      },
      onError: (_, hadData) {
        if (!hadData && mounted) setState(() => _failed = true);
      },
    );
  }

  String _footer(AppLocalizations l, GarminCardFooter f, DateTime? last) {
    String two(int v) => v.toString().padLeft(2, '0');
    final t = last?.toLocal();
    final time = t == null ? '' : '${two(t.hour)}:${two(t.minute)}';
    final date = t == null ? '' : '${two(t.day)}/${two(t.month)}';
    return switch (f) {
      GarminCardFooter.updatedToday => l.garmin_status_updated_at(time),
      GarminCardFooter.updatedOn => l.garmin_status_updated_on(date, time),
      GarminCardFooter.awaitingFirstSync => l.garmin_status_awaiting,
      GarminCardFooter.stale => l.garmin_status_stale(date),
      GarminCardFooter.reauthRequired => l.garmin_status_reauth,
      GarminCardFooter.permissionsMissing => l.garmin_status_permissions,
      GarminCardFooter.temporaryError => l.garmin_status_error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final status = swrCache.peek<GarminStatus>(widget.statusKey);
    final now = (widget.now ?? DateTime.now)();
    final state = resolveGarminHomeState(status, now);
    final showMetrics = garminCardShowsMetrics(state);
    final m = showMetrics ? _metrics : null;
    final loading = showMetrics && _metrics == null && !_failed;
    final footer = resolveGarminCardFooter(state,
        lastDataAt: status?.lastDataAt,
        now: now,
        metricsFailed: _failed && _metrics == null);
    return BldrRedacted(
      loading: loading,
      child: BldrGarminCard(
        bodyBattery: m?.bodyBattery,
        restingHr: m?.restingHeartRateBpm,
        sleepScore: m?.sleepScore,
        showToday: footer == GarminCardFooter.updatedToday,
        statusText: _footer(l, footer, status?.lastDataAt),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const WearableManagementScreen(
                provider: WearableProvider.garmin))),
      ),
    );
  }
}
