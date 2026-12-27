import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/garmin_repository.dart';

/// Repositório Garmin em memória (Rev 2.5): status, métricas e
/// consentimento de IA, sem rede.
class FakeGarminRepository implements GarminRepository {
  GarminStatus statusValue;
  List<GarminDailyMetrics> days;
  GarminAiConsent? consent;
  bool failMetrics;
  bool failConsentWrite;
  final consentWrites = <bool>[];

  FakeGarminRepository({
    this.statusValue = GarminStatus.unavailable,
    this.days = const [],
    this.consent,
    this.failMetrics = false,
    this.failConsentWrite = false,
  });

  @override
  Future<Result<GarminStatus>> status() async => Result.success(statusValue);
  @override
  Future<Result<GarminAuthorization>> startAuthorization() async =>
      const Result.failure(ServerFailure('n/a'));
  @override
  Future<Result<void>> completeAuthorization(
          {required String code, required String state}) async =>
      const Result.success(null);
  @override
  Future<Result<void>> disconnect() async => const Result.success(null);

  @override
  Future<Result<List<GarminDailyMetrics>>> dailyMetrics(
          {required DateTime from, required DateTime to}) async =>
      failMetrics
          ? const Result.failure(
              ServerFailure('Não foi possível ler os dados Garmin.'))
          : Result.success(days);

  @override
  GarminAiConsent? internalConsent;
  final internalWrites = <bool>[];

  @override
  Future<Result<GarminAiConsent?>> aiConsent(
          {GarminConsentPurpose purpose =
              GarminConsentPurpose.externalAi}) async =>
      Result.success(purpose == GarminConsentPurpose.externalAi
          ? consent
          : internalConsent);

  @override
  Future<Result<void>> setAiConsent(
      {required bool granted,
      GarminConsentPurpose purpose = GarminConsentPurpose.externalAi}) async {
    if (purpose == GarminConsentPurpose.internalAnalytics) {
      internalWrites.add(granted);
      internalConsent = GarminAiConsent(
        policyVersion: garminInternalPolicyVersion,
        expectedVersion: garminInternalPolicyVersion,
        grantedAt: DateTime.utc(2026, 12, 26),
        revokedAt: granted ? null : DateTime.utc(2026, 12, 26, 1),
      );
      return const Result.success(null);
    }
    consentWrites.add(granted);
    if (failConsentWrite) {
      return const Result.failure(ServerFailure('falhou'));
    }
    consent = GarminAiConsent(
      policyVersion: garminAiPolicyVersion,
      grantedAt: DateTime.utc(2026, 12, 26),
      revokedAt: granted ? null : DateTime.utc(2026, 12, 26, 1),
    );
    return const Result.success(null);
  }
}
