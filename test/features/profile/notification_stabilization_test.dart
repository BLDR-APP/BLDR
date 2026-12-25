import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/data/datasources/notification_preferences_datasources.dart';
import 'package:bldr_fitness/features/profile/domain/entities/notification_preferences.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/notification_preferences_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/notification_preferences_usecases.dart';

class _Repo implements NotificationPreferencesRepository {
  int loads = 0;
  int resets = 0;
  @override
  Future<Result<NotificationPreferences>> load() async {
    loads++;
    return Result.success(NotificationPreferences(
        master: true,
        categoriesAvailable: true,
        categories: {for (final c in NotificationCategory.values) c: true}));
  }

  @override
  void reset() => resets++;
  @override
  Future<Result<bool>> setMaster(bool enabled) async => Result.success(enabled);
  @override
  Future<Result<void>> setCategory(NotificationCategory c, bool e) async =>
      const Result.success(null);
  @override
  Future<void> openSystemSettings() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalNotificationGate (Descanso por usuário)', () {
    setUp(() => SharedPreferences.setMockInitialValues({
          LocalNotificationGate.legacyRestKey: false,
        }));

    test('contas no mesmo aparelho não compartilham a preferência', () async {
      var uid = 'a';
      var cancels = 0;
      final gate = LocalNotificationGate(
          userId: () => uid, cancelScheduledRest: () async => cancels++);

      await gate.setRestAllowed(false);
      expect(await gate.isRestAllowed(), isFalse);
      expect(cancels, 1, reason: 'descanso já agendado é cancelado');

      uid = 'b';
      expect(await gate.isRestAllowed(), isTrue,
          reason: 'conta nova usa o padrão, não a escolha de outra conta');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(LocalNotificationGate.legacyRestKey), isFalse,
          reason: 'chave legada sem usuário é removida');
    });

    test('ligar não cancela nada; sem login vale o padrão', () async {
      var cancels = 0;
      final gate = LocalNotificationGate(
          userId: () => 'a', cancelScheduledRest: () async => cancels++);
      await gate.setRestAllowed(true);
      expect(cancels, 0);
      final anon = LocalNotificationGate(userId: () => null);
      expect(await anon.isRestAllowed(), isTrue);
    });
  });

  group('NotificationPreferencesSync', () {
    test('carrega no início, reseta e recarrega a cada troca de conta',
        () async {
      final repo = _Repo();
      final users = StreamController<String?>();
      final sync = NotificationPreferencesSync(repo, users.stream)
        ..start(initialUserId: 'a');
      await Future<void>.delayed(Duration.zero);
      expect(repo.loads, 1);

      users.add('a'); // mesmo usuário: nada
      users.add(null); // logout
      users.add('b'); // outra conta
      await Future<void>.delayed(Duration.zero);
      expect(repo.resets, 2);
      expect(repo.loads, 2);
      await sync.dispose();
      await users.close();
    });
  });
}
