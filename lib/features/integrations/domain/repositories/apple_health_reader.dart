import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/apple_health_data.dart';

/// Leitura ampliada do Apple Health (Rev. 1.1). Só leitura sob demanda; não
/// substitui [AppleHealthAccess] nem os métodos existentes de escrita.
abstract class AppleHealthReader {
  bool get available;

  /// Tipos reconhecidos neste dispositivo/versão do iOS.
  Future<Result<Set<HealthReadType>>> readableTypes();

  /// Pede SÓ leitura (escrita intocada). Chamar de forma contextualizada,
  /// com o subconjunto que a funcionalidade autorizada precisa.
  Future<Result<HealthReadAccessRequest>> requestReadAccess(
      Set<HealthReadType> types);

  Future<Result<HealthQuantityReading>> readQuantity(
      HealthReadType type, DateTime start, DateTime end);

  Future<Result<HealthQuantityReading>> readLatest(
      HealthReadType type, DateTime until);

  Future<Result<HealthSleepReading>> readSleep(DateTime start, DateTime end);
}
