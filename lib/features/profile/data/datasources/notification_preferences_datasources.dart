import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

/// Espelho local para notificações agendadas no aparelho (Descanso).
class LocalNotificationGate {
  static const restKey = 'bldr.notifications.rest_allowed';

  Future<void> setRestAllowed(bool allowed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(restKey, allowed);
  }

  static Future<bool> restAllowed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(restKey) ?? true;
    } catch (_) {
      return true;
    }
  }
}
