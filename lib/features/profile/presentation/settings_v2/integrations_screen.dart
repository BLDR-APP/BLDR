import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_integrations_v2_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_management_screen.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_presentation.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearables_available_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Configurações > Integrações (Figma 158:129).
///
/// CONECTADAS lista os provedores vinculados (cada linha abre a Universal
/// Connected Wearable Screen, 158:131). DISPONÍVEIS leva a Wearables
/// (158:130). SINCRONIZAÇÃO só aparece com um provedor de sync sob demanda
/// conectado (hoje, WHOOP) e mostra o horário real da última sincronização.
class IntegrationsScreen extends StatefulWidget {
  /// Injeção para testes.
  final DateTime Function()? now;
  const IntegrationsScreen({super.key, this.now});

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen>
    with SwrStateMixin {
  List<WearableIntegration>? _all;
  bool _failed = false;
  bool _syncing = false;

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
        onData: (v) {
          _all = v;
          _failed = false;
        },
        onError: (f, hadData) {
          if (hadData) {
            context.toast.error(f.message, dedupeKey: 'integrations_load');
          } else {
            setState(() => _failed = true);
          }
        },
      );

  Future<void> _push(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) _load();
  }

  Future<void> _sync(WearableIntegration w) async {
    final l = AppLocalizations.of(context);
    setState(() => _syncing = true);
    final error = await WearableActions.sync(w);
    if (!mounted) return;
    setState(() => _syncing = false);
    if (error != null) {
      context.toast.error(error, dedupeKey: 'integrations_sync');
    } else {
      context.toast.success(l.pv2_int_sync_done, dedupeKey: 'integrations_sync');
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            key: const PageStorageKey('integrations_v2'),
            padding: const EdgeInsets.fromLTRB(
                BldrIntegrationsV2.pageX - 8, 0, BldrIntegrationsV2.pageX, 48),
            children: [
              BldrV2PageHeader(
                  title: l.pv2_integrations_title, subtitle: l.pv2_int_subtitle),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _failed && _all == null
                    ? BldrV2ActionCard(
                        icon: TablerIcons.refresh,
                        label: l.pv2_int_retry,
                        subtitle: l.pv2_int_load_error,
                        onTap: () {
                          setState(() => _failed = false);
                          _load();
                        },
                      )
                    : BldrRedacted(
                        loading: _all == null,
                        child: _content(l, _all ?? _placeholder),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l, List<WearableIntegration> all) {
    final ready = _all != null;
    final linked = all.where((w) => w.isLinked).toList();
    final syncable = linked.where((w) => w.canSync).toList();
    final now = (widget.now ?? DateTime.now)();
    final last = syncable
        .map((w) => w.lastSync)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (linked.isNotEmpty) ...[
          BldrV2SectionLabel(l.pv2_int_connected_section),
          for (final w in linked) ...[
            _linkedRow(l, w, ready),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 22),
        ],
        BldrV2SectionLabel(l.pv2_int_available_section),
        BldrIntegrationRowV2(
          key: const ValueKey('integrations_wearables'),
          leading: const BldrWearableIcon(
              'assets/images/v2/icons/wearable_generic.svg'),
          title: l.pv2_int_wearables,
          subtitle: l.pv2_int_wearables_sub,
          status: l.pv2_int_configure,
          onTap: ready ? () => _push(const WearablesAvailableScreen()) : null,
        ),
        if (syncable.isNotEmpty) ...[
          const SizedBox(height: 37),
          BldrV2SectionLabel(l.pv2_int_sync_section),
          _syncCard(l, syncable.first, last, now, ready),
        ],
        const SizedBox(height: 29),
        BldrV2HelperText([l.pv2_int_helper1, l.pv2_int_helper2]),
      ],
    );
  }

  Widget _linkedRow(AppLocalizations l, WearableIntegration w, bool ready) {
    final id = WearableIdentity.of(w.provider);
    return BldrIntegrationRowV2(
      key: ValueKey('integration_${w.provider.name}'),
      leading: BldrWearableIcon(id.asset),
      title: id.name,
      subtitle: id.description(l),
      status: wearableStateLabel(l, w),
      statusHighlighted: w.state == WearableConnectionState.connected,
      linked: true,
      onTap: ready
          ? () => _push(WearableManagementScreen(provider: w.provider))
          : null,
    );
  }

  Widget _syncCard(AppLocalizations l, WearableIntegration w, DateTime? last,
      DateTime now, bool ready) {
    return BldrV2SolidCard(
      background: BldrIntegrationsColorsV2.cardBgSoft,
      border: BldrIntegrationsColorsV2.borderSync,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(TablerIcons.refresh,
                    size: 23, color: BldrIntegrationsColorsV2.accent),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.pv2_int_sync_title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrIntegrationsTextV2.rowTitle),
                      const SizedBox(height: 4),
                      Text(
                          last == null
                              ? l.pv2_int_sync_never
                              : l.pv2_int_sync_ago(
                                  relativeSyncTime(l, last, now)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BldrIntegrationsTextV2.rowSub),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: l.pv2_int_sync_now,
            excludeSemantics: true,
            child: InkWell(
              onTap: ready && !_syncing ? () => _sync(w) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l.pv2_int_sync_now,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BldrIntegrationsTextV2.actionGold),
                      ),
                      _syncing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: BldrIntegrationsColorsV2.accent))
                          : const Icon(TablerIcons.chevron_right,
                              size: 16, color: BldrIntegrationsColorsV2.muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _placeholder = [
    WearableIntegration(
        provider: WearableProvider.whoop,
        state: WearableConnectionState.connected,
        authKind: WearableAuthKind.oauth),
    WearableIntegration(
        provider: WearableProvider.appleHealth,
        state: WearableConnectionState.connected,
        authKind: WearableAuthKind.healthKit),
  ];
}
