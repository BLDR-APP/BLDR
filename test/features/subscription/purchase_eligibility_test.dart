import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/subscription/domain/entities/revenue_cat_models.dart';
import 'package:bldr_fitness/features/subscription/domain/repositories/revenue_cat_service.dart';
import 'package:bldr_fitness/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:bldr_fitness/features/subscription/domain/rules/plan_overview.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/subscription_usecases.dart';
import 'package:bldr_fitness/models/subscription_plan.dart';

/// BL-25 — usuários com assinaturas de canais diferentes. Fakes apenas.
final now = DateTime.utc(2026, 12, 25, 12);

class FakeRepo implements SubscriptionRepository {
  Result<UserSubscription?> sub;
  FakeRepo(this.sub);
  @override
  Future<Result<UserSubscription?>> currentSubscription() async => sub;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeRc implements RevenueCatService {
  RevenueCatCustomerInfo? info;
  bool enabled;
  int restores = 0;
  FakeRc({this.info, this.enabled = true});
  @override
  bool get billingEnabled => enabled;
  @override
  Future<Result<RevenueCatCustomerInfo>> getCustomerInfo() async => info == null
      ? const Result.failure(ServerFailure('rc off'))
      : Result.success(info!);
  @override
  Future<Result<RevenueCatCustomerInfo>> restorePurchases() async {
    restores++;
    return Result.success(info ??
        const RevenueCatCustomerInfo(appUserId: 'u1', hasClubAccess: false));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeAccess implements ResolveClubAccess {
  bool value;
  FakeAccess(this.value);
  @override
  Future<Result<bool>> call() async => Result.success(value);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

UserSubscription stripe(String status, {DateTime? end, DateTime? canceledAt}) =>
    UserSubscription(
      id: 's1',
      userId: 'u1',
      planId: 'p',
      stripeSubscriptionId: 'sub_1',
      status: status,
      billingPeriod: 'monthly',
      currentPeriodEnd: end,
      canceledAt: canceledAt,
      createdAt: now,
      updatedAt: now,
    );

Future<ClubPurchaseEligibility?> check({
  UserSubscription? legacy,
  RevenueCatCustomerInfo? rc,
  bool access = false,
  bool legacyFails = false,
}) async {
  final overview = GetPlanOverview(
    FakeRepo(legacyFails
        ? const Result.failure(NetworkFailure())
        : Result.success(legacy)),
    FakeRc(info: rc),
    FakeAccess(access),
    now: () => now,
  );
  return (await CheckClubPurchaseEligibility(overview)()).valueOrNull;
}

const storeActive = RevenueCatCustomerInfo(
  appUserId: 'u1',
  hasClubAccess: true,
  willRenew: true,
  store: RevenueCatStore.appStore,
);

void main() {
  final future = now.add(const Duration(days: 10));
  final past = now.subtract(const Duration(days: 1));

  test('Free: compra liberada', () async {
    final e = await check();
    expect(e!.allowed, isTrue);
  });

  test('Stripe legado ativo: bloqueia nova compra', () async {
    final e = await check(legacy: stripe('active', end: future), access: true);
    expect(e!.allowed, isFalse);
    expect(e.existingChannel, PlanChannel.stripe);
  });

  test('Stripe cancelado ainda vigente: bloqueia até o fim do período',
      () async {
    final e = await check(
        legacy: stripe('canceled', end: future, canceledAt: past),
        access: true);
    expect(e!.allowed, isFalse);
  });

  test('Stripe com falha de cobrança: bloqueia (assinatura ainda existe)',
      () async {
    final e = await check(legacy: stripe('past_due', end: future), access: true);
    expect(e!.allowed, isFalse);
  });

  test('Stripe encerrado de fato: libera assinar pelo RevenueCat', () async {
    final e = await check(legacy: stripe('canceled', end: past));
    expect(e!.allowed, isTrue);
  });

  test('Loja (RevenueCat) ativa: bloqueia segunda compra', () async {
    final e = await check(rc: storeActive, access: true);
    expect(e!.allowed, isFalse);
    expect(e.existingChannel, PlanChannel.appStore);
  });

  test('RevenueCat expirado e Stripe expirado: libera', () async {
    final e = await check(
        legacy: stripe('canceled', end: past),
        rc: const RevenueCatCustomerInfo(appUserId: 'u1', hasClubAccess: false));
    expect(e!.allowed, isTrue);
  });

  test('acesso canônico sem registro (cortesia/admin): bloqueia', () async {
    final e = await check(access: true);
    expect(e!.allowed, isFalse);
  });

  test('falha ao consultar: não compra (fail-closed)', () async {
    final e = await check(legacyFails: true);
    expect(e, isNull);
  });

  test('restaurar compras não passa pela proteção', () async {
    final rc = FakeRc(info: storeActive);
    final r = await RestoreClubPurchases(rc)();
    expect(rc.restores, 1);
    expect(r.valueOrNull, isTrue);
  });
}
