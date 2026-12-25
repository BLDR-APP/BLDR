import 'dart:io';

import 'package:flutter/services.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/data/health_kit_service.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/apple_health_data.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/apple_health_reader.dart';

/// Adapta o canal nativo `bldr/healthkit` (mesma integração; nada paralelo).
/// Não registra valores em log.
class AppleHealthReaderImpl implements AppleHealthReader {
  final HealthKitService _service;
  final bool _ios;
  AppleHealthReaderImpl(this._service, {bool? isIOS})
      : _ios = isIOS ?? Platform.isIOS;

  static const _unavailable =
      DataFailure('O Apple Health não está disponível neste dispositivo.');

  @override
  bool get available => _ios;

  @override
  Future<Result<Set<HealthReadType>>> readableTypes() => _guard(() async {
        final keys = await _service.availableReadTypes();
        return keys
            .map(HealthReadType.fromKey)
            .whereType<HealthReadType>()
            .toSet();
      });

  @override
  Future<Result<HealthReadAccessRequest>> requestReadAccess(
      Set<HealthReadType> types) {
    if (types.isEmpty) {
      return Future.value(const Result.failure(
          ValidationFailure('Nenhum tipo de dado selecionado.')));
    }
    return _guard(() async => HealthReadAccessRequest(
          sheetCompleted: await _service
              .requestReadAccess(types.map((t) => t.key).toList()),
          requested: types,
        ));
  }

  @override
  Future<Result<HealthQuantityReading>> readQuantity(
      HealthReadType type, DateTime start, DateTime end) {
    if (!type.isQuantity) return Future.value(_notQuantity(type));
    if (!end.isAfter(start)) {
      return Future.value(
          const Result.failure(ValidationFailure('Intervalo inválido.')));
    }
    return _guard(() async =>
        _quantity(type, await _service.readQuantity(type.key, start, end)));
  }

  @override
  Future<Result<HealthQuantityReading>> readLatest(
      HealthReadType type, DateTime until) {
    if (!type.isQuantity) return Future.value(_notQuantity(type));
    return _guard(() async =>
        _quantity(type, await _service.readLatestQuantity(type.key, until)));
  }

  @override
  Future<Result<HealthSleepReading>> readSleep(DateTime start, DateTime end) {
    if (!end.isAfter(start)) {
      return Future.value(
          const Result.failure(ValidationFailure('Intervalo inválido.')));
    }
    return _guard(() async {
      final m = await _service.readSleep(start, end);
      final raw = Map<String, dynamic>.from(m['stages'] as Map? ?? const {});
      final stages = <SleepStage, Duration>{};
      raw.forEach((k, v) {
        final stage = switch (k) {
          'inBed' => SleepStage.inBed,
          'awake' => SleepStage.awake,
          'asleepCore' => SleepStage.asleepCore,
          'asleepDeep' => SleepStage.asleepDeep,
          'asleepREM' => SleepStage.asleepRem,
          _ => SleepStage.asleepUnspecified,
        };
        stages[stage] = (stages[stage] ?? Duration.zero) +
            Duration(milliseconds: ((v as num) * 1000).round());
      });
      return HealthSleepReading(
        hasData: m['hasData'] == true,
        stages: stages,
        sources: _sources(m),
      );
    });
  }

  HealthQuantityReading _quantity(HealthReadType type, Map<String, dynamic> m) {
    double? d(String k) => (m[k] as num?)?.toDouble();
    DateTime? t(String k) => m[k] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((m[k] as num).round());
    return HealthQuantityReading(
      type: type,
      hasData: m['hasData'] == true,
      unit: m['unit'] as String? ?? type.unit,
      sum: d('sum'),
      average: d('average'),
      min: d('min'),
      max: d('max'),
      latest: d('value'),
      start: t('startMs'),
      end: t('endMs'),
      sources: _sources(m),
    );
  }

  static List<String> _sources(Map<String, dynamic> m) =>
      (m['sources'] as List? ?? const []).cast<String>();

  static Result<HealthQuantityReading> _notQuantity(HealthReadType type) =>
      Result.failure(
          ValidationFailure('${type.key} não é um tipo de quantidade.'));

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    if (!_ios) return const Result.failure(_unavailable);
    try {
      return Result.success(await call());
    } on PlatformException catch (e) {
      return Result.failure(switch (e.code) {
        'HEALTH_DATA_UNAVAILABLE' => _unavailable,
        'HEALTH_UNKNOWN_TYPE' => const DataFailure(
            'Este tipo de dado não está disponível nesta versão do iOS.'),
        'HEALTH_AUTH_FAILED' =>
          const AuthFailure('Não foi possível pedir acesso ao Apple Health.'),
        _ => const ServerFailure('Não foi possível consultar o Apple Health.'),
      });
    } on MissingPluginException {
      return const Result.failure(_unavailable);
    } catch (e) {
      return Result.failure(ServerFailure(
          'Não foi possível consultar o Apple Health.',
          cause: e));
    }
  }
}
