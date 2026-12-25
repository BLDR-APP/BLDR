import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/features/integrations/data/health_kit_service.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/whoop_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/whoop_connect_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Integrações (Rodada 1): mesmas ações da seção que existia nas
/// Configurações — WHOOP (conectar/desconectar), Apple Health (permissão) e
/// "outros relógios" em breve. O redesenho completo (Garmin, Polar, COROS,
/// Fitbit) é a P5 da Rodada 2.
class IntegrationsScreen extends StatefulWidget {
  /// Injeção para testes.
  final bool? isIOS;
  const IntegrationsScreen({super.key, this.isIOS});

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen> {
  WhoopConnection? _whoop;
  bool _whoopLoaded = false;
  bool _whoopBusy = false;
  GarminStatus? _garmin;
  bool _garminBusy = false;
  bool _healthAuthorized = false;
  bool _healthBusy = false;

  bool get _ios => widget.isIOS ?? Platform.isIOS;

  @override
  void initState() {
    super.initState();
    _loadWhoop();
    _loadHealth();
    _loadGarmin();
  }

  Future<void> _loadWhoop() async {
    final r = await getIt<GetWhoopConnection>()();
    if (mounted) {
      setState(() {
        _whoop = r.valueOrNull;
        _whoopLoaded = true;
      });
    }
  }

  Future<void> _loadGarmin() async {
    final r = await getIt<GetGarminStatus>()();
    if (!mounted) return;
    // Falha de leitura: tratar como indisponível (nunca simular conexão).
    setState(() => _garmin = r.valueOrNull ?? GarminStatus.unavailable);
  }

  Future<void> _connectGarmin() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _garminBusy = true);
    final start = await getIt<StartGarminConnection>()();
    final auth = start.valueOrNull;
    String? error = start.failureOrNull?.message;
    if (auth != null) {
      try {
        final callback = await FlutterWebAuth2.authenticate(
          url: auth.authorizeUrl.toString(),
          callbackUrlScheme: 'bldr',
        );
        final code = garminCallbackCode(callback, auth.state);
        if (code == null) {
          error = 'Autorização Garmin não concluída.';
        } else {
          final done = await getIt<CompleteGarminConnection>()(
              code: code, state: auth.state);
          error = done.failureOrNull?.message;
        }
      } catch (_) {
        error = null; // usuário cancelou a janela da Garmin
      }
    }
    if (!mounted) return;
    setState(() => _garminBusy = false);
    if (error != null) {
      context.toast.error(error, dedupeKey: 'garmin_connect');
    } else if (auth != null) {
      await _loadGarmin();
      if (mounted && _garmin?.connected == true) {
        context.toast.success(l10n.pv2_integrations_garmin_connected_toast,
            dedupeKey: 'garmin_connect');
      }
    }
  }

  Future<void> _disconnectGarmin() async {
    final l10n = AppLocalizations.of(context);
    final ok = await BldrV2ConfirmDialog.show(
      context,
      title: l10n.pv2_integrations_garmin_disconnect_title,
      message: l10n.pv2_integrations_garmin_disconnect_body,
      confirmLabel: l10n.pv2_integrations_disconnect,
      cancelLabel: l10n.pv2_integrations_cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _garminBusy = true);
    final r = await getIt<DisconnectGarmin>()();
    if (!mounted) return;
    setState(() => _garminBusy = false);
    final f = r.failureOrNull;
    if (f != null) {
      context.toast.error(f.message, dedupeKey: 'garmin_disconnect');
    } else {
      await _loadGarmin();
    }
  }

  Widget _garminRow(AppLocalizations l10n) {
    final g = _garmin;
    final connected = g?.connected == true;
    final available = g?.configured == true;
    return BldrSettingsRowV2(
      icon: TablerIcons.device_watch_heart,
      title: 'Garmin',
      subtitle: g == null || (!available && !connected)
          ? l10n.pv2_integrations_soon
          : connected
              ? (g.reauthRequired
                  ? l10n.pv2_integrations_garmin_reauth
                  : l10n.pv2_integrations_garmin_connected)
              : l10n.pv2_integrations_garmin_connect,
      showChevron: available && !connected,
      trailing: g == null || _garminBusy
          ? _spinner()
          : connected
              ? TextButton(
                  onPressed: _disconnectGarmin,
                  child: Text(l10n.pv2_integrations_disconnect,
                      style: BldrProfileTextV2.rowSub
                          .copyWith(color: BldrProfileColorsV2.danger)),
                )
              : null,
      onTap: g != null &&
              available &&
              (!connected || g.reauthRequired) &&
              !_garminBusy
          ? _connectGarmin
          : null,
    );
  }

  Future<void> _loadHealth() async {
    if (!_ios) return;
    final ok = await getIt<HealthKitService>().isAuthorized();
    if (mounted) setState(() => _healthAuthorized = ok);
  }

  Future<void> _connectWhoop() async {
    final connected = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const WhoopConnectScreen()),
    );
    if (connected == true) _loadWhoop();
  }

  Future<void> _disconnectWhoop() async {
    setState(() => _whoopBusy = true);
    await getIt<DisconnectWhoop>()();
    if (mounted) {
      setState(() {
        _whoop = null;
        _whoopBusy = false;
      });
    }
  }

  Future<void> _connectHealth() async {
    setState(() => _healthBusy = true);
    final ok = await getIt<HealthKitService>().requestPermission();
    if (mounted) {
      setState(() {
        _healthAuthorized = ok;
        _healthBusy = false;
      });
    }
  }

  Widget _spinner() => const SizedBox(
        width: 18,
        height: 18,
        child:
            CircularProgressIndicator(strokeWidth: 2, color: BldrColorsV2.gold),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final whoopConnected = _whoop?.isConnected == true;
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.maybePop(context),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(TablerIcons.chevron_left,
                              size: 24, color: BldrColorsV2.gold),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(l10n.pv2_integrations_title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrProfileTextV2.title),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 18),
                child: Text(l10n.pv2_integrations_subtitle,
                    style: BldrProfileTextV2.settingsSub),
              ),
              BldrSettingsGroupV2(
                title: l10n.pv2_settings_connections,
                children: [
                  BldrSettingsRowV2(
                    icon: TablerIcons.device_watch,
                    title: 'WHOOP',
                    subtitle: whoopConnected
                        ? l10n.pv2_integrations_whoop_connected
                        : l10n.pv2_integrations_whoop_connect,
                    showChevron: !whoopConnected,
                    trailing: !_whoopLoaded || _whoopBusy
                        ? _spinner()
                        : whoopConnected
                            ? TextButton(
                                onPressed: _disconnectWhoop,
                                child: Text(l10n.pv2_integrations_disconnect,
                                    style: BldrProfileTextV2.rowSub.copyWith(
                                        color: BldrProfileColorsV2.danger)),
                              )
                            : null,
                    onTap:
                        whoopConnected || !_whoopLoaded ? null : _connectWhoop,
                  ),
                  if (_ios)
                    BldrSettingsRowV2(
                      icon: TablerIcons.heart,
                      title: 'Apple Health',
                      subtitle: _healthAuthorized
                          ? l10n.pv2_integrations_health_connected
                          : l10n.pv2_integrations_health_connect,
                      showChevron: !_healthAuthorized,
                      trailing: _healthBusy
                          ? _spinner()
                          : _healthAuthorized
                              ? const Icon(TablerIcons.circle_check,
                                  size: 20, color: BldrColorsV2.gold)
                              : null,
                      onTap: _healthAuthorized || _healthBusy
                          ? null
                          : _connectHealth,
                    ),
                  _garminRow(l10n),
                  for (final name in const ['Polar', 'COROS', 'Fitbit'])
                    BldrSettingsRowV2(
                      icon: TablerIcons.device_watch_stats,
                      title: name,
                      subtitle: l10n.pv2_integrations_soon,
                      showChevron: false,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
