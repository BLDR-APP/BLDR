import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/garmin_repository.dart';

class GetGarminStatus {
  final GarminRepository _repo;
  const GetGarminStatus(this._repo);
  Future<Result<GarminStatus>> call() => _repo.status();
}

class StartGarminConnection {
  final GarminRepository _repo;
  const StartGarminConnection(this._repo);
  Future<Result<GarminAuthorization>> call() => _repo.startAuthorization();
}

class CompleteGarminConnection {
  final GarminRepository _repo;
  const CompleteGarminConnection(this._repo);
  Future<Result<void>> call({required String code, required String state}) =>
      _repo.completeAuthorization(code: code, state: state);
}

/// Revoga na Garmin (DELETE user/registration) e apaga os tokens.
class DisconnectGarmin {
  final GarminRepository _repo;
  const DisconnectGarmin(this._repo);
  Future<Result<void>> call() => _repo.disconnect();
}

/// Métricas diárias Garmin (Home e BAE determinístico).
class GetGarminDailyMetrics {
  final GarminRepository _repo;
  const GetGarminDailyMetrics(this._repo);
  Future<Result<List<GarminDailyMetrics>>> call(
          {required DateTime from, required DateTime to}) =>
      _repo.dailyMetrics(from: from, to: to);
}

class GetGarminAiConsent {
  final GarminRepository _repo;
  const GetGarminAiConsent(this._repo);
  Future<Result<GarminAiConsent?>> call() => _repo.aiConsent();
}

/// Revogar interrompe imediatamente novos acessos do HAVOK (o servidor lê o
/// consentimento a cada requisição; fail-closed).
class SetGarminAiConsent {
  final GarminRepository _repo;
  const SetGarminAiConsent(this._repo);
  Future<Result<void>> call({required bool granted}) =>
      _repo.setAiConsent(granted: granted);
}

/// Consentimento de processamento INTERNO (BAE + HAVOK, sem IA externa).
class GetGarminInternalConsent {
  final GarminRepository _repo;
  const GetGarminInternalConsent(this._repo);
  Future<Result<GarminAiConsent?>> call() =>
      _repo.aiConsent(purpose: GarminConsentPurpose.internalAnalytics);
}

class SetGarminInternalConsent {
  final GarminRepository _repo;
  const SetGarminInternalConsent(this._repo);
  Future<Result<void>> call({required bool granted}) => _repo.setAiConsent(
      granted: granted, purpose: GarminConsentPurpose.internalAnalytics);
}
