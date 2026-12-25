import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/domain/entities/notification_preferences.dart';

abstract class NotificationPreferencesRepository {
  Future<Result<NotificationPreferences>> load();

  /// Descarta estado em memória (troca de conta / logout).
  void reset();

  /// Liga/desliga o controle geral (permissão do sistema + token FCM).
  /// Não altera as categorias salvas.
  Future<Result<bool>> setMaster(bool enabled);

  Future<Result<void>> setCategory(NotificationCategory category, bool enabled);

  /// Abre os ajustes de notificação do sistema.
  Future<void> openSystemSettings();
}
