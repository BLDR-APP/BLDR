import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';

class _Probe extends StatefulWidget {
  const _Probe({required this.fetch, this.keyName = 'k'});
  final Future<Result<int>> Function() fetch;
  final String keyName;
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with SwrStateMixin {
  int? value;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_Probe old) {
    super.didUpdateWidget(old);
    if (old.keyName != widget.keyName) _load();
  }

  void _load() => swrLoad<int>(
        section: 's',
        key: widget.keyName,
        ttl: SwrTtl.short,
        fetch: widget.fetch,
        onData: (v) {
          value = v;
          loading = false;
        },
      );

  @override
  Widget build(BuildContext context) => Text(
      loading ? 'loading' : '$value',
      textDirection: TextDirection.ltr);
}

void main() {
  setUp(() {
    if (getIt.isRegistered<SwrCache>()) getIt.unregister<SwrCache>();
    getIt.registerSingleton<SwrCache>(SwrCache());
  });

  testWidgets('2ª montagem (voltar à aba) usa cache sem loading nem fetch',
      (t) async {
    var calls = 0;
    Future<Result<int>> fetch() async {
      calls++;
      return const Result.success(5);
    }

    await t.pumpWidget(_Probe(fetch: fetch));
    expect(find.text('loading'), findsOneWidget);
    await t.pump();
    expect(find.text('5'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_Probe(fetch: fetch));
    expect(find.text('5'), findsOneWidget, reason: 'sem skeleton');
    await t.pump();
    expect(calls, 1, reason: 'fresco: não revalida');
  });

  testWidgets('resposta obsoleta (chave anterior) é ignorada', (t) async {
    final slow = Completer<Result<int>>();
    await t.pumpWidget(_Probe(fetch: () => slow.future, keyName: 'a'));
    await t.pumpWidget(_Probe(
        fetch: () async => const Result.success(2), keyName: 'b'));
    await t.pump();
    expect(find.text('2'), findsOneWidget);
    slow.complete(const Result.success(1));
    await t.pump();
    expect(find.text('2'), findsOneWidget);
  });
}
