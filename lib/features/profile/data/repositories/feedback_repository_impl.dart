import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/domain/entities/feedback_result.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/feedback_repository.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  final SupabaseClient _client;

  FeedbackRepositoryImpl(this._client);

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Result.success(await action());
    } on Failure catch (f) {
      return Result.failure(f);
    } on FunctionException catch (e) {
      return Result.failure(feedbackFailure(e.status, e.details, cause: e));
    } on SocketException catch (e) {
      return Result.failure(NetworkFailure('Sem conexão com a internet.', e));
    } on TimeoutException catch (e) {
      return Result.failure(NetworkFailure('Tempo de conexão esgotado.', e));
    } catch (e) {
      return Result.failure(UnexpectedFailure('Ocorreu um erro inesperado.', e));
    }
  }

  @override
  Future<Result<FeedbackResult>> sendFeedback({
    required String tipo,
    required String mensagem,
    String? screenshotUrl,
    List<int>? screenshotBytes,
  }) =>
      _guard(() async {
        // E-mail e nome são definidos pelo servidor a partir da sessão.
        String? appVersion;
        try {
          final info = await PackageInfo.fromPlatform();
          appVersion = info.version;
        } catch (_) {}

        final platform = Platform.isIOS ? 'iOS' : 'Android';

        final response = await _client.functions.invoke(
          'send-feedback',
          body: {
            'tipo': tipo,
            'mensagem': mensagem,
            if (screenshotBytes != null)
              'screenshot_base64': base64Encode(screenshotBytes),
            if (appVersion != null) 'app_version': appVersion,
            'platform': platform,
          },
        );

        final data = response.data;
        final protocolo = data is Map ? data['protocolo'] : null;
        // Sucesso só com protocolo confirmado pelo servidor.
        if (response.status != 200 || protocolo is! String || protocolo.isEmpty) {
          throw feedbackFailure(response.status, data);
        }
        return FeedbackResult(protocolo: protocolo);
      });
}

/// Mensagem pt-BR do servidor (já segura) ou genérica por status.
Failure feedbackFailure(int status, Object? details, {Object? cause}) {
  final msg = details is Map && details['error'] is String
      ? details['error'] as String
      : null;
  if (status == 401) {
    return AuthFailure('Sua sessão expirou. Entre novamente.', cause: cause);
  }
  if (status == 400 && msg != null) return ValidationFailure(msg);
  return ServerFailure(
      msg ?? 'Não foi possível enviar agora. Tente novamente.', cause: cause);
}
