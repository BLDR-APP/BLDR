import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/club/domain/repositories/club_workout_repository.dart';
import 'package:bldr_fitness/features/profile/data/datasources/notification_preferences_datasources.dart';
import 'package:bldr_fitness/features/profile/data/datasources/supabase_profile_hub_datasource.dart';
import 'package:bldr_fitness/features/profile/data/repositories/notification_preferences_repository_impl.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/notification_preferences_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/notification_preferences_usecases.dart';
import 'package:bldr_fitness/services/push_notification_service.dart';
import 'package:bldr_fitness/features/profile/data/repositories/profile_hub_repository_impl.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/profile_hub_repository.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/user_timezone_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/features/workouts/domain/repositories/workout_session_repository.dart';

/// Dependências do Profile & Settings V2 (Rodada 1).
void registerProfileV2(GetIt getIt, SupabaseClient Function() client) {
  getIt.registerLazySingleton<SupabaseProfileHubDatasource>(
      () => SupabaseProfileHubDatasource(client()));
  getIt.registerLazySingleton<ProfileHubRepository>(
      () => ProfileHubRepositoryImpl(getIt<SupabaseProfileHubDatasource>()));

  getIt.registerFactory(() => GetProfileIdentity(getIt<ProfileHubRepository>()));
  getIt.registerFactory(() => UpdateProfileIdentity(getIt<ProfileHubRepository>()));
  getIt.registerFactory(
      () => CheckUsernameAvailability(getIt<ProfileHubRepository>()));
  getIt.registerFactory(() => UploadProfileAvatar(getIt<ProfileHubRepository>()));
  getIt.registerFactory(() => RemoveProfileAvatar(getIt<ProfileHubRepository>()));
  getIt.registerFactory(
      () => GetProfileProgression(getIt<ProfileHubRepository>()));
  getIt.registerFactory(
      () => GetProfileAchievements(getIt<ProfileHubRepository>()));
  getIt.registerFactory(() => GetFollowList(getIt<ProfileHubRepository>()));
  getIt.registerFactory(() => GetStreakSummary(
        getIt<WorkoutSessionRepository>(),
        getIt<ClubWorkoutRepository>(),
        timezoneRepository: getIt<UserTimezoneRepository>(),
        userId: () => getIt<AuthRepository>().currentUser?.id,
      ));

  getIt.registerLazySingleton<NotificationPreferencesRepository>(
      () => NotificationPreferencesRepositoryImpl(
            SupabaseNotificationPreferencesDatasource(client()),
            NotificationDeviceGateway(getIt<PushNotificationService>()),
            LocalNotificationGate(),
          ));
  getIt.registerFactory(() =>
      GetNotificationPreferences(getIt<NotificationPreferencesRepository>()));
  getIt.registerFactory(
      () => SetNotificationsMaster(getIt<NotificationPreferencesRepository>()));
  getIt.registerFactory(() =>
      SetNotificationCategory(getIt<NotificationPreferencesRepository>()));
  getIt.registerFactory(() => OpenNotificationSystemSettings(
      getIt<NotificationPreferencesRepository>()));

  // Aplica as preferências da conta logada no aparelho (Descanso por
  // usuário) a cada login/troca de conta, mesmo sem abrir o sheet.
  getIt.registerLazySingleton(() => NotificationPreferencesSync(
        getIt<NotificationPreferencesRepository>(),
        getIt<AuthRepository>().authStateChanges.map((u) => u?.id),
      ));
  try {
    getIt<NotificationPreferencesSync>()
        .start(initialUserId: getIt<AuthRepository>().currentUser?.id);
  } catch (_) {
    // Sem Supabase inicializado (testes): nada a sincronizar.
  }
}
