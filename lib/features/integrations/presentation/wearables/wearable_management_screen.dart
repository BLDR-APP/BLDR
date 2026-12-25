import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_integrations_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/apple_health_expand_sheet.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_presentation.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Universal Connected Wearable Screen (Figma 158:131).
///
/// Decisão oficial de produto: o frame desenhado com o WHOOP é o template
/// ÚNICO de gerenciamento de wearables. WHOOP, Garmin, Apple Health e os
/// próximos provedores usam esta mesma tela; o que muda vem do
/// [WearableIntegration] (estado real, dados, capacidades) e da
/// [WearableIdentity] (nome, ícone, descrição).
class WearableManagementScreen extends StatefulWidget {
  final WearableProvider provider;

  /// Injeção para testes (relógio da "última sincronização").
  final DateTime Function()? now;

  const WearableManagementScreen(
      {super.key, required this.provider, this.now});

  @override
  State<WearableManagementScreen> createState() =>
      _WearableManagementScreenState();
}

enum _Busy { none, connecting, disconnecting, syncing }

class _WearableManagementScreenState extends State<WearableManagementScreen>
    with SwrStateMixin {
  WearableIntegration? _w;
  bool _failed = false;
  _Busy _busy = _Busy.none;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    // Estado de conexão é operacional: sempre revalida.
    swrLoad<List<WearableIntegration>>(
      section: 'wearables',
      key: wearablesSwrKey,
      ttl: SwrTtl.realtime,
      force: true,
      fetch: fetchWearables,
      onData: (list) {
        _failed = false;
        _w = list.firstWhere((w) => w.provider == widget.provider);
      },
      onError: (f, hadData) {
        if (hadData) {
          context.toast.error(f.message, dedupeKey: 'wearable_load');
        } else {
          setState(() => _failed = true);
        }
      },
    );
  }

  Future<void> _run(_Busy kind, Future<String?> Function() action) async {
    setState(() => _busy = kind);
    final error = await action();
    if (!mounted) return;
    setState(() => _busy = _Busy.none);
    if (error != null) {
      context.toast.error(error, dedupeKey: 'wearable_action');
    } else if (kind == _Busy.syncing) {
      context.toast.success(AppLocalizations.of(context).pv2_int_sync_done,
          dedupeKey: 'wearable_action');
    }
    _load();
  }

  Future<void> _disconnect(WearableIntegration w) async {
    if (!await WearableActions.confirmDisconnect(context, w) || !mounted) {
      return;
    }
    await _run(_Busy.disconnecting, () => WearableActions.disconnect(w));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final id = WearableIdentity.of(widget.provider);
    final w = _w;
    final placeholder = WearableIntegration(
      provider: widget.provider,
      state: WearableConnectionState.connected,
      authKind: WearableAuthKind.none,
      data: const [
        WearableDataItem(WearableDataKind.activities, granted: true),
        WearableDataItem(WearableDataKind.heartRate, granted: true),
      ],
    );
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            key: const PageStorageKey('wearable_management'),
            padding: const EdgeInsets.fromLTRB(
                BldrIntegrationsV2.pageX - 8, 0, BldrIntegrationsV2.pageX, 48),
            children: [
              BldrV2PageHeader(title: id.name, subtitle: l.pv2_wear_manage_sub),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _failed && w == null
                    ? _error(l)
                    : BldrRedacted(
                        loading: w == null,
                        child: _content(l, id, w ?? placeholder,
                            interactive: w != null),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _error(AppLocalizations l) => BldrV2ActionCard(
        icon: TablerIcons.refresh,
        label: l.pv2_int_retry,
        subtitle: l.pv2_int_load_error,
        onTap: () {
          setState(() => _failed = false);
          _load();
        },
      );

  Widget _content(AppLocalizations l, WearableIdentity id, WearableIntegration w,
      {required bool interactive}) {
    final health = w.authKind == WearableAuthKind.healthKit;
    final now = (widget.now ?? DateTime.now)();
    final note = _note(l, w);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summary(l, id, w, now),
        const SizedBox(height: 37),
        if (w.data.isNotEmpty) ...[
          BldrV2SectionLabel(health
              ? l.pv2_wear_permissions_section
              : l.pv2_wear_data_section),
          _dataCard(l, w),
          const SizedBox(height: 36),
        ],
        if (w.isLinked && w.canSync) ...[
          BldrV2SectionLabel(l.pv2_int_sync_section),
          BldrV2ActionCard(
            icon: TablerIcons.refresh,
            label: l.pv2_int_sync_now,
            showChevron: true,
            busy: _busy == _Busy.syncing,
            onTap: interactive && _busy == _Busy.none
                ? () => _run(_Busy.syncing, () => WearableActions.sync(w))
                : null,
          ),
          const SizedBox(height: 36),
        ],
        if (note != null) ...[
          Text(note, style: BldrIntegrationsTextV2.rowSub),
          const SizedBox(height: 24),
        ],
        ..._connection(l, id, w, interactive),
      ],
    );
  }

  Widget _summary(AppLocalizations l, WearableIdentity id,
      WearableIntegration w, DateTime now) {
    final highlighted = w.state == WearableConnectionState.connected;
    final sync = w.lastSync;
    return BldrV2SolidCard(
      background: Colors.transparent,
      border: highlighted
          ? BldrIntegrationsColorsV2.accent
          : BldrIntegrationsColorsV2.borderNeutral,
      radius: BldrIntegrationsV2.summaryRadius,
      minHeight: 112,
      padding: const EdgeInsets.fromLTRB(20, 22, 18, 22),
      child: Row(
        children: [
          BldrWearableIcon(id.asset, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(id.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrIntegrationsTextV2.summaryName),
                const SizedBox(height: 6),
                Text(wearableStateLabel(l, w),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: highlighted
                        ? BldrIntegrationsTextV2.rowStatus
                        : BldrIntegrationsTextV2.rowStatusMuted),
                const SizedBox(height: 8),
                Text(
                    sync != null
                        ? l.pv2_int_sync_ago(relativeSyncTime(l, sync, now))
                        : id.description(l),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrIntegrationsTextV2.rowSub),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataCard(AppLocalizations l, WearableIntegration w) {
    final rows = <Widget>[];
    for (var i = 0; i < w.data.length; i++) {
      final item = w.data[i];
      if (i > 0) rows.add(const BldrOfficialDivider(height: 17));
      rows.add(Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(wearableDataTitle(l, item.kind),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrIntegrationsTextV2.itemTitle),
                const SizedBox(height: 2),
                Text(
                    item.granted == null && w.isLinked
                        ? l.pv2_wear_unknown
                        : wearableDataSub(l, item.kind),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrIntegrationsTextV2.rowSub),
              ],
            ),
          ),
          SizedBox(
            width: 20,
            child: item.granted == true
                ? const Icon(TablerIcons.check,
                    size: 16, color: BldrIntegrationsColorsV2.accent)
                : item.granted == false
                    ? const Icon(TablerIcons.minus,
                        size: 16, color: BldrIntegrationsColorsV2.muted)
                    : null,
          ),
        ],
      ));
    }
    return BldrV2SolidCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(children: rows),
    );
  }

  String? _note(AppLocalizations l, WearableIntegration w) {
    final health = w.authKind == WearableAuthKind.healthKit;
    return switch (w.state) {
      WearableConnectionState.setupPending => l.pv2_wear_setup_note,
      WearableConnectionState.partialPermissions => l.pv2_wear_partial_note,
      WearableConnectionState.comingSoon => l.pv2_wear_soon_note,
      WearableConnectionState.connected when health =>
        l.pv2_wear_health_read_note,
      WearableConnectionState.connected
          when w.provider == WearableProvider.garmin =>
        l.pv2_wear_push_note,
      _ => null,
    };
  }

  List<Widget> _connection(AppLocalizations l, WearableIdentity id,
      WearableIntegration w, bool interactive) {
    final idle = interactive && _busy == _Busy.none;
    final health = w.authKind == WearableAuthKind.healthKit;
    final Widget? action;
    if (health && w.isLinked) {
      // HealthKit: o BLDR não revoga permissões; só o iOS.
      action = BldrV2ActionCard(
        icon: TablerIcons.settings,
        label: l.pv2_wear_health_manage,
        subtitle: l.pv2_wear_health_manage_sub,
        showChevron: true,
        onTap: idle ? WearableActions.openHealthSettings : null,
      );
    } else if (w.canDisconnect &&
        w.state != WearableConnectionState.reauthRequired) {
      action = BldrV2ActionCard(
        icon: TablerIcons.unlink,
        label: l.pv2_wear_disconnect(id.name),
        destructive: true,
        busy: _busy == _Busy.disconnecting,
        onTap: idle ? () => _disconnect(w) : null,
      );
    } else if (w.canConnect) {
      final reauth = w.state == WearableConnectionState.reauthRequired;
      action = BldrV2ActionCard(
        icon: TablerIcons.link,
        label: health
            ? l.pv2_wear_health_allow
            : reauth
                ? l.pv2_wear_reconnect(id.name)
                : l.pv2_wear_connect_name(id.name),
        showChevron: true,
        busy: _busy == _Busy.connecting,
        onTap: idle
            ? () => _run(
                _Busy.connecting, () => WearableActions.connect(context, w))
            : null,
      );
    } else {
      action = null;
    }
    if (action == null) return const [];
    return [
      BldrV2SectionLabel(l.pv2_wear_connection_section),
      action,
      // Adaptação mínima (sem frame): pedido por grupo, sob escolha do usuário.
      if (health && w.isLinked) ...[
        const SizedBox(height: 12),
        BldrV2ActionCard(
          icon: TablerIcons.circle_plus,
          label: l.pv2_wear_health_expand,
          subtitle: l.pv2_wear_health_expand_sub,
          showChevron: true,
          onTap: idle ? () => AppleHealthExpandSheet.show(context) : null,
        ),
      ],
      if (w.state == WearableConnectionState.reauthRequired &&
          w.canDisconnect) ...[
        const SizedBox(height: 12),
        BldrV2ActionCard(
          icon: TablerIcons.unlink,
          label: l.pv2_wear_disconnect(id.name),
          destructive: true,
          busy: _busy == _Busy.disconnecting,
          onTap: idle ? () => _disconnect(w) : null,
        ),
      ],
    ];
  }
}
