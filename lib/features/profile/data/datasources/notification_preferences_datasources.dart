import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/services/notification_service.dart';
import 'package:bldr_fitness/services/push_notification_service.dart';

/// Queries das preferências (tabela `notification_preferences`, P4).
class SupabaseNotificationPreferencesDatasource {
  final SupabaseClient _client;
  const SupabaseNotificationPreferencesDatasource(this._client);

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const AuthException('Sessão expirada.');
    return id;
  }

  Future<bool> master() async {
    final row = await _client
        .from('user_profiles')
        .select('notifications_enabled')
        .eq('id', _uid)
        .maybeSingle();
    return row?['notifications_enabled'] == true;
  }

  Future<Map<String, dynamic>?> categories() async {
    final row = await _client
        .from('notification_preferences')
        .select('workout, rest, progress, community, hydration, havok')
        .eq('user_id', _uid)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  Future<void> setCategory(String column, bool value) async {
    await _client.from('notification_preferences').upsert({
      'user_id': _uid,
      column: value,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id');
  }
}

/// Permissão do sistema + token FCM (mesmo fluxo do toggle antigo).
class NotificationDeviceGateway {
  final PushNotificationService _push;
  const NotificationDeviceGateway(this._push);

  /// `null` = autorizado; `false` = negado em definitivo (abrir Ajustes);
  /// `true` = usuário recusou agora.
  Future<bool?> requestPermission() async {
    final fcm = FirebaseMessaging.instance;
    final current = await fcm.getNotificationSettings();
    if (current.authorizationStatus == AuthorizationStatus.denied) return false;
    final settings =
        await fcm.requestPermission(alert: true, badge: true, sound: true);
    final ok = settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
    return ok ? null : true;
  }

  Future<void> syncToken(bool enabled) =>
      _push.syncTokenToProfile(enabled: enabled);

  Future<void> openSettings() => openAppSettings();

  bool get isMobile => Platform.isIOS || Platform.isAndroid;
}

/// Espelho local, **por usuário**, para notificações agendadas no aparelho
/// (Descanso). Chave `bldr.notifications.rest_allowed.<uid>`: contas
/// diferentes no mesmo aparelho não compartilham a preferência.
///
/// Sem valor gravado para a conta atual vale o padrão (ligado), igual a "sem
/// linha" no servidor. O valor é atualizado sempre que as preferências são
/// lidas — no login (ver `NotificationPreferencesSync`) e ao abrir o sheet.
class LocalNotificationGate {
  static const restKeyPrefix = 'bldr.notifications.rest_allowed';

  /// Chave legada (Rodada 1, sem usuário). Removida na primeira escrita.
  static const legacyRestKey = restKeyPrefix;

  final String? Function() _userId;
  final Future<void> Function() _cancelScheduledRest;

  LocalNotificationGate({
    String? Function()? userId,
    Future<void> Function()? cancelScheduledRest,
  })  : _userId = userId ?? _currentUserId,
        _cancelScheduledRest = cancelScheduledRest ?? _cancelRest;

  static String? _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _cancelRest() =>
      NotificationService().cancelRestNotification();

  static String keyFor(String userId) => '$restKeyPrefix.$userId';

  Future<void> setRestAllowed(bool allowed) async {
    final uid = _userId();
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyFor(uid), allowed);
    await prefs.remove(legacyRestKey);
    // Desligado: um descanso já agendado também não deve tocar.
    if (!allowed) {
      try {
        await _cancelScheduledRest();
      } catch (_) {}
    }
  }

  Future<bool> isRestAllowed() async {
    final uid = _userId();
    if (uid == null) return true;
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(keyFor(uid)) ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Usado pelo NotificationService (legado) antes de agendar o descanso.
  static Future<bool> restAllowed() => LocalNotificationGate().isRestAllowed();
}
