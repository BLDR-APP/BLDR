import 'package:bldr_fitness/features/subscription/domain/entities/revenue_cat_models.dart';
import 'package:bldr_fitness/models/subscription_plan.dart';

/// Estado do plano exibido em Configurações > Plano e assinatura (158:135).
enum PlanState {
  free,
  active,
  trial,
  canceledActive,
  expired,
  billingIssue,
}

/// Onde a assinatura é gerenciada. Define a ação "Gerenciar".
enum PlanChannel { appStore, playStore, stripe, other, none }

enum PlanPeriod { monthly, annual }

/// Visão consolidada e **somente com dados reais**: campos desconhecidos
/// ficam nulos e a tela mostra "—" / indisponível.
class PlanOverview {
  final PlanState state;
  final PlanChannel channel;
  final PlanPeriod? period;

  /// Próxima cobrança (renova) ou fim do acesso (não renova / teste).
  final DateTime? nextDate;
  final bool nextDateIsRenewal;
  final String? managementUrl;

  const PlanOverview({
    required this.state,
    this.channel = PlanChannel.none,
    this.period,
    this.nextDate,
    this.nextDateIsRenewal = false,
    this.managementUrl,
  });

  static const free = PlanOverview(state: PlanState.free);

  bool get hasClubAccess => switch (state) {
        PlanState.active ||
        PlanState.trial ||
        PlanState.canceledActive ||
        PlanState.billingIssue =>
          true,
        PlanState.free || PlanState.expired => false,
      };

  /// Pode comprar pelo RevenueCat (sem acesso ativo).
  bool get canUpgrade => !hasClubAccess;
}

/// Regra pura. Prioridade: RevenueCat ativo → registro legado (Stripe/Apple)
/// → [clubAccess] canônico (ResolveClubAccess), que nunca é contrariado.
PlanOverview resolvePlanOverview({
  UserSubscription? legacy,
  RevenueCatCustomerInfo? revenueCat,
  required bool clubAccess,
  required DateTime now,
}) {
  final rc = revenueCat;
  if (rc != null && rc.hasClubAccess) {
    final state = rc.billingIssueDetectedAt != null
        ? PlanState.billingIssue
        : rc.isTrial
            ? PlanState.trial
            : rc.willRenew == false
                ? PlanState.canceledActive
                : PlanState.active;
    return PlanOverview(
      state: state,
      channel: switch (rc.store) {
        RevenueCatStore.appStore => PlanChannel.appStore,
        RevenueCatStore.playStore => PlanChannel.playStore,
        RevenueCatStore.stripe => PlanChannel.stripe,
        null => PlanChannel.none,
        _ => PlanChannel.other,
      },
      nextDate: rc.expirationDate,
      nextDateIsRenewal: rc.willRenew == true && !rc.isTrial,
      managementUrl: rc.managementUrl,
    );
  }

  final l = legacy;
  if (l != null) {
    final periodEnd = l.currentPeriodEnd;
    final stillValid = periodEnd != null && periodEnd.isAfter(now);
    final state = switch (l.status) {
      'trialing' => PlanState.trial,
      'active' when l.canceledAt != null => PlanState.canceledActive,
      'active' => PlanState.active,
      'past_due' || 'unpaid' || 'incomplete' => PlanState.billingIssue,
      'canceled' when stillValid => PlanState.canceledActive,
      _ => PlanState.expired,
    };
    final overview = PlanOverview(
      state: state,
      channel: l.stripeSubscriptionId != null
          ? PlanChannel.stripe
          : PlanChannel.other,
      period: switch (l.billingPeriod) {
        'monthly' || 'month' => PlanPeriod.monthly,
        'annual' || 'yearly' || 'year' => PlanPeriod.annual,
        _ => null,
      },
      nextDate: state == PlanState.trial ? (l.trialEnd ?? periodEnd) : periodEnd,
      nextDateIsRenewal: state == PlanState.active,
    );
    if (!overview.hasClubAccess && clubAccess) {
      return const PlanOverview(state: PlanState.active);
    }
    return overview;
  }

  return clubAccess ? const PlanOverview(state: PlanState.active) : PlanOverview.free;
}
