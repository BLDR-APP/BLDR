/// Aviso de assinatura na exclusão de conta, pelo canal REAL (P7).
/// A assinatura ativa nunca bloqueia a exclusão.
enum DeletionSubscriptionNotice {
  /// Sem assinatura ativa.
  none,

  /// Stripe legado: o backend cancela a assinatura junto com a conta.
  stripeCanceledByBldr,

  /// App Store / Google Play (RevenueCat): só o usuário cancela na loja.
  storeManagedByUser,
}

DeletionSubscriptionNotice deletionSubscriptionNotice({
  required bool clubAccess,
  required String? subscriptionStatus,
  required String? stripeSubscriptionId,
}) {
  final active = subscriptionStatus == 'active' ||
      subscriptionStatus == 'trialing';
  if (active && (stripeSubscriptionId ?? '').isNotEmpty) {
    return DeletionSubscriptionNotice.stripeCanceledByBldr;
  }
  if (active || clubAccess) return DeletionSubscriptionNotice.storeManagedByUser;
  return DeletionSubscriptionNotice.none;
}
