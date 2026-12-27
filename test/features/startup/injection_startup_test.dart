// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/notification_preferences_usecases.dart';
import 'package:bldr_fitness/services/push_notification_service.dart';

/// Regressão do startup no iPhone: registerProfileV2 resolve
/// NotificationPreferencesSync → NotificationPreferencesRepository →
/// PushNotificationService. Com o push registrado depois, todo startup
/// logava "Error while creating NotificationPreferencesSync".
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // No aparelho o Firebase sobe antes do DI (main.dart).
    await Firebase.initializeApp();
    await Supabase.initialize(
        url: 'https://example.supabase.co', anonKey: 'test-anon-key');
  });

  tearDown(() async => getIt.reset());

  test('setupInjection registra o push antes do Profile V2 e resolve o sync',
      () {
    expect(() => setupInjection(), returnsNormally);
    expect(getIt.isRegistered<PushNotificationService>(), isTrue);
    expect(getIt.isRegistered<NotificationPreferencesSync>(), isTrue);
    expect(() => getIt<NotificationPreferencesSync>(), returnsNormally);
  });
}
