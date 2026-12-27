import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/home/garmin_home_state.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/garmin_home_card_section.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/garmin_home_provider.dart';

import '../profile/profile_harness.dart';
import 'fake_garmin_repository.dart';

/// Garmin Rev 2.5: card da Home com dados reais, rodapé derivado do estado,
/// consentimento de IA. Capturas reais: PROFILE_SHOTS=<dir>.
void main() {
  final now = DateTime(2026, 12, 26, 15, 30);
  const perms = ['ACTIVITY_EXPORT', 'HEALTH_EXPORT'];
  GarminStatus st({DateTime? last, bool reauth = false, List<String> p = perms}) =>
      GarminStatus(
          configured: true,
          connected: true,
          reauthRequired: reauth,
          permissions: p,
          lastDataAt: last);

  group('rodapé e métricas (domínio)', () {
    test('cada estado tem rodapé real; nunca "hoje" sem dado de hoje', () {
      GarminCardFooter f(GarminStatus s, {bool failed = false}) =>
          resolveGarminCardFooter(resolveGarminHomeState(s, now),
              lastDataAt: s.lastDataAt, now: now, metricsFailed: failed);
      expect(f(st()), GarminCardFooter.awaitingFirstSync);
      expect(f(st(last: now.subtract(const Duration(hours: 2)))),
          GarminCardFooter.updatedToday);
      expect(f(st(last: now.subtract(const Duration(hours: 20)))),
          GarminCardFooter.updatedOn);
      expect(f(st(last: now.subtract(const Duration(days: 4)))),
          GarminCardFooter.stale);
      expect(f(st(reauth: true)), GarminCardFooter.reauthRequired);
      expect(f(st(p: const [])), GarminCardFooter.permissionsMissing);
      expect(
          f(st(last: now.subtract(const Duration(hours: 1))), failed: true),
          GarminCardFooter.temporaryError);
    });

    test('métricas só com conexão ativa (revogado/reauth → "--")', () {
      expect(garminCardShowsMetrics(GarminHomeState.active), isTrue);
      expect(garminCardShowsMetrics(GarminHomeState.stale), isTrue);
      expect(garminCardShowsMetrics(GarminHomeState.reauthRequired), isFalse);
      expect(
          garminCardShowsMetrics(GarminHomeState.permissionsMissing), isFalse);
      expect(
          garminCardShowsMetrics(GarminHomeState.awaitingFirstSync), isFalse);
    });

    test('último valor por métrica; parcial detectado; nada inventado', () {
      final m = GarminLatestMetrics.from(const [
        GarminDailyMetrics(date: '2026-12-24', bodyBattery: 40, sleepScore: 70),
        GarminDailyMetrics(date: '2026-12-25', bodyBattery: 62),
      ]);
      expect([m.bodyBattery, m.sleepScore, m.restingHeartRateBpm],
          [62, 70, null]);
      expect(m.isPartial, isTrue);
    });

    test('consentimento: revogado ou versão antiga não vale', () {
      final at = DateTime.utc(2026, 12, 26);
      expect(
          GarminAiConsent(policyVersion: garminAiPolicyVersion, grantedAt: at)
              .active,
          isTrue);
      expect(
          GarminAiConsent(
                  policyVersion: garminAiPolicyVersion,
                  grantedAt: at,
                  revokedAt: at)
              .active,
          isFalse);
      expect(GarminAiConsent(policyVersion: 'old', grantedAt: at).active,
          isFalse);
      expect(GarminAiConsent.fromRow(null), isNull);
    });

    test('release sem a opção: card desligado (ativação pública só após §6.6)', () {
      expect(garminHomeCardEnabledFor(debug: false, define: false), isFalse);
    });
  });

  group('card na Home (widget)', () {
    late FakeGarminRepository repo;
    setUpAll(loadProfileFonts);

    void register(GarminStatus? status, {List<GarminDailyMetrics> days = const [], bool fail = false}) {
      getIt.reset(dispose: false);
      final cache = SwrCache();
      getIt.registerSingleton<SwrCache>(cache);
      getIt.registerSingleton<ToastController>(ToastController(gap: Duration.zero));
      repo = FakeGarminRepository(days: days, failMetrics: fail);
      getIt.registerSingleton<GetGarminDailyMetrics>(GetGarminDailyMetrics(repo));
      if (status != null) cache.put(garminHomeSwrKey, status, ttl: SwrTtl.medium);
    }

    Widget card() => Scaffold(
          backgroundColor: const Color(0xFF050505),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GarminHomeCardSection(
                  statusKey: garminHomeSwrKey, now: () => now),
            ),
          ),
        );

    final cases = <String, (GarminStatus, List<GarminDailyMetrics>, bool, List<String>)>{
      'active': (
        st(last: now.subtract(const Duration(minutes: 20))),
        const [
          GarminDailyMetrics(date: '2026-12-26', bodyBattery: 72, restingHeartRateBpm: 51, sleepScore: 84)
        ],
        false,
        ['72', '51 bpm', '84', 'HOJE', 'Dados Garmin · atualizado às 15:10'],
      ),
      'partial': (
        st(last: now.subtract(const Duration(minutes: 20))),
        const [GarminDailyMetrics(date: '2026-12-26', bodyBattery: 64)],
        false,
        ['64', '--'],
      ),
      'awaiting': (st(), const [], false, ['--', 'Garmin Connect™', 'Aguardando a primeira sincronização da Garmin']),
      'no_data': (
        st(last: now.subtract(const Duration(hours: 1))),
        const [],
        false,
        ['--', 'Garmin Connect™'],
      ),
      'error': (
        st(last: now.subtract(const Duration(hours: 1))),
        const [],
        true,
        ['--', 'Dados Garmin indisponíveis no momento'],
      ),
      'revoked': (st(p: const []), const [GarminDailyMetrics(date: '2026-12-26', bodyBattery: 99)], false,
          ['--', 'Ative o compartilhamento no Garmin Connect™']),
      'reauth': (st(reauth: true), const [], false, ['Reconecte sua conta Garmin Connect™']),
    };

    for (final e in cases.entries) {
      for (final (width, scale, tag) in profileConfigs) {
        testWidgets('${e.key} em $tag sem overflow', (tester) async {
          final (status, days, fail, expects) = e.value;
          register(status, days: days, fail: fail);
          await pumpProfile(tester, card(), width: width, scale: scale);
          await settleProfile(tester);
          expect(tester.takeException(), isNull);
          for (final t in expects) {
            expect(find.textContaining(t), findsWidgets, reason: '${e.key}: $t');
          }
          if (e.key == 'revoked') expect(find.text('99'), findsNothing);
          if (!{'active', 'partial', 'no_data'}.contains(e.key)) {
            expect(find.text('HOJE'), findsNothing);
          }
          await profileShot(tester, 'GARMIN_REV25', 'garmin_card_${e.key}_$tag');
        });
      }
    }
  });
}
