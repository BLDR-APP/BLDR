import 'package:bldr_fitness/core/errors/result.dart';

/// Acesso ao HealthKit. Limitação do iOS: só a ESCRITA de energia ativa tem
/// status consultável; a leitura nunca é informada ao app.
abstract class AppleHealthAccess {
  bool get available;
  Future<Result<bool>> writeAuthorized();
  Future<Result<bool>> requestPermission();
}
