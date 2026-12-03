import '../../customer/data/marketplace_store.dart';
import '../data/technician_repository.dart';
import '../domain/technician_marketplace_models.dart';

abstract interface class TechnicianMarketplaceRepository {
  Future<List<TechnicianLead>> leads();
  Future<List<MarketplaceTechnicianJob>> jobs();
  Future<TechnicianDashboardSnapshot> dashboard();
  Future<TechnicianLead> respond(TechnicianLead lead, LeadAction action);
  Future<MarketplaceTechnicianJob> perform(
    MarketplaceTechnicianJob job,
    JobAction action, {
    String text,
    DateTime? slot,
    int? visitPaise,
    int? labourPaise,
    int? partsPaise,
    int? expiryDays,
  });
}

class DemoTechnicianMarketplaceRepository
    implements TechnicianMarketplaceRepository {
  const DemoTechnicianMarketplaceRepository({required this.identity});

  final TechnicianIdentity identity;

  Future<List<TechnicianLead>> _all() async => [
    for (final (buyerId, requirement)
        in await MarketplaceStore.providerRequirements(identity.providerId))
      TechnicianLead(
        buyerId: buyerId,
        requirement: requirement,
        providerId: identity.providerId,
      ),
  ];

  @override
  Future<List<TechnicianLead>> leads() async => (await _all())
      .where((lead) => lead.isLiveOffer && !lead.isAccepted)
      .toList();

  Future<List<TechnicianLead>> history() async => (await _all())
      .where((lead) => !lead.isLiveOffer && !lead.isAccepted)
      .where(
        (lead) => lead.requirement.history.any(
          (event) => event['provider'] == identity.providerId,
        ),
      )
      .toList();

  @override
  Future<List<MarketplaceTechnicianJob>> jobs() async => (await _all())
      .where((lead) => lead.isAccepted)
      .map(
        (lead) => MarketplaceTechnicianJob(
          buyerId: lead.buyerId,
          requirement: lead.requirement,
          providerId: identity.providerId,
        ),
      )
      .toList();

  @override
  Future<TechnicianDashboardSnapshot> dashboard() async {
    final leads = await this.leads();
    final jobs = await this.jobs();
    final locations = await const DemoTechnicianRepository().loadLocations();
    final primary = locations
        .where((location) => location.isPrimary)
        .firstOrNull;
    return TechnicianDashboardSnapshot(
      leads: leads,
      jobs: jobs,
      primaryLocation: primary?.display,
      reviews: await MarketplaceStore.publishedFor(identity.providerId),
    );
  }

  @override
  Future<TechnicianLead> respond(TechnicianLead lead, LeadAction action) async {
    if (!lead.isLiveOffer || lead.requirement.deadline == null) {
      throw StateError('This offer is no longer active');
    }
    await MarketplaceStore(
      owner: lead.buyerId,
      pool: await demoCandidates(),
    ).respond(
      lead.requirement.id,
      identity.providerId,
      lead.requirement.deadline!,
      action,
    );
    final updated = (await _all()).firstWhere(
      (item) =>
          item.buyerId == lead.buyerId &&
          item.requirement.id == lead.requirement.id,
    );
    return updated;
  }

  @override
  Future<MarketplaceTechnicianJob> perform(
    MarketplaceTechnicianJob job,
    JobAction action, {
    String text = '',
    DateTime? slot,
    int? visitPaise,
    int? labourPaise,
    int? partsPaise,
    int? expiryDays,
  }) async {
    final updated = await MarketplaceStore.providerPerform(
      buyerId: job.buyerId,
      providerId: identity.providerId,
      requirementId: job.requirement.id,
      action: action,
      text: text,
      slot: slot,
      visitPaise: visitPaise,
      labourPaise: labourPaise,
      partsPaise: partsPaise,
      expiryDays: expiryDays,
    );
    return MarketplaceTechnicianJob(
      buyerId: job.buyerId,
      requirement: updated,
      providerId: identity.providerId,
    );
  }
}
