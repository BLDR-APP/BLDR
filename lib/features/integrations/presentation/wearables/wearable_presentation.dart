import 'package:flutter/material.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/garmin_home_provider.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/wearable_integration_usecases.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/whoop_connect_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Chave SWR compartilhada pelas três telas de integrações.
const wearablesSwrKey = 'integrations/wearables';

/// Identidade visual por provedor (nome, ícone do Figma, descrição). É a
/// única parte específica de fabricante na apresentação: para um wearable
/// novo, acrescente o provedor aqui e no domínio.
class WearableIdentity {
  final String name;
  final String asset;
  final String Function(AppLocalizations) description;
  const WearableIdentity(this.name, this.asset, this.description);

  static const _icons = 'assets/images/v2/icons';

  static WearableIdentity of(WearableProvider p) => switch (p) {
        WearableProvider.whoop => WearableIdentity('WHOOP',
            '$_icons/wearable_whoop.svg', (l) => l.pv2_wear_desc_whoop),
        WearableProvider.appleHealth => WearableIdentity('Apple Health',
            '$_icons/wearable_apple_health.svg', (l) => l.pv2_wear_desc_health),
        WearableProvider.garmin => WearableIdentity('Garmin',
            '$_icons/wearable_garmin.svg', (l) => l.pv2_wear_desc_garmin),
        WearableProvider.polar => WearableIdentity('Polar',
            '$_icons/wearable_polar.svg', (l) => l.pv2_wear_desc_polar),
        WearableProvider.coros => WearableIdentity('COROS',
            '$_icons/wearable_coros.svg', (l) => l.pv2_wear_desc_coros),
        WearableProvider.fitbit => WearableIdentity('Fitbit',
            '$_icons/wearable_fitbit.svg', (l) => l.pv2_wear_desc_fitbit),
      };
}

String wearableStateLabel(AppLocalizations l, WearableIntegration w) =>
    switch (w.state) {
      WearableConnectionState.connected =>
        w.authKind == WearableAuthKind.healthKit
            ? l.pv2_wear_state_health_on
            : l.pv2_wear_state_connected,
      WearableConnectionState.disconnected => l.pv2_wear_state_disconnected,
      WearableConnectionState.reauthRequired => l.pv2_wear_state_reauth,
      WearableConnectionState.partialPermissions => l.pv2_wear_state_partial,
      WearableConnectionState.setupPending => l.pv2_wear_state_setup,
      WearableConnectionState.unavailable => l.pv2_wear_state_unavailable,
      WearableConnectionState.comingSoon => l.pv2_wear_state_soon,
      WearableConnectionState.error => l.pv2_wear_state_error,
    };

String wearableDataTitle(AppLocalizations l, WearableDataKind k) =>
    switch (k) {
      WearableDataKind.recovery => l.pv2_wear_data_recovery,
      WearableDataKind.strain => l.pv2_wear_data_strain,
      WearableDataKind.sleep => l.pv2_wear_data_sleep,
      WearableDataKind.heartRate => l.pv2_wear_data_hr,
      WearableDataKind.activities => l.pv2_wear_data_activities,
      WearableDataKind.activeEnergy => l.pv2_wear_data_energy,
    };

String wearableDataSub(AppLocalizations l, WearableDataKind k) => switch (k) {
      WearableDataKind.recovery => l.pv2_wear_data_recovery_sub,
      WearableDataKind.strain => l.pv2_wear_data_strain_sub,
      WearableDataKind.sleep => l.pv2_wear_data_sleep_sub,
      WearableDataKind.heartRate => l.pv2_wear_data_hr_sub,
      WearableDataKind.activities => l.pv2_wear_data_activities_sub,
      WearableDataKind.activeEnergy => l.pv2_wear_data_energy_sub,
    };

/// "há 4 min" a partir de um horário REAL de sincronização.
String relativeSyncTime(AppLocalizations l, DateTime at, DateTime now) {
  final d = now.difference(at);
  if (d.inMinutes < 1) return l.measurements_time_now;
  if (d.inHours < 1) return l.measurements_time_minutes_ago(d.inMinutes);
  if (d.inDays < 1) return l.measurements_time_hours_ago(d.inHours);
  return l.measurements_time_days_ago(d.inDays);
}

Future<Result<List<WearableIntegration>>> fetchWearables() =>
    getIt<GetWearableIntegrations>()();

/// Ações de gerenciamento, uma só implementação para todos os provedores.
/// Cada método devolve uma mensagem de erro pronta (pt-BR do domínio) ou
/// null em caso de sucesso/cancelamento pelo usuário.
class WearableActions {
  WearableActions._();

  static void _invalidate() {
    final cache = getIt<SwrCache>();
    cache.invalidate(wearablesSwrKey);
    // Home: conexão mudou → a seção de wearables relê (Rev 2.1, R4).
    cache.invalidate('home/whoop');
    cache.invalidate(garminHomeSwrKey);
  }

  static Future<String?> connect(
      BuildContext context, WearableIntegration w) async {
    switch (w.provider) {
      case WearableProvider.whoop:
        await Navigator.push<bool>(context,
            MaterialPageRoute(builder: (_) => const WhoopConnectScreen()));
        _invalidate();
        return null;
      case WearableProvider.garmin:
        final start = await getIt<StartGarminConnection>()();
        final auth = start.valueOrNull;
        if (auth == null) return start.failureOrNull?.message;
        String callback;
        try {
          callback = await FlutterWebAuth2.authenticate(
            url: auth.authorizeUrl.toString(),
            callbackUrlScheme: 'bldr',
          );
        } catch (_) {
          return null; // usuário fechou a janela da Garmin
        }
        // A troca do código acontece no servidor (garmin-oauth-callback).
        final message =
            garminCallbackMessage(garminCallbackResult(callback, auth.state));
        _invalidate();
        return message;
      case WearableProvider.appleHealth:
        final r = await getIt<RequestAppleHealthPermission>()();
        _invalidate();
        return r.failureOrNull?.message;
      case WearableProvider.polar:
      case WearableProvider.coros:
      case WearableProvider.fitbit:
        return null;
    }
  }

  static Future<bool> confirmDisconnect(
      BuildContext context, WearableIntegration w) {
    final l = AppLocalizations.of(context);
    final name = WearableIdentity.of(w.provider).name;
    return BldrV2ConfirmDialog.show(
      context,
      title: l.pv2_wear_disconnect_title(name),
      message: w.provider == WearableProvider.garmin
          ? l.pv2_integrations_garmin_disconnect_body
          : l.pv2_wear_disconnect_whoop_body,
      confirmLabel: l.pv2_integrations_disconnect,
      cancelLabel: l.pv2_integrations_cancel,
      destructive: true,
    );
  }

  static Future<String?> disconnect(WearableIntegration w) async {
    final r = switch (w.provider) {
      WearableProvider.whoop => await getIt<DisconnectWhoop>()(),
      WearableProvider.garmin => await getIt<DisconnectGarmin>()(),
      _ => const Result<void>.success(null),
    };
    _invalidate();
    return r.failureOrNull?.message;
  }

  /// Só WHOOP tem sincronização sob demanda (Garmin é PUSH; HealthKit lê
  /// direto do aparelho).
  static Future<String?> sync(WearableIntegration w) async {
    if (w.provider != WearableProvider.whoop || !w.canSync) return null;
    final r = await getIt<SyncWhoopData>()();
    _invalidate();
    return r.failureOrNull?.message;
  }

  /// Permissões do HealthKit ficam no iOS: abre os Ajustes do app.
  static Future<void> openHealthSettings() async {
    try {
      await launchUrl(Uri.parse('app-settings:'));
    } catch (_) {}
  }
}
