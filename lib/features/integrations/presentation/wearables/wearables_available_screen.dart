import 'package:flutter/material.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_integrations_v2_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_management_screen.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_presentation.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Wearables disponíveis (Figma 158:130): provedores ainda não vinculados.
/// Polar, COROS e Fitbit ficam "Em breve" e não navegam (sem conexão
/// fictícia).
class WearablesAvailableScreen extends StatefulWidget {
  const WearablesAvailableScreen({super.key});

  @override
  State<WearablesAvailableScreen> createState() =>
      _WearablesAvailableScreenState();
}

class _WearablesAvailableScreenState extends State<WearablesAvailableScreen>
    with SwrStateMixin {
  List<WearableIntegration>? _all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() => swrLoad<List<WearableIntegration>>(
        section: 'wearables',
        key: wearablesSwrKey,
        ttl: SwrTtl.realtime,
        force: true,
        fetch: fetchWearables,
        onData: (v) => _all = v,
        onError: (f, _) =>
            context.toast.error(f.message, dedupeKey: 'wearables_load'),
      );

  Future<void> _open(WearableIntegration w) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => WearableManagementScreen(provider: w.provider)));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = (_all ?? _placeholder)
        .where((w) =>
            !w.isLinked && w.state != WearableConnectionState.unavailable)
        .toList();
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            key: const PageStorageKey('wearables_available'),
            padding: const EdgeInsets.fromLTRB(
                BldrIntegrationsV2.pageX - 8, 0, BldrIntegrationsV2.pageX, 48),
            children: [
              BldrV2PageHeader(
                  title: l.pv2_int_wearables, subtitle: l.pv2_wear_subtitle),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: BldrRedacted(
                  loading: _all == null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BldrV2SectionLabel(l.pv2_int_available_section),
                      for (final w in items) ...[
                        _row(l, w),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 26),
                      BldrV2HelperText([l.pv2_wear_helper1, l.pv2_wear_helper2]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l, WearableIntegration w) {
    final id = WearableIdentity.of(w.provider);
    final soon = w.state == WearableConnectionState.comingSoon;
    final pending = soon || w.state == WearableConnectionState.setupPending;
    return BldrIntegrationRowV2(
      key: ValueKey('wearable_${w.provider.name}'),
      leading: BldrWearableIcon(id.asset, size: 25),
      title: id.name,
      subtitle: id.description(l),
      status: pending ? wearableStateLabel(l, w) : null,
      showChevron: !soon,
      onTap: soon || _all == null ? null : () => _open(w),
    );
  }

  static const _placeholder = [
    WearableIntegration(
        provider: WearableProvider.garmin,
        state: WearableConnectionState.disconnected,
        authKind: WearableAuthKind.none),
    WearableIntegration(
        provider: WearableProvider.polar,
        state: WearableConnectionState.comingSoon,
        authKind: WearableAuthKind.none),
    WearableIntegration(
        provider: WearableProvider.coros,
        state: WearableConnectionState.comingSoon,
        authKind: WearableAuthKind.none),
    WearableIntegration(
        provider: WearableProvider.fitbit,
        state: WearableConnectionState.comingSoon,
        authKind: WearableAuthKind.none),
  ];
}
