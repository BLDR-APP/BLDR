import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/apple_health_data.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/apple_health_reader.dart';

// Rev. 1.1 — interfaces reutilizáveis de leitura do Apple Health.
// Registradas no DI e SEM consumidores: o uso por qualquer funcionalidade
// depende de autorização futura do responsável (docs/redesign/BACKLOG_FUNCIONAL.md).

class GetAppleHealthReadableTypes {
  final AppleHealthReader _reader;
  const GetAppleHealthReadableTypes(this._reader);
  Future<Result<Set<HealthReadType>>> call() => _reader.readableTypes();
}

/// Pede acesso de leitura a um subconjunto contextualizado (nunca "tudo" na
/// inicialização).
class RequestAppleHealthReadAccess {
  final AppleHealthReader _reader;
  const RequestAppleHealthReadAccess(this._reader);
  Future<Result<HealthReadAccessRequest>> call(Set<HealthReadType> types) =>
      _reader.requestReadAccess(types);
}

class ReadAppleHealthQuantity {
  final AppleHealthReader _reader;
  const ReadAppleHealthQuantity(this._reader);
  Future<Result<HealthQuantityReading>> call(
          HealthReadType type, DateTime start, DateTime end) =>
      _reader.readQuantity(type, start, end);
}

class ReadAppleHealthLatest {
  final AppleHealthReader _reader;
  const ReadAppleHealthLatest(this._reader);
  Future<Result<HealthQuantityReading>> call(HealthReadType type,
          {required DateTime until}) =>
      _reader.readLatest(type, until);
}

class ReadAppleHealthSleep {
  final AppleHealthReader _reader;
  const ReadAppleHealthSleep(this._reader);
  Future<Result<HealthSleepReading>> call(DateTime start, DateTime end) =>
      _reader.readSleep(start, end);
}
