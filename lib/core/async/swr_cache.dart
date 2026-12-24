import 'dart:async';
import 'dart:collection';

import 'package:bldr_fitness/core/errors/result.dart';

/// TTL por tipo de dado (BLDR Redacted Loading System v1.0, §6).
enum SwrTtl {
  realtime(Duration(seconds: 30)),
  short(Duration(minutes: 2)),
  medium(Duration(minutes: 10)),
  long(Duration(hours: 1));

  const SwrTtl(this.duration);
  final Duration duration;
}

class _Entry {
  _Entry(this.value, this.fetchedAt, this.ttl);
  final Object? value;
  final DateTime fetchedAt;
  final Duration ttl;
}

/// Cache em memória stale-while-revalidate.
///
/// - Escopo por usuário: toda chave é prefixada pelo id da sessão; trocar de
///   usuário (ou logout) limpa tudo.
/// - Deduplica requisições simultâneas da mesma chave.
/// - Descarta respostas de uma geração anterior a um `clear()`.
/// - LRU limitado a [maxEntries].
class SwrCache {
  SwrCache({this.maxEntries = 200, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final int maxEntries;
  final DateTime Function() _clock;

  final LinkedHashMap<String, _Entry> _entries = LinkedHashMap();
  final Map<String, Future<Object?>> _inFlight = {};
  String _scope = 'anon';
  int _generation = 0;
  StreamSubscription<String?>? _authSub;

  String get scope => _scope;
  int get length => _entries.length;

  String _k(String key) => '$_scope|$key';

  /// Liga o escopo ao usuário logado. Emite o id (ou null no logout).
  void bindAuth(Stream<String?> userIds, {String? initialUserId}) {
    setScope(initialUserId);
    _authSub?.cancel();
    _authSub = userIds.listen(setScope);
  }

  /// Muda o escopo; se mudou de fato, limpa o cache.
  void setScope(String? userId) {
    final next = userId ?? 'anon';
    if (next == _scope) return;
    _scope = next;
    clear();
  }

  /// Valor em cache (fresco ou não) — null se ausente ou de outro tipo.
  T? peek<T>(String key) {
    final e = _entries.remove(_k(key));
    if (e == null) return null;
    _entries[_k(key)] = e; // LRU: marca como recente
    final v = e.value;
    return v is T ? v : null;
  }

  bool contains(String key) => _entries.containsKey(_k(key));

  bool isFresh(String key) {
    final e = _entries[_k(key)];
    if (e == null) return false;
    return _clock().difference(e.fetchedAt) < e.ttl;
  }

  /// Busca [key] com [loader]. Requisições simultâneas compartilham o mesmo
  /// Future. Só sucessos são guardados; resposta de geração antiga é
  /// devolvida a quem pediu, mas não entra no cache.
  Future<Result<T>> fetch<T>(
    String key,
    Future<Result<T>> Function() loader, {
    required SwrTtl ttl,
  }) async {
    final scoped = _k(key);
    final pending = _inFlight[scoped];
    if (pending != null) return (await pending) as Result<T>;

    final generation = _generation;
    final future = loader();
    _inFlight[scoped] = future;
    try {
      final result = await future;
      if (generation == _generation && result.isSuccess) {
        _put(scoped, result.valueOrNull, ttl.duration);
      }
      return result;
    } finally {
      if (identical(_inFlight[scoped], future)) _inFlight.remove(scoped);
    }
  }

  /// Grava um valor conhecido (ex.: resultado de uma escrita).
  void put<T>(String key, T value, {required SwrTtl ttl}) =>
      _put(_k(key), value, ttl.duration);

  void _put(String scoped, Object? value, Duration ttl) {
    _entries.remove(scoped);
    _entries[scoped] = _Entry(value, _clock(), ttl);
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  /// Mantém os valores, mas força revalidação na próxima leitura
  /// (pull-to-refresh: a tela não volta ao skeleton).
  void markStalePrefix(String prefix) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    for (final k in _entries.keys.toList()) {
      if (k.startsWith(_k(prefix))) {
        final e = _entries[k]!;
        _entries[k] = _Entry(e.value, epoch, e.ttl);
      }
    }
  }

  void invalidate(String key) => _entries.remove(_k(key));

  void invalidatePrefix(String prefix) =>
      _entries.removeWhere((k, _) => k.startsWith(_k(prefix)));

  void clear() {
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }

  void dispose() {
    _authSub?.cancel();
    clear();
  }
}
