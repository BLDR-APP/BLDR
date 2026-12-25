import 'dart:async';

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/domain/entities/notification_preferences.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/notification_preferences_repository.dart';

class GetNotificationPreferences {
  final NotificationPreferencesRepository _repo;
  const GetNotificationPreferences(this._repo);
  Future<Result<NotificationPreferences>> call() => _repo.load();
}

class SetNotificationsMaster {
  final NotificationPreferencesRepository _repo;
  const SetNotificationsMaster(this._repo);
  Future<Result<bool>> call(bool enabled) => _repo.setMaster(enabled);
}

class SetNotificationCategory {
  final NotificationPreferencesRepository _repo;
  const SetNotificationCategory(this._repo);
  Future<Result<void>> call(NotificationCategory category, bool enabled) =>
      _repo.setCategory(category, enabled);
}

class OpenNotificationSystemSettings {
  final NotificationPreferencesRepository _repo;
  const OpenNotificationSystemSettings(this._repo);
  Future<void> call() => _repo.openSystemSettings();
}

/// Mantém as preferências de notificação da conta atual aplicadas no
/// aparelho sem depender de o usuário abrir o sheet: a cada troca de conta
/// descarta o estado anterior e, com alguém logado, relê as preferências
/// (o que atualiza o espelho local do Descanso por usuário).
class NotificationPreferencesSync {
  final NotificationPreferencesRepository _repo;
  final Stream<String?> _userIds;
  StreamSubscription<String?>? _sub;
  String? _current;

  NotificationPreferencesSync(this._repo, this._userIds);

  void start({String? initialUserId}) {
    _current = initialUserId;
    if (initialUserId != null) unawaited(_repo.load());
    _sub ??= _userIds.listen((id) {
      if (id == _current) return;
      _current = id;
      _repo.reset();
      if (id != null) unawaited(_repo.load());
    });
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}

