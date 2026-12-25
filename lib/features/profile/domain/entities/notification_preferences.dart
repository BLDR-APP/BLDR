import 'package:bldr_fitness/core/errors/failure.dart';

/// Categorias opcionais (Figma 158:127). Transacionais/segurança (Live
/// Activity, auth, segurança da conta) não entram aqui.
enum NotificationCategory { workout, rest, progress, community, hydration, havok }

class NotificationPreferences {
  /// Controle geral (`user_profiles.notifications_enabled`).
  final bool master;

  /// Valor salvo de cada categoria — preservado com o geral desligado.
  final Map<NotificationCategory, bool> categories;

  /// `false` enquanto a tabela `notification_preferences` não existir no
  /// banco. As categorias aparecem desabilitadas até a aplicação manual.
  final bool categoriesAvailable;

  const NotificationPreferences({
    required this.master,
    this.categories = const {},
    this.categoriesAvailable = true,
  });

  bool saved(NotificationCategory c) => categories[c] ?? true;

  /// Se a categoria chega de fato ao usuário.
  bool effective(NotificationCategory c) => master && saved(c);

  NotificationPreferences copyWith({
    bool? master,
    Map<NotificationCategory, bool>? categories,
    bool? categoriesAvailable,
  }) =>
      NotificationPreferences(
        master: master ?? this.master,
        categories: categories ?? this.categories,
        categoriesAvailable: categoriesAvailable ?? this.categoriesAvailable,
      );

  NotificationPreferences withCategory(NotificationCategory c, bool value) =>
      copyWith(categories: {...categories, c: value});
}

/// Permissão do sistema negada: a UI oferece abrir os Ajustes.
class NotificationPermissionFailure extends Failure {
  const NotificationPermissionFailure(super.message, {super.cause});
}
