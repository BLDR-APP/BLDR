import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';

abstract class GarminRepository {
  Future<Result<GarminStatus>> status();
  Future<Result<GarminAuthorization>> startAuthorization();
  Future<Result<void>> completeAuthorization(
      {required String code, required String state});
  Future<Result<void>> disconnect();

  /// Dias normalizados entre [from] e [to] (inclusive), do próprio usuário.
  Future<Result<List<GarminDailyMetrics>>> dailyMetrics(
      {required DateTime from, required DateTime to});

  /// null = nunca decidiu.
  Future<Result<GarminAiConsent?>> aiConsent(
      {GarminConsentPurpose purpose = GarminConsentPurpose.externalAi});

  /// Conceder grava a versão atual do texto; revogar marca `revoked_at`.
  Future<Result<void>> setAiConsent(
      {required bool granted,
      GarminConsentPurpose purpose = GarminConsentPurpose.externalAi});
}
