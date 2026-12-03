import '../../customer/data/marketplace_store.dart';
import '../../workforce/data/workforce_repository.dart';
import '../domain/company_marketplace_models.dart';

class CompanyMarketplaceRepository {
  const CompanyMarketplaceRepository({required this.identity});

  final CompanyMarketplaceIdentity identity;

  Future<List<CompanyMarketplaceLead>> _all() async => [
    for (final (buyerId, requirement)
        in await MarketplaceStore.providerRequirements(identity.providerId))
      CompanyMarketplaceLead(
        buyerId: buyerId,
        requirement: requirement,
        providerId: identity.providerId,
      ),
  ];

  Future<List<CompanyMarketplaceLead>> leads() async => (await _all())
      .where((lead) => lead.isLiveOffer && !lead.isAccepted)
      .toList();

  Future<List<CompanyMarketplaceLead>> history() async => (await _all())
      .where(
        (lead) =>
            !lead.isLiveOffer &&
            (!lead.isAccepted ||
                lead.requirement.state == MarketState.completed ||
                lead.requirement.state == MarketState.cancelled),
      )
      .where(
        (lead) => lead.requirement.history.any(
          (event) => event['provider'] == identity.providerId,
        ),
      )
      .toList();

  Future<List<CompanyMarketplaceJob>> jobs() async => (await _all())
      .where((lead) => lead.isAccepted)
      .map(
        (lead) => CompanyMarketplaceJob(
          buyerId: lead.buyerId,
          requirement: lead.requirement,
          providerId: identity.providerId,
        ),
      )
      .toList();

  Future<CompanyMarketplaceLead> respond(
    CompanyMarketplaceLead lead,
    LeadAction action,
  ) async {
    if (!lead.isLiveOffer || lead.requirement.deadline == null) {
      throw StateError('This Company offer is no longer active.');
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
    if (action == LeadAction.accept) {
      final accepted = (await _all()).firstWhere(
        (item) =>
            item.buyerId == lead.buyerId &&
            item.requirement.id == lead.requirement.id,
      );
      await WorkforceRepository(companyId: identity.accountId)
          .addMarketplaceJob(
            buyerId: accepted.buyerId,
            requirement: accepted.requirement,
            providerId: identity.providerId,
            actorRole: 'companyOwner',
          );
    }
    return (await _all()).firstWhere(
      (item) =>
          item.buyerId == lead.buyerId &&
          item.requirement.id == lead.requirement.id,
    );
  }

  Future<CompanyMarketplaceJob> perform(
    CompanyMarketplaceJob job,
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
    return CompanyMarketplaceJob(
      buyerId: job.buyerId,
      requirement: updated,
      providerId: identity.providerId,
    );
  }
}
