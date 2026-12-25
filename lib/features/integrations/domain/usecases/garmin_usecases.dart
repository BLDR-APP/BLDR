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
