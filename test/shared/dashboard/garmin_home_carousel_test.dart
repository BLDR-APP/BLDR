// Ajuste Pontual 01 — card Garmin no carrossel da Home com o fornecedor REAL
// (GarminHomeProvider + GarminHomeCardSection), sem métricas obrigatórias.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sizer/sizer.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/design_system/bldr_v2_components.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/whoop_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/garmin_card_preview_screen.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_connect_wearable_card.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_garmin_card.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_whoop_card.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/garmin_home_provider.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_registry.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_section.dart';

import '../../features/integrations/fake_garmin_repository.dart';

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
      userId: 'u', date: DateTime(2026, 12, 26), recoveryScore: 70, syncedAt: DateTime.now()));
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

const _perms = ['ACTIVITY_EXPORT', 'HEALTH_EXPORT'];
GarminStatus _st({bool connected = true, List<String> p = _perms, DateTime? last, bool reauth = false}) =>
    GarminStatus(configured: true, connected: connected, reauthRequired: reauth, permissions: p, lastDataAt: last);

void main() {
  late FakeGarminRepository repo;
  setUp(() async {
    await getIt.reset();
    getIt.registerSingleton<SwrCache>(SwrCache());
    getIt.registerSingleton<ToastController>(ToastController(gap: Duration.zero));
  });
  tearDown(getIt.reset);

  void setup({required bool whoop, GarminStatus? garmin, bool flag = true, List<GarminDailyMetrics> days = const []}) {
    repo = FakeGarminRepository(statusValue: garmin ?? GarminStatus.unavailable, days: days);
    getIt
      ..registerFactory<GetWhoopConnection>(() => _Conn(whoop))
      ..registerFactory<GetTodayWhoopData>(() => _Today())
      ..registerFactory<SyncWhoopData>(() => _Sync())
      ..registerFactory<GetGarminStatus>(() => GetGarminStatus(repo))
      ..registerFactory<GetGarminDailyMetrics>(() => GetGarminDailyMetrics(repo))
      // Mesmo registro do injection.dart com a flag ligada/desligada.
      ..registerSingleton<HomeWearableRegistry>(
          HomeWearableRegistry([if (flag) GarminHomeProvider()]));
  }

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(440, 500);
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

  List<String> order(WidgetTester t) => [
        for (final c in t.widget<WearableStack>(find.byType(WearableStack)).cards)
          if (c is BldrWhoopCard)
            'whoop'
          else if (c is BldrConnectWearableCard)
            'connect'
          else if (c is KeyedSubtree)
            (c.key as ValueKey<String>).value
          else
            '?',
      ];

  int dots(WidgetTester t) {
    final f = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Dots');
    return f.evaluate().isEmpty ? 0 : (t.widget(f) as dynamic).count as int;
  }

  testWidgets('nenhum wearable → só o CTA, sem pontos', (t) async {
    setup(whoop: false);
    await pump(t);
    expect(order(t), ['connect']);
    expect(dots(t), 0);
  });

  testWidgets('só WHOOP → WHOOP + CTA', (t) async {
    setup(whoop: true);
    await pump(t);
    expect(order(t), ['whoop', 'connect']);
    expect(dots(t), 2);
  });

  testWidgets('só Garmin conectada SEM métricas → card Garmin + CTA', (t) async {
    setup(whoop: false, garmin: _st());
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect']);
    expect(dots(t), 2);
    expect(find.byType(BldrGarminCard), findsOneWidget);
    expect(find.text('--'), findsNWidgets(3)); // ausência, nunca zero
    expect(find.text('0'), findsNothing);
  });

  testWidgets('WHOOP + Garmin → WHOOP, Garmin, CTA por último; 3 pontos', (t) async {
    setup(whoop: true, garmin: _st());
    await pump(t);
    expect(order(t), ['whoop', 'wearable-garmin', 'connect']);
    expect(dots(t), 3);
  });

  testWidgets('Garmin com métricas parciais mostra só o que existe', (t) async {
    final now = DateTime.now();
    setup(whoop: false, garmin: _st(last: now), days: [
      GarminDailyMetrics(date: '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}', bodyBattery: 64),
    ]);
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect']);
    expect(find.text('64'), findsOneWidget);
    expect(find.text('--'), findsNWidgets(2));
  });

  testWidgets('permissões revogadas e reauth continuam mostrando o card', (t) async {
    setup(whoop: false, garmin: _st(p: const []));
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect']);
    await getIt.reset();
    getIt.registerSingleton<SwrCache>(SwrCache());
    getIt.registerSingleton<ToastController>(ToastController(gap: Duration.zero));
    setup(whoop: false, garmin: _st(reauth: true));
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect']);
  });

  testWidgets('Garmin desconectada → sem card Garmin; CTA mantido', (t) async {
    setup(whoop: true, garmin: _st(connected: false));
    await pump(t);
    expect(order(t), ['whoop', 'connect']);
  });

  testWidgets('flag desligada → Garmin conectada não aparece (Home pública igual)', (t) async {
    setup(whoop: true, garmin: _st(), flag: false);
    await pump(t);
    expect(order(t), ['whoop', 'connect']);
  });

  testWidgets('conexão e desconexão atualizam o carrossel na próxima abertura', (t) async {
    setup(whoop: false, garmin: _st(connected: false));
    await pump(t);
    expect(order(t), ['connect']);
    repo.statusValue = _st();
    await t.pumpWidget(const SizedBox());
    await pump(t);
    expect(order(t), ['wearable-garmin', 'connect']);
    repo.statusValue = _st(connected: false);
    await t.pumpWidget(const SizedBox());
    await pump(t);
    expect(order(t), ['connect']);
  });

  testWidgets('CTA multi-provedor: não menciona só a WHOOP', (t) async {
    setup(whoop: false);
    await pump(t);
    expect(find.textContaining('WHOOP'), findsNothing);
  });

  test('preview: desligado neste build e fixtures só locais', () {
    expect(garminCardPreviewEnabled, isFalse);
    expect(garminHomeCardEnabled, isFalse);
    expect(garminCardPreviewFixtures.length, 6);
  });

  testWidgets('preview renderiza os 6 estados sem overflow', (t) async {
    t.view.physicalSize = const Size(320, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(Sizer(
      builder: (_, __, ___) => const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GarminCardPreviewScreen(),
      ),
    ));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(BldrGarminCard), findsNWidgets(6));
  });
}
