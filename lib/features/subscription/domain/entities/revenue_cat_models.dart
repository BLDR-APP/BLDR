enum RevenueCatPackagePeriod { weekly, monthly, annual }

class RevenueCatPackage {
  final String identifier;
  final String productIdentifier;
  final RevenueCatPackagePeriod period;
  final String localizedPrice;
  final String currencyCode;

  const RevenueCatPackage({
    required this.identifier,
    required this.productIdentifier,
    required this.period,
    required this.localizedPrice,
    required this.currencyCode,
  });
}

class RevenueCatOffering {
  final String identifier;
  final List<RevenueCatPackage> packages;

  const RevenueCatOffering({
    required this.identifier,
    required this.packages,
  });

  RevenueCatPackage? packageFor(RevenueCatPackagePeriod period) {
    for (final package in packages) {
      if (package.period == period) return package;
    }
    return null;
  }
}

/// Canal de compra reportado pelo RevenueCat para o entitlement do Club.
enum RevenueCatStore { appStore, playStore, stripe, promotional, other }

class RevenueCatCustomerInfo {
  final String? appUserId;
  final bool hasClubAccess;

  /// Detalhes do entitlement `bldr_club` ativo (nulos quando o SDK não
  /// informa). Nunca preenchidos com valores presumidos.
  final DateTime? expirationDate;
  final bool? willRenew;
  final bool isTrial;
  final DateTime? billingIssueDetectedAt;
  final RevenueCatStore? store;
  final String? productIdentifier;
  final String? managementUrl;

  const RevenueCatCustomerInfo({
    required this.appUserId,
    required this.hasClubAccess,
    this.expirationDate,
    this.willRenew,
    this.isTrial = false,
    this.billingIssueDetectedAt,
    this.store,
    this.productIdentifier,
    this.managementUrl,
  });
}

enum RevenueCatPurchaseStatus { success, cancelled, pending }

class RevenueCatPurchaseResult {
  final RevenueCatPurchaseStatus status;
  final RevenueCatCustomerInfo? customerInfo;

  const RevenueCatPurchaseResult({
    required this.status,
    this.customerInfo,
  });
}

enum RevenueCatPaywallResult {
  notPresented,
  cancelled,
  purchased,
  restored,
  error,
}
