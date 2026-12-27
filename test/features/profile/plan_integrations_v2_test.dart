import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/wearable_integration.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/wearable_integration_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearable_management_screen.dart';
import 'package:bldr_fitness/features/integrations/presentation/wearables/wearables_available_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/integrations_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/plan_subscription_screen.dart';
import 'package:bldr_fitness/features/subscription/domain/entities/revenue_cat_models.dart';
import 'package:bldr_fitness/features/subscription/domain/rules/plan_overview.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/subscription_usecases.dart';
import 'package:bldr_fitness/models/subscription_plan.dart';

import '../integrations/fake_garmin_repository.dart';
import 'profile_harness.dart';
import 'settings_v2_test.dart' show registerSettings, settingsScreen, withLocale;

final now = DateTime.utc(2026, 12, 25, 12);

UserSubscription legacy(String status,
        {DateTime? end, DateTime? canceledAt, String period = 'monthly'}) =>
    UserSubscription(
      id: 's1',
      userId: 'u1',
      planId: 'p',
      stripeSubscriptionId: 'sub_1',
      status: status,
      billingPeriod: period,
      currentPeriodEnd: end,
      canceledAt: canceledAt,
      createdAt: now,
      updatedAt: now,
    );

class FakePlanOverview implements GetPlanOverview {
  Result<PlanOverview> result;
  FakePlanOverview(this.result);
  @override
  Future<Result<PlanOverview>> call() async => result;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeRestore implements RestoreClubPurchases {
  @override
  bool get available => true;
  @override
  Future<Result<bool>> call() async => const Result.success(false);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeWearables implements GetWearableIntegrations {
  List<WearableIntegration> list;
  FakeWearables(this.list);
  @override
  Future<Result<List<WearableIntegration>>> call() async =>
      Result.success(list);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

const soon = [
  WearableIntegration(
      provider: WearableProvider.polar,
      state: WearableConnectionState.comingSoon,
      authKind: WearableAuthKind.none),
  WearableIntegration(
      provider: WearableProvider.coros,
      state: WearableConnectionState.comingSoon,
      authKind: WearableAuthKind.none),
  WearableIntegration(
      provider: WearableProvider.fitbit,
      state: WearableConnectionState.comingSoon,
      authKind: WearableAuthKind.none),
];

List<WearableIntegration> allConnected() => [
      whoopIntegration(
          connected: true, lastSync: now.subtract(const Duration(minutes: 4))),
      appleHealthIntegration(available: true, writeAuthorized: true),
      garminIntegration(const GarminStatus(
          configured: true,
          connected: true,
          permissions: [garminActivityPermission])),
      ...soon,
    ];

List<WearableIntegration> noneConnected() => [
      whoopIntegration(connected: false),
      appleHealthIntegration(available: true, writeAuthorized: false),
      garminIntegration(GarminStatus.unavailable),
      ...soon,
    ];

void register({
  PlanOverview plan = const PlanOverview(state: PlanState.active),
  List<WearableIntegration>? wearables,
}) {
  registerSettings();
  getIt.registerSingleton<GetPlanOverview>(
      FakePlanOverview(Result.success(plan)));
  getIt.registerSingleton<RestoreClubPurchases>(FakeRestore());
  getIt.registerSingleton<GetWearableIntegrations>(
      FakeWearables(wearables ?? allConnected()));
  final garmin = FakeGarminRepository();
  getIt.registerSingleton<GetGarminAiConsent>(GetGarminAiConsent(garmin));
  getIt.registerSingleton<SetGarminAiConsent>(SetGarminAiConsent(garmin));
  getIt.registerSingleton<GetGarminInternalConsent>(
      GetGarminInternalConsent(garmin));
  getIt.registerSingleton<SetGarminInternalConsent>(
      SetGarminInternalConsent(garmin));
}

Future<void> open(WidgetTester tester, Widget screen,
    {double width = 440, double scale = 1}) async {
  await pumpProfile(tester, withLocale(screen), width: width, scale: scale);
  await settleProfile(tester);
}

void main() {
  setUpAll(loadProfileFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(disposeProfileToasts);

  group('resolvePlanOverview', () {
    test('sem assinatura e sem acesso = Free', () {
      final p = resolvePlanOverview(clubAccess: false, now: now);
      expect(p.state, PlanState.free);
      expect(p.canUpgrade, isTrue);
    });

    test('Stripe ativo: mensal, próxima cobrança real', () {
      final end = now.add(const Duration(days: 9));
      final p = resolvePlanOverview(
          legacy: legacy('active', end: end), clubAccess: true, now: now);
      expect(p.state, PlanState.active);
      expect(p.channel, PlanChannel.stripe);
      expect(p.period, PlanPeriod.monthly);
      expect(p.nextDate, end);
      expect(p.nextDateIsRenewal, isTrue);
    });

    test('cancelado ainda vigente e expirado', () {
      final future = now.add(const Duration(days: 3));
      expect(
          resolvePlanOverview(
                  legacy: legacy('canceled', end: future),
                  clubAccess: true,
                  now: now)
              .state,
          PlanState.canceledActive);
      expect(
          resolvePlanOverview(
                  legacy: legacy('active', end: future, canceledAt: now),
                  clubAccess: true,
                  now: now)
              .state,
          PlanState.canceledActive);
      expect(
          resolvePlanOverview(
                  legacy: legacy('canceled',
                      end: now.subtract(const Duration(days: 1))),
                  clubAccess: false,
                  now: now)
              .state,
          PlanState.expired);
    });

    test('past_due vira problema de cobrança; trialing vira teste', () {
      expect(
          resolvePlanOverview(
                  legacy: legacy('past_due'), clubAccess: true, now: now)
              .state,
          PlanState.billingIssue);
      expect(
          resolvePlanOverview(
                  legacy: legacy('trialing'), clubAccess: true, now: now)
              .state,
          PlanState.trial);
    });

    test('RevenueCat: loja, renovação desligada, teste e cobrança', () {
      final exp = now.add(const Duration(days: 20));
      RevenueCatCustomerInfo rc(
              {bool? willRenew, bool trial = false, DateTime? issue}) =>
          RevenueCatCustomerInfo(
            appUserId: 'u1',
            hasClubAccess: true,
            expirationDate: exp,
            willRenew: willRenew,
            isTrial: trial,
            billingIssueDetectedAt: issue,
            store: RevenueCatStore.appStore,
          );
      final active =
          resolvePlanOverview(revenueCat: rc(willRenew: true), clubAccess: true, now: now);
      expect(active.state, PlanState.active);
      expect(active.channel, PlanChannel.appStore);
      expect(active.period, isNull, reason: 'período não é presumido');
      expect(
          resolvePlanOverview(
                  revenueCat: rc(willRenew: false), clubAccess: true, now: now)
              .state,
          PlanState.canceledActive);
      expect(
          resolvePlanOverview(revenueCat: rc(trial: true), clubAccess: true, now: now)
              .state,
          PlanState.trial);
      expect(
          resolvePlanOverview(revenueCat: rc(issue: now), clubAccess: true, now: now)
              .state,
          PlanState.billingIssue);
    });

    test('acesso canônico nunca é contrariado (sem datas inventadas)', () {
      final p = resolvePlanOverview(clubAccess: true, now: now);
      expect(p.state, PlanState.active);
      expect(p.nextDate, isNull);
      expect(p.period, isNull);
    });
  });

  group('Wearables — estado real', () {
    test('Garmin sem credenciais = configuração pendente', () {
      expect(garminIntegration(GarminStatus.unavailable).state,
          WearableConnectionState.setupPending);
    });

    test('Garmin conectado sem ACTIVITY_EXPORT = permissões parciais', () {
      final g = garminIntegration(
          const GarminStatus(configured: true, connected: true));
      expect(g.state, WearableConnectionState.partialPermissions);
      expect(g.canSync, isFalse, reason: 'Garmin é PUSH');
      expect(g.canDisconnect, isTrue);
    });

    test('Garmin reautorização', () {
      final g = garminIntegration(const GarminStatus(
          configured: true, connected: true, reauthRequired: true));
      expect(g.state, WearableConnectionState.reauthRequired);
      expect(g.canConnect, isTrue);
    });

    test('Apple Health: leitura desconhecida, sem desconexão OAuth', () {
      final h = appleHealthIntegration(available: true, writeAuthorized: true);
      expect(h.state, WearableConnectionState.connected);
      expect(h.canDisconnect, isFalse);
      expect(
          h.data
              .where((d) => d.kind != WearableDataKind.activeEnergy)
              .every((d) => d.granted == null),
          isTrue);
      expect(appleHealthIntegration(available: false, writeAuthorized: false).state,
          WearableConnectionState.unavailable);
    });

    test('WHOOP desconectado não mostra horário de sincronização', () {
      final w = whoopIntegration(connected: false, lastSync: now);
      expect(w.lastSync, isNull);
      expect(w.canSync, isFalse);
    });
  });

  group('Navegação', () {
    testWidgets('Configurações > Plano e assinatura abre a tela completa',
        (tester) async {
      register();
      await open(tester, settingsScreen());
      await tester.tap(find.text('Plano e assinatura'));
      await settleProfile(tester);
      expect(find.byType(PlanSubscriptionScreen), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('PLANO ATUAL'), findsOneWidget);
      expect(find.text('Gerenciar assinatura'), findsOneWidget);
      await tester.tap(find.byIcon(TablerIcons.chevron_left).last);
      await settleProfile(tester);
      expect(find.byType(PlanSubscriptionScreen), findsNothing);
    });

    testWidgets('Configurações > Integrações abre a tela oficial',
        (tester) async {
      register();
      await open(tester, settingsScreen());
      await tester.scrollUntilVisible(find.text('Integrações'), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Integrações'));
      await settleProfile(tester);
      expect(find.byType(IntegrationsScreen), findsOneWidget);
      expect(find.text('CONECTADAS'), findsOneWidget);
    });

    for (final (provider, name) in [
      (WearableProvider.whoop, 'WHOOP'),
      (WearableProvider.garmin, 'Garmin'),
      (WearableProvider.appleHealth, 'Apple Health'),
    ]) {
      testWidgets('$name conectado abre a tela universal', (tester) async {
        register();
        await open(tester, const IntegrationsScreen());
        await tester.tap(find.byKey(ValueKey('integration_${provider.name}')));
        await settleProfile(tester);
        final screen = tester.widget<WearableManagementScreen>(
            find.byType(WearableManagementScreen));
        expect(screen.provider, provider);
        if (provider == WearableProvider.appleHealth) {
          expect(find.text('Gerenciar permissões'), findsOneWidget);
          expect(find.textContaining('Desconectar'), findsNothing);
        } else {
          expect(find.text('Desconectar $name'), findsOneWidget);
        }
        await tester.tap(find.byIcon(TablerIcons.chevron_left).last);
        await settleProfile(tester);
        expect(find.byType(IntegrationsScreen), findsOneWidget);
      });
    }

    testWidgets('Wearables disponíveis; Em breve sem conexão fictícia',
        (tester) async {
      register(wearables: noneConnected());
      await open(tester, const IntegrationsScreen());
      expect(find.text('CONECTADAS'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('integrations_wearables')));
      await settleProfile(tester);
      expect(find.byType(WearablesAvailableScreen), findsOneWidget);
      for (final p in ['polar', 'coros', 'fitbit']) {
        final row = find.byKey(ValueKey('wearable_$p'));
        await tester.ensureVisible(row);
        await tester.tap(row);
        await settleProfile(tester, frames: 3);
        expect(find.byType(WearableManagementScreen), findsNothing);
      }
      expect(find.text('Em breve'), findsNWidgets(3));
      await tester.tap(find.byKey(const ValueKey('wearable_garmin')));
      await settleProfile(tester);
      expect(find.text('Configuração pendente'), findsWidgets);
      expect(find.textContaining('Desconectar'), findsNothing);
    });
  });

  group('Plano — estados', () {
    for (final (state, badge) in [
      (PlanState.free, 'FREE'),
      (PlanState.trial, 'TESTE'),
      (PlanState.canceledActive, 'CANCELADO'),
      (PlanState.expired, 'EXPIRADO'),
      (PlanState.billingIssue, 'PENDENTE'),
    ]) {
      testWidgets('estado ${state.name}', (tester) async {
        register(plan: PlanOverview(state: state));
        await open(tester, const PlanSubscriptionScreen());
        expect(find.text(badge), findsOneWidget);
        final upgrade = state == PlanState.free || state == PlanState.expired;
        expect(find.text('Assinar o BLDR CLUB'), upgrade ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('data desconhecida aparece como —', (tester) async {
      register();
      await open(tester, const PlanSubscriptionScreen());
      expect(find.text('—'), findsNWidgets(2));
    });
  });

  group('Layout', () {
    final screens = <String, Widget Function()>{
      'plan': () => const PlanSubscriptionScreen(),
      'integrations': () => IntegrationsScreen(now: () => now),
      'wearables': () => const WearablesAvailableScreen(),
      'whoop': () => WearableManagementScreen(
          provider: WearableProvider.whoop, now: () => now),
      'garmin': () =>
          const WearableManagementScreen(provider: WearableProvider.garmin),
      'apple_health': () => const WearableManagementScreen(
          provider: WearableProvider.appleHealth),
    };
    for (final MapEntry(key: name, value: build) in screens.entries) {
      for (final (width, scale, tag) in profileConfigs) {
        testWidgets('$name $tag sem overflow', (tester) async {
          register(
              plan: PlanOverview(
                  state: PlanState.active,
                  period: PlanPeriod.monthly,
                  nextDate: DateTime(2027, 1, 25),
                  nextDateIsRenewal: true),
              wearables: name == 'wearables' ? noneConnected() : null);
          await open(tester, build(), width: width, scale: scale);
          expect(tester.takeException(), isNull);
          await profileShot(tester, 'P5P7_v11', '${name}_$tag');
        });
      }
    }
  });
}
