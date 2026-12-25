import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/data/datasources/notification_preferences_datasources.dart';
import 'package:bldr_fitness/features/profile/domain/entities/notification_preferences.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/notification_preferences_repository.dart';

class NotificationPreferencesRepositoryImpl
    implements NotificationPreferencesRepository {
  final SupabaseNotificationPreferencesDatasource _ds;
  final NotificationDeviceGateway _device;
  final LocalNotificationGate _local;

  NotificationPreferencesRepositoryImpl(this._ds, this._device, this._local);

  NotificationPreferences? _last;

  /// Troca de conta: descarta o estado em memória da conta anterior.
  @override
  void reset() => _last = null;

  static bool _missingTable(Object e) =>
      e is PostgrestException &&
      (e.code == '42P01' || e.code == 'PGRST205' || e.code == 'PGRST202');

  Future<void> _mirror(NotificationPreferences p) async {
    _last = p;
    try {
      await _local.setRestAllowed(p.effective(NotificationCategory.rest));
    } catch (_) {}
  }

  @override
  Future<Result<NotificationPreferences>> load() async {
    try {
      final master = await _ds.master();
      Map<String, dynamic>? row;
      var available = true;
      try {
        row = await _ds.categories();
      } catch (e) {
        if (!_missingTable(e)) rethrow;
        available = false;
      }
      final prefs = NotificationPreferences(
        master: master,
        categoriesAvailable: available,
        categories: {
          for (final c in NotificationCategory.values)
            c: row?[c.name] as bool? ?? true,
        },
      );
      await _mirror(prefs);
      return Result.success(prefs);
    } catch (e) {
      return Result.failure(ServerFailure(
          'Não foi possível carregar suas notificações.', cause: e));
    }
  }

  @override
  Future<Result<bool>> setMaster(bool enabled) async {
    try {
      if (enabled) {
        final denied = await _device.requestPermission();
        if (denied == false) {
          return const Result.failure(NotificationPermissionFailure(
              'As notificações estão bloqueadas nos ajustes do aparelho.'));
        }
        if (denied == true) {
          return const Result.failure(NotificationPermissionFailure(
              'Permita as notificações para receber lembretes.'));
        }
      }
      await _device.syncToken(enabled);
      final last = _last;
      if (last != null) await _mirror(last.copyWith(master: enabled));
      return Result.success(enabled);
    } catch (e) {
      return Result.failure(ServerFailure(
          'Não foi possível atualizar as notificações.', cause: e));
    }
  }

  @override
  Future<Result<void>> setCategory(
      NotificationCategory category, bool enabled) async {
    try {
      await _ds.setCategory(category.name, enabled);
      final last = _last;
      if (last != null) await _mirror(last.withCategory(category, enabled));
      return const Result.success(null);
    } catch (e) {
      if (_missingTable(e)) {
        return Result.failure(ServerFailure(
            'As categorias ainda não estão disponíveis.', cause: e));
      }
      return Result.failure(ServerFailure(
          'Não foi possível salvar a preferência.', cause: e));
    }
  }

  @override
  Future<void> openSystemSettings() => _device.openSettings();
}
