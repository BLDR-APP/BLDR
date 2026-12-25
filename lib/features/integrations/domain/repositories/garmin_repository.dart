import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';

abstract class GarminRepository {
  Future<Result<GarminStatus>> status();
  Future<Result<GarminAuthorization>> startAuthorization();
  Future<Result<void>> completeAuthorization(
      {required String code, required String state});
  Future<Result<void>> disconnect();
}
