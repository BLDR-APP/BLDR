import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';

void main() {
  late DateTime now;
  late SwrCache cache;
  setUp(() {
    now = DateTime(2026, 12, 24, 10);
    cache = SwrCache(maxEntries: 3, clock: () => now);
    cache.setScope('u1');
  });

  Future<Result<int>> ok(int v) async => Result.success(v);

  test('guarda sucesso e respeita TTL', () async {
    await cache.fetch('a', () => ok(1), ttl: SwrTtl.short);
    expect(cache.peek<int>('a'), 1);
    expect(cache.isFresh('a'), isTrue);
    now = now.add(const Duration(minutes: 3));
    expect(cache.isFresh('a'), isFalse);
    expect(cache.peek<int>('a'), 1, reason: 'vencido continua servível');
  });

  test('falha não entra no cache', () async {
    await cache.fetch<int>('a',
        () async => const Result.failure(ServerFailure('x')),
        ttl: SwrTtl.short);
    expect(cache.contains('a'), isFalse);
  });

  test('deduplica requisições simultâneas', () async {
    var calls = 0;
    final c = Completer<Result<int>>();
    Future<Result<int>> loader() {
      calls++;
      return c.future;
    }

    final f1 = cache.fetch('a', loader, ttl: SwrTtl.short);
    final f2 = cache.fetch('a', loader, ttl: SwrTtl.short);
    c.complete(const Result.success(7));
    expect((await f1).valueOrNull, 7);
    expect((await f2).valueOrNull, 7);
    expect(calls, 1);
  });

  test('isolado por usuário e limpo na troca de conta/logout', () async {
    await cache.fetch('a', () => ok(1), ttl: SwrTtl.short);
    cache.setScope('u2');
    expect(cache.peek<int>('a'), isNull);
    await cache.fetch('a', () => ok(2), ttl: SwrTtl.short);
    cache.setScope(null);
    expect(cache.length, 0);
  });

  test('bindAuth limpa quando o usuário muda', () async {
    final auth = StreamController<String?>();
    cache.bindAuth(auth.stream, initialUserId: 'u1');
    await cache.fetch('a', () => ok(1), ttl: SwrTtl.short);
    auth.add('u1');
    await Future<void>.delayed(Duration.zero);
    expect(cache.peek<int>('a'), 1, reason: 'refresh da mesma sessão');
    auth.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cache.length, 0);
    await auth.close();
  });

  test('resposta de geração antiga (após logout) é descartada', () async {
    final c = Completer<Result<int>>();
    final f = cache.fetch('a', () => c.future, ttl: SwrTtl.short);
    cache.setScope('u2');
    c.complete(const Result.success(9));
    await f;
    expect(cache.length, 0);
  });

  test('invalidação por chave e prefixo', () async {
    await cache.fetch('nutrition/day/1', () => ok(1), ttl: SwrTtl.short);
    await cache.fetch('nutrition/day/2', () => ok(2), ttl: SwrTtl.short);
    await cache.fetch('home/x', () => ok(3), ttl: SwrTtl.short);
    cache.invalidate('home/x');
    expect(cache.contains('home/x'), isFalse);
    cache.invalidatePrefix('nutrition/');
    expect(cache.length, 0);
  });

  test('LRU limita o crescimento', () async {
    for (final k in ['a', 'b', 'c']) {
      await cache.fetch(k, () => ok(1), ttl: SwrTtl.short);
    }
    cache.peek<int>('a'); // 'a' vira o mais recente
    await cache.fetch('d', () => ok(1), ttl: SwrTtl.short);
    expect(cache.length, 3);
    expect(cache.contains('b'), isFalse);
    expect(cache.contains('a'), isTrue);
  });

  test('markStalePrefix mantém o valor e força revalidação', () async {
    await cache.fetch('home/a', () => ok(1), ttl: SwrTtl.long);
    cache.markStalePrefix('home/');
    expect(cache.peek<int>('home/a'), 1);
    expect(cache.isFresh('home/a'), isFalse);
  });
}
