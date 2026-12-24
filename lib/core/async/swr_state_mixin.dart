import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';

/// Ponte entre telas com `setState` e o [SwrCache].
///
/// Cada seção da tela tem um nome ([section]); só a resposta da última
/// requisição de cada seção é aplicada (protege contra respostas obsoletas,
/// ex.: troca rápida de data).
mixin SwrStateMixin<W extends StatefulWidget> on State<W> {
  final Map<String, int> _swrRequests = {};

  SwrCache get swrCache => getIt<SwrCache>();

  /// Aplica o cache na hora (se houver) e revalida quando vencido ou
  /// [force]. [onData] roda dentro de `setState`. [onError] recebe a falha e
  /// se havia dado em tela (`hadData`): com dado, a tela mantém o conteúdo.
  /// Retorna true se havia dado em cache.
  bool swrLoad<T>({
    required String section,
    required String key,
    required Future<Result<T>> Function() fetch,
    required SwrTtl ttl,
    required void Function(T data) onData,
    void Function(Failure failure, bool hadData)? onError,
    bool force = false,
  }) {
    final id = (_swrRequests[section] ?? 0) + 1;
    _swrRequests[section] = id;
    final cache = swrCache;
    final cached = cache.peek<T>(key);
    final hadData = cached != null;
    if (hadData) setState(() => onData(cached as T));
    if (hadData && !force && cache.isFresh(key)) return true;

    cache.fetch<T>(key, fetch, ttl: ttl).then((result) {
      if (!mounted || _swrRequests[section] != id) return;
      final failure = result.failureOrNull;
      if (failure != null) {
        onError?.call(failure, hadData);
      } else {
        setState(() => onData(result.valueOrNull as T));
      }
    });
    return hadData;
  }

  /// Igual a [swrLoad], para cálculos que devolvem o valor direto (exceção
  /// vira falha e nunca entra no cache).
  bool swrLoadValue<T>({
    required String section,
    required String key,
    required Future<T> Function() compute,
    required SwrTtl ttl,
    required void Function(T data) onData,
    void Function(Failure failure, bool hadData)? onError,
    bool force = false,
  }) =>
      swrLoad<T>(
        section: section,
        key: key,
        ttl: ttl,
        onData: onData,
        onError: onError,
        force: force,
        fetch: () async {
          try {
            return Result.success(await compute());
          } catch (e) {
            return Result.failure(ServerFailure('$e', cause: e));
          }
        },
      );
}
