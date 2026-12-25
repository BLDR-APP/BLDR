import 'package:flutter_stripe/flutter_stripe.dart' show BillingDetails;

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/models/subscription_plan.dart';
import 'package:bldr_fitness/services/payment_service.dart'
    show PaymentIntentResponse, PaymentResult;
import 'package:bldr_fitness/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:bldr_fitness/features/subscription/domain/repositories/revenue_cat_service.dart';
import 'package:bldr_fitness/features/subscription/domain/rules/plan_overview.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';

class GetSubscriptionPlans {
  final SubscriptionRepository _repo;
  const GetSubscriptionPlans(this._repo);

  Future<Result<List<SubscriptionPlan>>> call() => _repo.plans();
}

class GetCurrentSubscription {
  final SubscriptionRepository _repo;
  const GetCurrentSubscription(this._repo);

  Future<Result<UserSubscription?>> call() => _repo.currentSubscription();
}

class CreateStripeSubscription {
  final SubscriptionRepository _repo;
  const CreateStripeSubscription(this._repo);

  Future<Result<PaymentIntentResponse>> call({
    required String planId,
    required String billingPeriod,
    String? couponCode,
  }) =>
      _repo.createStripeSubscription(
          planId: planId, billingPeriod: billingPeriod, couponCode: couponCode);
}

class ProcessStripePayment {
  final SubscriptionRepository _repo;
  const ProcessStripePayment(this._repo);

  Future<Result<PaymentResult>> call({
    required String clientSecret,
    required BillingDetails billingDetails,
  }) =>
      _repo.processStripePayment(
          clientSecret: clientSecret, billingDetails: billingDetails);
}

class ProcessApplePurchase {
  final SubscriptionRepository _repo;
  const ProcessApplePurchase(this._repo);

  Future<Result<bool>> call(String productId) =>
      _repo.processApplePurchase(productId);
}

class CancelSubscription {
  final SubscriptionRepository _repo;
  const CancelSubscription(this._repo);

  Future<Result<bool>> call() => _repo.cancelSubscription();
}

class WatchPurchaseSuccess {
  final SubscriptionRepository _repo;
  const WatchPurchaseSuccess(this._repo);

  Stream<bool> call() => _repo.purchaseSuccessStream;
}

class WatchPurchaseError {
  final SubscriptionRepository _repo;
  const WatchPurchaseError(this._repo);

  Stream<String> call() => _repo.purchaseErrorStream;
}

/// Plano e assinatura (158:135): combina o registro legado, o RevenueCat e o
/// acesso canônico. Falha do RevenueCat não derruba a tela (dados ficam
/// indisponíveis); falha do legado vira erro.
class GetPlanOverview {
  final SubscriptionRepository _repo;
  final RevenueCatService _revenueCat;
  final ResolveClubAccess _access;
  final DateTime Function() _now;

  GetPlanOverview(this._repo, this._revenueCat, this._access,
      {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  Future<Result<PlanOverview>> call() async {
    final legacy = await _repo.currentSubscription();
    final failure = legacy.failureOrNull;
    if (failure != null) return Result.failure(failure);
    final rc = _revenueCat.billingEnabled
        ? (await _revenueCat.getCustomerInfo()).valueOrNull
        : null;
    final access = (await _access()).valueOrNull ?? false;
    return Result.success(resolvePlanOverview(
      legacy: legacy.valueOrNull,
      revenueCat: rc,
      clubAccess: access,
      now: _now(),
    ));
  }
}

/// Restaurar compras (RevenueCat). Indisponível quando o billing está
/// desligado no build.
class RestoreClubPurchases {
  final RevenueCatService _revenueCat;
  const RestoreClubPurchases(this._revenueCat);

  bool get available => _revenueCat.billingEnabled;

  Future<Result<bool>> call() async {
    final r = await _revenueCat.restorePurchases();
    final f = r.failureOrNull;
    if (f != null) return Result.failure(f);
    return Result.success(r.valueOrNull?.hasClubAccess ?? false);
  }
}

/// BL-25 — proteção contra assinatura duplicada.
///
/// Política oficial: novas assinaturas só pelo RevenueCat (lojas); o Stripe
/// é infraestrutura legada. Antes de QUALQUER compra do BLDR CLUB, a
/// elegibilidade é decidida pelo mesmo resolvedor da tela Plano e assinatura
/// ([GetPlanOverview] → [PlanOverview.hasClubAccess]), que já combina o
/// registro Stripe legado, o entitlement do RevenueCat e o acesso canônico
/// ([ResolveClubAccess]). Não altera nenhuma regra do RevenueCat.
///
/// - Assinatura vigente (ativa, teste, cancelada ainda no período ou com
///   problema de cobrança), em qualquer canal → compra bloqueada.
/// - Free ou expirada → compra liberada (inclusive o Stripe legado depois do
///   fim efetivo do período).
/// - Falha ao consultar o estado → compra NÃO prossegue (fail-closed): uma
///   segunda cobrança é pior que pedir para tentar de novo.
/// - Restaurar compras NÃO passa por aqui (nunca bloqueado).
class CheckClubPurchaseEligibility {
  final GetPlanOverview _overview;
  const CheckClubPurchaseEligibility(this._overview);

  Future<Result<ClubPurchaseEligibility>> call() async {
    final r = await _overview();
    final f = r.failureOrNull;
    if (f != null) return Result.failure(f);
    final o = r.valueOrNull!;
    return Result.success(o.hasClubAccess
        ? ClubPurchaseEligibility.blocked(o.channel)
        : const ClubPurchaseEligibility.allowed());
  }
}

class ClubPurchaseEligibility {
  final bool allowed;

  /// Canal da assinatura vigente que bloqueia a compra.
  final PlanChannel existingChannel;

  const ClubPurchaseEligibility.allowed()
      : allowed = true,
        existingChannel = PlanChannel.none;
  const ClubPurchaseEligibility.blocked(this.existingChannel) : allowed = false;
}
