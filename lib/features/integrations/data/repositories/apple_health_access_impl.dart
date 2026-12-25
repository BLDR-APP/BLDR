import 'dart:io';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/data/health_kit_service.dart';
import 'package:bldr_fitness/features/integrations/domain/repositories/apple_health_access.dart';

class AppleHealthAccessImpl implements AppleHealthAccess {
  final HealthKitService _service;
  final bool _ios;
  AppleHealthAccessImpl(this._service, {bool? isIOS})
      : _ios = isIOS ?? Platform.isIOS;

  @override
  bool get available => _ios;

  @override
  Future<Result<bool>> writeAuthorized() => _guard(_service.isAuthorized);

  @override
  Future<Result<bool>> requestPermission() =>
      _guard(_service.requestPermission);

  Future<Result<bool>> _guard(Future<bool> Function() call) async {
    if (!_ios) return const Result.success(false);
    try {
      return Result.success(await call());
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível acessar o Apple Health.', cause: e));
    }
  }
}
