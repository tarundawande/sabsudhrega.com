import '../../customer/data/marketplace_store.dart';

class CompanyMarketplaceIdentity {
  const CompanyMarketplaceIdentity({
    required this.accountId,
    required this.providerId,
    required this.name,
  });

  final String accountId;
  final String providerId;
  final String name;

  static CompanyMarketplaceIdentity forAccount(String? accountId) {
    final id = accountId ?? 'demo_business';
    return CompanyMarketplaceIdentity(
      accountId: id,
      providerId: id == 'demo_business' ? 'company-1' : 'company-$id',
      name: id == 'demo_business'
          ? 'CoolCare Services Pvt. Ltd.'
          : 'Service Provider Company',
    );
  }
}

class CompanyMarketplaceLead {
  const CompanyMarketplaceLead({
    required this.buyerId,
    required this.requirement,
    required this.providerId,
  });

  final String buyerId;
  final Requirement requirement;
  final String providerId;

  bool get isLiveOffer => requirement.offered == providerId;
  bool get isAccepted => requirement.matchedId == providerId;
  bool get contactGranted =>
      isAccepted && requirement.customerChannels(providerId).isNotEmpty;

  String get historyCode =>
      requirement.history.lastWhere(
            (event) => event['provider'] == providerId,
            orElse: () => const <String, dynamic>{},
          )['code']
          as String? ??
      'closed';

  String get historyLabel => switch (historyCode) {
    'decline' => 'Declined',
    'timeout' => 'Expired',
    'completed' => 'Handled',
    'cancelled' => 'Closed',
    _ when isAccepted => 'Handled',
    _ => historyCode,
  };
}

class CompanyMarketplaceJob {
  const CompanyMarketplaceJob({
    required this.buyerId,
    required this.requirement,
    required this.providerId,
  });

  final String buyerId;
  final Requirement requirement;
  final String providerId;

  bool get contactGranted =>
      requirement.customerChannels(providerId).isNotEmpty;
}
