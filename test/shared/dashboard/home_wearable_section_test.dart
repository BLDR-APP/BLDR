import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sizer/sizer.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/bldr_v2_components.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/whoop_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_connect_wearable_card.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_whoop_card.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/garmin_home_provider.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_registry.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_section.dart';

/// Garmin Rev 2.1 — R4/R5.3: carrossel independente de fornecedor.
/// Fornecedores sintéticos existem SÓ aqui (nunca no app).
class _Conn implements GetWhoopConnection {
  _Conn(this.connected);
  final bool connected;
  @override
  Future<Result<WhoopConnection?>> call() async =>
      Result.success(WhoopConnection(isConnected: connected));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Today implements GetTodayWhoopData {
  @override
  Future<Result<WhoopDailyData?>> call() async => Result.success(WhoopDailyData(
      userId: 'u',
      date: DateTime(2026, 12, 26),
      recoveryScore: 70,
      syncedAt: DateTime.now()));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Sync implements SyncWhoopData {
  @override
  Future<Result<WhoopDailyData>> call() async =>
      Result.success(WhoopDailyData(userId: 'u', date: DateTime(2026), syncedAt: DateTime.now()));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Synthetic implements HomeWearableProvider {
  _Synthetic(this.id, {this.connected = true, this.fail = false, this.peek, this.completer});
  @override
  final String id;
  final bool connected;
  final bool fail;
  final bool? peek;
  final Completer<bool>? completer;
  int loads = 0;
  @override
  bool? peekConnected() => peek;
  @override
  Future<bool> loadConnected() async {
    loads++;
    if (fail) throw StateError('provider down');
    if (completer != null) return completer!.future;
    return connected;
  }

  @override
  Widget buildCard(BuildContext context) =>
      SizedBox(key: ValueKey('card-$id'), height: 10);
}

class _Flaky extends _Synthetic {
  _Flaky(super.id);
  @override
  Future<bool> loadConnected() async {
    loads++;
    if (loads == 1) throw StateError('transient');
    return true;
  }
}

void main() {
  setUp(() async {
    await getIt.reset();
    getIt.registerSingleton<SwrCache>(SwrCache());
  });
  tearDown(getIt.reset);

  void setup({required bool whoop, List<HomeWearableProvider> providers = const []}) {
    getIt
      ..registerFactory<GetWhoopConnection>(() => _Conn(whoop))
      ..registerFactory<GetTodayWhoopData>(() => _Today())
      ..registerFactory<SyncWhoopData>(() => _Sync())
      ..registerSingleton<HomeWearableRegistry>(HomeWearableRegistry(providers));
  }

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(440, 400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(Sizer(
      builder: (_, __, ___) => const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: HomeWearableSection()),
      ),
    ));
    await t.pumpAndSettle();
  }

  List<String> order(WidgetTester t) {
    final f = find.byType(WearableStack);
    if (f.evaluate().isEmpty) return const [];
    return [
      for (final c in t.widget<WearableStack>(f).cards)
        if (c is BldrWhoopCard)
          'whoop'
        else if (c is BldrConnectWearableCard)
          'connect:${c.hasConnectedDevice}'
        else if (c is KeyedSubtree)
          (c.key as ValueKey<String>).value
        else
          c.runtimeType.toString(),
    ];
  }

  testWidgets('A: nenhuma integração → só "Conectar"', (t) async {
    setup(whoop: false);
    await pump(t);
    expect(order(t), ['connect:false']);
  });

  testWidgets('B: só WHOOP → WHOOP + Conectar (igual ao anterior)', (t) async {
    setup(whoop: true);
    await pump(t);
    expect(order(t), ['whoop', 'connect:true']);
  });

  testWidgets('C: só um fornecedor extra → card dele + Conectar', (t) async {
    setup(whoop: false, providers: [_Synthetic('garmin')]);
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect:true']);
  });

  testWidgets('D: WHOOP + extra → WHOOP mantém a 1ª posição; Conectar por último', (t) async {
    setup(whoop: true, providers: [_Synthetic('garmin')]);
    await pump(t);
    expect(order(t), ['whoop', 'wearable-garmin', 'connect:true']);
  });

  testWidgets('E: vários fornecedores → ordem determinística do registro', (t) async {
    setup(whoop: true, providers: [_Synthetic('garmin'), _Synthetic('synthetic-x')]);
    await pump(t);
    expect(order(t), ['whoop', 'wearable-garmin', 'wearable-synthetic-x', 'connect:true']);
  });

  testWidgets('F: fornecedor desconectado não aparece', (t) async {
    setup(whoop: true, providers: [_Synthetic('garmin', connected: false)]);
    await pump(t);
    expect(order(t), ['whoop', 'connect:true']);
  });

  testWidgets('G: falha de um fornecedor não afeta WHOOP nem os demais', (t) async {
    setup(whoop: true, providers: [_Synthetic('garmin', fail: true), _Synthetic('synthetic-x')]);
    await pump(t);
    await t.pump(const Duration(seconds: 4)); // nova tentativa também falha
    expect(order(t), ['whoop', 'wearable-synthetic-x', 'connect:true']);
    expect(t.takeException(), isNull);
  });

  testWidgets('H: falha mantém o último estado conhecido (snapshot)', (t) async {
    setup(whoop: false, providers: [_Synthetic('garmin', fail: true, peek: true)]);
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect:true']);
  });

  testWidgets('falha transitória sem snapshot: nova tentativa mostra a conexão existente', (t) async {
    final p = _Flaky('garmin');
    setup(whoop: true, providers: [p]);
    await pump(t);
    expect(order(t), ['whoop', 'connect:true']);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(order(t), ['whoop', 'wearable-garmin', 'connect:true']);
    expect(p.loads, 2);
  });

  testWidgets('falha com snapshot conectado: card continua (não some por erro)', (t) async {
    final p = _Synthetic('garmin', fail: true, peek: true);
    setup(whoop: true, providers: [p]);
    await pump(t);
    await t.pump(const Duration(seconds: 5));
    expect(order(t), ['whoop', 'wearable-garmin', 'connect:true']);
    expect(p.loads, 1);
  });

  testWidgets('I: revisita usa o snapshot na hora; resposta tardia atualiza', (t) async {
    final c = Completer<bool>();
    setup(whoop: true, providers: [_Synthetic('garmin', peek: true, completer: c)]);
    await pump(t);
    expect(order(t), ['whoop', 'wearable-garmin', 'connect:true']);
    c.complete(false);
    await t.pumpAndSettle();
    expect(order(t), ['whoop', 'connect:true']);
  });

  testWidgets('J: id duplicado ou "whoop" no registro é descartado', (t) async {
    setup(whoop: true, providers: [_Synthetic('whoop'), _Synthetic('garmin'), _Synthetic('garmin')]);
    await pump(t);
    expect(order(t), ['whoop', 'wearable-garmin', 'connect:true']);
  });

  testWidgets('cada fornecedor carrega uma única vez por abertura (sem polling)', (t) async {
    final p = _Synthetic('garmin');
    setup(whoop: true, providers: [p]);
    await pump(t);
    await t.pump(const Duration(minutes: 5));
    expect(p.loads, 1);
  });

  testWidgets('sem registro (ex.: testes antigos) → comportamento só-WHOOP', (t) async {
    getIt
      ..registerFactory<GetWhoopConnection>(() => _Conn(true))
      ..registerFactory<GetTodayWhoopData>(() => _Today())
      ..registerFactory<SyncWhoopData>(() => _Sync());
    await pump(t);
    expect(order(t), ['whoop', 'connect:true']);
  });

  test('produção (release sem GARMIN_HOME_CARD): card Garmin desligado', () {
    // Ajuste Pontual 01: em desenvolvimento (kDebugMode) o card é ligado.
    expect(garminHomeCardEnabledFor(debug: false, define: false), isFalse);
    expect(garminHomeCardEnabled, kDebugMode || const bool.fromEnvironment('GARMIN_HOME_CARD'));
  });
}
