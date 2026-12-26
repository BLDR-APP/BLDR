import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sizer/sizer.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/whoop_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

import 'wearable_section_harness.dart';

/// Regressão visual da seção de wearables da Home (Garmin Rev 2.1, R0.5 /
/// R5.4). Os goldens foram gerados com a implementação ANTERIOR
/// (WhoopDashboardWidget, só WHOOP) e precisam continuar idênticos depois da
/// arquitetura independente de fornecedor nos cenários "nenhuma integração"
/// e "só WHOOP".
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
  _Today(this.data);
  final WhoopDailyData? data;
  @override
  Future<Result<WhoopDailyData?>> call() async => Result.success(data);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Sync implements SyncWhoopData {
  _Sync(this.data);
  final WhoopDailyData? data;
  @override
  Future<Result<WhoopDailyData>> call() async => Result.success(data ??
      WhoopDailyData(
          userId: 'u', date: DateTime(2026, 12, 26), syncedAt: DateTime.now()));
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

WhoopDailyData whoopData() => WhoopDailyData(
      userId: 'u',
      date: DateTime(2026, 12, 26),
      recoveryScore: 72,
      strainScore: 11.4,
      sleepScore: 88,
      restingHr: 52,
      syncedAt: DateTime.now(),
    );

void registerWhoop({required bool connected, WhoopDailyData? data}) {
  getIt
    ..registerFactory<GetWhoopConnection>(() => _Conn(connected))
    ..registerFactory<GetTodayWhoopData>(() => _Today(data))
    ..registerFactory<SyncWhoopData>(() => _Sync(data));
}

void main() {
  setUp(() async {
    await getIt.reset();
    getIt.registerSingleton<SwrCache>(SwrCache());
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester t,
      {double width = 440, double scale = 1, String lang = 'pt'}) async {
    t.view.physicalSize = Size(width, 260);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(Sizer(
      builder: (_, __, ___) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
              size: Size(width, 260), textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Center(
                child: RepaintBoundary(
                    key: const ValueKey('section'), child: wearableSection())),
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();
  }

  final cases = <(String, bool, WhoopDailyData? Function(), double, double, String)>[
    ('none_440', false, () => null, 440, 1, 'pt'),
    ('none_320', false, () => null, 320, 1, 'pt'),
    ('whoop_data_440', true, whoopData, 440, 1, 'pt'),
    ('whoop_data_320', true, whoopData, 320, 1, 'pt'),
    ('whoop_data_440_scale13', true, whoopData, 440, 1.3, 'pt'),
    ('whoop_data_440_en', true, whoopData, 440, 1, 'en'),
    ('whoop_data_440_it', true, whoopData, 440, 1, 'it'),
    ('whoop_unavailable_440', true, () => null, 440, 1, 'pt'),
  ];

  for (final (name, connected, data, width, scale, lang) in cases) {
    testWidgets('seção de wearables — $name', (t) async {
      registerWhoop(connected: connected, data: data());
      prepareSection(connectedWhoop: connected);
      await pump(t, width: width, scale: scale, lang: lang);
      expect(t.takeException(), isNull);
      await expectLater(find.byKey(const ValueKey('section')),
          matchesGoldenFile('goldens/wearable_section_$name.png'));
    });
  }
}
