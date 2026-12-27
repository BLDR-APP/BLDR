import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/data/datasources/garmin_datasource.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/garmin_repository.dart';

class GarminRepositoryImpl implements GarminRepository {
  final GarminDatasource _ds;
  const GarminRepositoryImpl(this._ds);

  /// Mensagem pt-BR vinda da função (já pronta para UI) ou genérica.
  static Failure _failure(Object e, String fallback) {
    if (e is FunctionException) {
      final details = e.details;
      final msg = details is Map ? details['error'] as String? : null;
      return ServerFailure(msg ?? fallback, cause: e);
    }
    return ServerFailure(fallback, cause: e);
  }

  @override
  Future<Result<GarminStatus>> status() async {
    try {
      return Result.success(GarminStatus.fromJson(await _ds.call('status')));
    } on FunctionException catch (e) {
      // Função ainda não publicada / indisponível: estado real = indisponível.
      if (e.status == 404 || e.status == 503) {
        return const Result.success(GarminStatus.unavailable);
      }
      return Result.failure(
          _failure(e, 'Não foi possível ver a conexão Garmin.'));
    } catch (e) {
      return Result.failure(
          _failure(e, 'Não foi possível ver a conexão Garmin.'));
    }
  }

  @override
  Future<Result<GarminAuthorization>> startAuthorization() async {
    try {
      final data = await _ds.call('start');
      final url = Uri.tryParse(data['authorize_url'] as String? ?? '');
      final state = data['state'] as String?;
      if (url == null || state == null) {
        return const Result.failure(
            ServerFailure('Não foi possível iniciar a conexão Garmin.'));
      }
      return Result.success(GarminAuthorization(url, state));
    } catch (e) {
      return Result.failure(
          _failure(e, 'Não foi possível iniciar a conexão Garmin.'));
    }
  }

  @override
  Future<Result<void>> completeAuthorization(
      {required String code, required String state}) async {
    try {
      await _ds.call('exchange', {'code': code, 'state': state});
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_failure(e, 'Não foi possível conectar a Garmin.'));
    }
  }

  @override
  Future<Result<void>> disconnect() async {
    try {
      await _ds.call('disconnect');
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
          _failure(e, 'Não foi possível desconectar a Garmin.'));
    }
  }

  static String _day(DateTime d) =>
      d.toIso8601String().split('T').first;

  @override
  Future<Result<List<GarminDailyMetrics>>> dailyMetrics(
      {required DateTime from, required DateTime to}) async {
    final uid = _ds.userId;
    if (uid == null) {
      return const Result.failure(AuthFailure('Sessão expirada.'));
    }
    try {
      final rows = await _ds.healthSummaries(uid, _day(from), _day(to));
      return Result.success(garminDaysFromRows(rows, uid));
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível ler os dados Garmin.', cause: e));
    }
  }

  @override
  Future<Result<GarminAiConsent?>> aiConsent(
      {GarminConsentPurpose purpose = GarminConsentPurpose.externalAi}) async {
    final uid = _ds.userId;
    if (uid == null) {
      return const Result.failure(AuthFailure('Sessão expirada.'));
    }
    try {
      return Result.success(GarminAiConsent.fromRow(
          await _ds.aiConsent(uid, purpose: purpose.value),
          expectedVersion: purpose.policyVersion));
    } catch (e) {
      return Result.failure(ServerFailure(
          'Não foi possível ver sua escolha sobre o HAVOK.',
          cause: e));
    }
  }

  @override
  Future<Result<void>> setAiConsent(
      {required bool granted,
      GarminConsentPurpose purpose = GarminConsentPurpose.externalAi}) async {
    final uid = _ds.userId;
    if (uid == null) {
      return const Result.failure(AuthFailure('Sessão expirada.'));
    }
    try {
      await _ds.upsertAiConsent(uid,
          granted: granted,
          policyVersion: purpose.policyVersion,
          purpose: purpose.value);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(
          granted
              ? 'Não foi possível salvar sua autorização.'
              : 'Não foi possível revogar sua autorização.',
          cause: e));
    }
  }
}
