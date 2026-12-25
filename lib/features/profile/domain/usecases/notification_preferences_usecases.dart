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
