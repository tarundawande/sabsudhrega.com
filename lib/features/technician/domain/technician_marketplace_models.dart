import '../../customer/data/marketplace_store.dart';
import '../../customer/domain/service_review.dart';

enum TechnicianMembership { free, paid }

enum TechnicianJobViewState {
  awaitingQuotation,
  quotationIssued,
  awaitingBooking,
  scheduled,
  working,
  awaitingCompletion,
  completed,
  cancelled,
}

class TechnicianIdentity {
  const TechnicianIdentity({
    required this.accountId,
    required this.providerId,
    required this.employeeId,
    required this.name,
    this.membership = TechnicianMembership.free,
    this.serviceRadiusKm = 10,
  });

  final String accountId;
  final String providerId;
  final String employeeId;
  final String name;
  final TechnicianMembership membership;
  final double serviceRadiusKm;

  TechnicianIdentity copyWith({
    TechnicianMembership? membership,
    double? serviceRadiusKm,
  }) => TechnicianIdentity(
    accountId: accountId,
    providerId: providerId,
    employeeId: employeeId,
    name: name,
    membership: membership ?? this.membership,
    serviceRadiusKm: serviceRadiusKm ?? this.serviceRadiusKm,
  );

  static TechnicianIdentity forAccount(String? accountId) {
    if (accountId == 'demo_technician' || accountId == null) {
      return const TechnicianIdentity(
        accountId: 'demo_technician',
        providerId: 'technician-2',
        employeeId: 'employee-rahul',
        name: 'Rahul Sharma',
      );
    }
    return TechnicianIdentity(
      accountId: accountId,
      providerId: 'provider-$accountId',
      employeeId: 'employee-$accountId',
      name: 'Technician',
      membership: TechnicianMembership.free,
    );
  }
}

class TechnicianLead {
  const TechnicianLead({
    required this.buyerId,
    required this.requirement,
    required this.providerId,
  });

  final String buyerId;
  final Requirement requirement;
  final String providerId;

  bool get isDirect => requirement.input.directId == providerId;
  bool get isOpen => !isDirect;
  bool get isLiveOffer => requirement.offered == providerId;
  bool get isAccepted => requirement.matchedId == providerId;
  bool get isTerminal => const {
    MarketState.cancelled,
    MarketState.completed,
    MarketState.unmatched,
  }.contains(requirement.state);
  bool get contactGranted =>
      isAccepted && requirement.customerChannels(providerId).isNotEmpty;
}

class MarketplaceTechnicianJob {
  const MarketplaceTechnicianJob({
    required this.buyerId,
    required this.requirement,
    required this.providerId,
  });

  final String buyerId;
  final Requirement requirement;
  final String providerId;

  TechnicianJobViewState get viewState => switch (requirement.state) {
    MarketState.quotation =>
      requirement.latest(JobAction.issueQuote) == null
          ? TechnicianJobViewState.awaitingQuotation
          : TechnicianJobViewState.quotationIssued,
    MarketState.confirmed => TechnicianJobViewState.awaitingBooking,
    MarketState.scheduled => TechnicianJobViewState.scheduled,
    MarketState.working =>
      requirement.latest(JobAction.workReport) == null
          ? TechnicianJobViewState.working
          : TechnicianJobViewState.awaitingCompletion,
    MarketState.completed => TechnicianJobViewState.completed,
    MarketState.cancelled ||
    MarketState.unmatched => TechnicianJobViewState.cancelled,
    _ => TechnicianJobViewState.awaitingQuotation,
  };

  bool get contactGranted =>
      requirement.customerChannels(providerId).isNotEmpty;
}

class TechnicianDashboardSnapshot {
  const TechnicianDashboardSnapshot({
    required this.leads,
    required this.jobs,
    required this.primaryLocation,
    required this.reviews,
  });

  final List<TechnicianLead> leads;
  final List<MarketplaceTechnicianJob> jobs;
  final String? primaryLocation;
  final List<PublishedServiceReview> reviews;

  int get activeJobs => jobs
      .where(
        (job) => !const {
          TechnicianJobViewState.completed,
          TechnicianJobViewState.cancelled,
        }.contains(job.viewState),
      )
      .length;

  int get pendingPayments => jobs
      .where(
        (job) =>
            job.requirement.invoiceId != null &&
            job.requirement.receiptId == null,
      )
      .fold(0, (sum, job) => sum + job.requirement.totalPaise);

  double? get averageRating => reviews.isEmpty
      ? null
      : reviews.fold<int>(0, (sum, review) => sum + review.stars) /
            reviews.length;
}
