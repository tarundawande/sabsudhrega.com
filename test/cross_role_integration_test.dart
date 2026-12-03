import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/company/data/company_marketplace_repository.dart';
import 'package:sabsudhrega_frontend/features/company/domain/company_marketplace_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/data/corporate_enterprise_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/service_review.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_marketplace_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_marketplace_models.dart';
import 'package:sabsudhrega_frontend/features/workforce/data/workforce_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  RequirementInput input({required ProviderChoice type, String? directId}) =>
      RequirementInput(
        title: 'Electrical maintenance request',
        description:
            'Inspect and repair the electrical panel at the Pune facility.',
        category: 'Electrical',
        subcategory: 'Repair',
        area: 'Pune',
        address: 'Pune facility',
        when: DateTime.now().add(const Duration(days: 1)),
        type: type,
        directId: directId,
        channels: const {Channel.message},
        consent: true,
        commercial: true,
      );

  Candidate candidate(String id, ProviderChoice type) => Candidate(
    id,
    id == 'company-1' ? 'CoolCare Services' : 'Rahul Sharma',
    type,
    const ['Electrical'],
    'Pune',
    2,
    'paid',
    specialties: const {'Repair', 'Inspection', 'Maintenance'},
  );

  Future<void> exerciseTechnician(String buyerId) async {
    final store = MarketplaceStore(
      owner: buyerId,
      pool: [candidate('technician-2', ProviderChoice.individual)],
    );
    await store.submit(input(type: ProviderChoice.individual));
    final repository = DemoTechnicianMarketplaceRepository(
      identity: TechnicianIdentity.forAccount('demo_technician'),
    );
    final lead = (await repository.leads()).single;
    final accepted = await repository.respond(lead, LeadAction.accept);
    final job = MarketplaceTechnicianJob(
      buyerId: buyerId,
      requirement: accepted.requirement,
      providerId: 'technician-2',
    );
    final quoted = await repository.perform(job, JobAction.issueQuote);
    expect(quoted.requirement.state, MarketState.quotation);
    expect(
      quoted.requirement.customerChannels('technician-2'),
      contains(Channel.message),
    );
  }

  Future<void> exerciseCompany(String buyerId) async {
    final store = MarketplaceStore(
      owner: buyerId,
      pool: [candidate('company-1', ProviderChoice.company)],
    );
    await store.submit(input(type: ProviderChoice.company));
    final repository = CompanyMarketplaceRepository(
      identity: CompanyMarketplaceIdentity.forAccount('demo_business'),
    );
    final lead = (await repository.leads()).single;
    final accepted = await repository.respond(lead, LeadAction.accept);
    final job = CompanyMarketplaceJob(
      buyerId: buyerId,
      requirement: accepted.requirement,
      providerId: 'company-1',
    );
    final quoted = await repository.perform(job, JobAction.issueQuote);
    expect(quoted.requirement.state, MarketState.quotation);
    expect(
      quoted.requirement.customerChannels('company-1'),
      contains(Channel.message),
    );
  }

  test('Customer to Individual Technician uses the shared lifecycle', () async {
    await exerciseTechnician('customer-a');
  });

  test(
    'Customer to Service Provider Company uses the shared lifecycle',
    () async {
      await exerciseCompany('customer-a');
    },
  );

  test(
    'Corporate to Individual Technician uses the shared lifecycle',
    () async {
      final repository = CorporateEnterpriseRepository(
        organizationId: 'corporate-a',
      );
      final requirementId = await repository.submitMarketplaceRequirement(
        title: 'Corporate electrical inspection',
        description:
            'Inspect the corporate panel and provide a repair quotation.',
        category: 'Electrical',
        subcategory: 'Repair',
        area: 'Pune',
        address: 'Plant 1 Pune',
        directProviderId: 'technician-2',
        type: ProviderChoice.individual,
      );
      final provider = DemoTechnicianMarketplaceRepository(
        identity: TechnicianIdentity.forAccount('demo_technician'),
      );
      final lead = (await provider.leads()).firstWhere(
        (item) =>
            item.buyerId == 'corporate-a' &&
            item.requirement.id == requirementId,
      );
      final accepted = await provider.respond(lead, LeadAction.accept);
      expect(accepted.isAccepted, isTrue);
    },
  );

  test(
    'Corporate to Service Provider Company uses the shared lifecycle',
    () async {
      final repository = CorporateEnterpriseRepository(
        organizationId: 'corporate-a',
      );
      final requirementId = await repository.submitMarketplaceRequirement(
        title: 'Corporate HVAC service',
        description:
            'Inspect the corporate HVAC unit and provide a maintenance quote.',
        category: 'AC Repair',
        subcategory: 'Repair',
        area: 'Mumbai',
        address: 'Plant 1 Mumbai',
        directProviderId: 'company-1',
        type: ProviderChoice.company,
      );
      final provider = CompanyMarketplaceRepository(
        identity: CompanyMarketplaceIdentity.forAccount('demo_business'),
      );
      final lead = (await provider.leads()).firstWhere(
        (item) =>
            item.buyerId == 'corporate-a' &&
            item.requirement.id == requirementId,
      );
      final accepted = await provider.respond(lead, LeadAction.accept);
      expect(accepted.isAccepted, isTrue);
    },
  );

  test('direct requirements never spill to a different provider', () async {
    final store = MarketplaceStore(
      owner: 'customer-direct',
      pool: [
        candidate('company-1', ProviderChoice.company),
        candidate('technician-2', ProviderChoice.individual),
      ],
    );
    final request = await store.submit(
      RequirementInput(
        title: 'Direct company request',
        description:
            'Request a direct inspection from the selected company only.',
        category: 'Electrical',
        subcategory: 'Repair',
        area: 'Pune',
        address: 'Pune site',
        when: DateTime.now().add(const Duration(days: 1)),
        type: ProviderChoice.company,
        directId: 'company-1',
        channels: const {Channel.message},
        consent: true,
      ),
    );
    expect(request.queue, ['company-1']);
    expect(request.offered, 'company-1');
  });

  test('paid-first dispatch advances to an eligible free fallback', () async {
    final paid = candidate('technician-2', ProviderChoice.individual);
    final free = Candidate(
      'technician-3',
      'Free Technician',
      ProviderChoice.individual,
      const ['Electrical'],
      'Pune',
      3,
      'free',
      specialties: const {'Repair'},
    );
    final store = MarketplaceStore(owner: 'dispatch-buyer', pool: [paid, free]);
    final request = await store.submit(input(type: ProviderChoice.individual));
    expect(request.queue, ['technician-2', 'technician-3']);
    expect(request.offered, 'technician-2');
    final declined = await store.respond(
      request.id,
      'technician-2',
      request.deadline!,
      LeadAction.decline,
    );
    expect(declined.offered, 'technician-3');
    final accepted = await store.respond(
      request.id,
      'technician-3',
      declined.deadline!,
      LeadAction.accept,
    );
    expect(accepted.matchedId, 'technician-3');
    expect(accepted.customerChannels('technician-3'), {Channel.message});
  });

  test(
    'contact consent and unauthorized provider actions fail closed',
    () async {
      final store = MarketplaceStore(
        owner: 'protected-buyer',
        pool: [candidate('technician-2', ProviderChoice.individual)],
      );
      expect(
        () => store.submit(
          RequirementInput(
            title: 'Missing contact consent',
            description: 'A valid description with no communication channel.',
            category: 'Electrical',
            subcategory: 'Repair',
            area: 'Pune',
            address: 'Pune facility',
            when: DateTime.now().add(const Duration(days: 1)),
            type: ProviderChoice.individual,
            channels: const {},
            consent: false,
          ),
        ),
        throwsArgumentError,
      );
      final request = await store.submit(
        input(type: ProviderChoice.individual),
      );
      final accepted = await store.respond(
        request.id,
        'technician-2',
        request.deadline!,
        LeadAction.accept,
      );
      expect(
        () => MarketplaceStore.providerPerform(
          buyerId: 'protected-buyer',
          providerId: 'technician-3',
          requirementId: accepted.id,
          action: JobAction.issueQuote,
        ),
        throwsStateError,
      );
      expect(accepted.providerChannels('technician-3'), isEmpty);
    },
  );

  test(
    'buyer partitions persist independently across account switching',
    () async {
      final first = MarketplaceStore(
        owner: 'buyer-one',
        pool: [candidate('technician-2', ProviderChoice.individual)],
      );
      final second = MarketplaceStore(
        owner: 'buyer-two',
        pool: [candidate('technician-2', ProviderChoice.individual)],
      );
      final firstRequest = await first.submit(
        input(type: ProviderChoice.individual),
      );
      final secondRequest = await second.submit(
        input(type: ProviderChoice.individual),
      );
      expect((await first.list()).single.id, firstRequest.id);
      expect((await second.list()).single.id, secondRequest.id);
      expect((await first.list()).single.id, isNot(secondRequest.id));
    },
  );

  Future<void> completeLifecycle({
    required String buyerId,
    required ProviderChoice type,
    required String providerId,
    required bool company,
  }) async {
    final buyer = MarketplaceStore(
      owner: buyerId,
      pool: [candidate(providerId, type)],
    );
    final request = await buyer.submit(input(type: type, directId: providerId));
    final dynamic provider = company
        ? CompanyMarketplaceRepository(
            identity: CompanyMarketplaceIdentity.forAccount('demo_business'),
          )
        : DemoTechnicianMarketplaceRepository(
            identity: TechnicianIdentity.forAccount('demo_technician'),
          );
    final lead = (await provider.leads()).singleWhere(
      (item) => item.buyerId == buyerId && item.requirement.id == request.id,
    );
    final accepted = await provider.respond(lead, LeadAction.accept);
    expect(accepted.isAccepted, isTrue);
    if (company) {
      expect(
        (await WorkforceRepository(
          companyId: 'demo_business',
        ).jobs()).where((job) => job.serviceRequestId == request.id),
        hasLength(1),
      );
    }

    Future<Requirement> current() async =>
        (await buyer.list()).singleWhere((item) => item.id == request.id);
    Future<Requirement> customerAction(
      JobAction action, {
      String text = '',
    }) async => buyer.perform(await current(), action, text: text);

    final acceptedJob = company
        ? CompanyMarketplaceJob(
            buyerId: buyerId,
            requirement: accepted.requirement,
            providerId: providerId,
          )
        : MarketplaceTechnicianJob(
            buyerId: buyerId,
            requirement: accepted.requirement,
            providerId: providerId,
          );
    final quoted = await provider.perform(acceptedJob, JobAction.issueQuote);
    expect(
      (quoted.requirement as Requirement).latest(JobAction.issueQuote),
      isNotNull,
    );
    await customerAction(JobAction.acceptQuote);
    await customerAction(JobAction.confirmBooking);
    final booked = await current();
    final scheduled = await provider.perform(
      company
          ? CompanyMarketplaceJob(
              buyerId: buyerId,
              requirement: booked,
              providerId: providerId,
            )
          : MarketplaceTechnicianJob(
              buyerId: buyerId,
              requirement: booked,
              providerId: providerId,
            ),
      JobAction.proposeSlot,
      slot: DateTime.now().add(const Duration(days: 2)),
    );
    expect(scheduled.requirement.state, MarketState.confirmed);
    await customerAction(JobAction.agreeSlot);
    final scheduledJob = await current();
    final providerJob = company
        ? CompanyMarketplaceJob(
            buyerId: buyerId,
            requirement: scheduledJob,
            providerId: providerId,
          )
        : MarketplaceTechnicianJob(
            buyerId: buyerId,
            requirement: scheduledJob,
            providerId: providerId,
          );
    await provider.perform(providerJob, JobAction.startWork);
    final working = await current();
    final workingJob = company
        ? CompanyMarketplaceJob(
            buyerId: buyerId,
            requirement: working,
            providerId: providerId,
          )
        : MarketplaceTechnicianJob(
            buyerId: buyerId,
            requirement: working,
            providerId: providerId,
          );
    await provider.perform(
      workingJob,
      JobAction.workReport,
      text: 'Completed inspection and repair report.',
    );
    final reported = await current();
    final reportedJob = company
        ? CompanyMarketplaceJob(
            buyerId: buyerId,
            requirement: reported,
            providerId: providerId,
          )
        : MarketplaceTechnicianJob(
            buyerId: buyerId,
            requirement: reported,
            providerId: providerId,
          );
    final completed = await provider.perform(
      reportedJob,
      JobAction.completeWork,
    );
    expect(completed.requirement.state, MarketState.completed);
    await customerAction(JobAction.startPayment);
    await customerAction(JobAction.settlePayment);
    await DemoSessionStore.save(
      DemoAccountRepository.accounts.firstWhere(
        (account) => account.id == buyerId,
      ),
    );
    final reviewed = await buyer.submitReview(
      request.id,
      ReviewDraft(5, text: 'Clear scope and careful completed work.'),
    );
    expect(reviewed.pendingReview, isFalse);
    expect(reviewed.receiptId, 'RCT-${request.id}');
    expect((await MarketplaceStore.publishedFor(providerId)).single.stars, 5);
    await expectLater(
      buyer.submitReview(
        request.id,
        ReviewDraft(4, text: 'A second review must be rejected.'),
      ),
      throwsStateError,
    );
  }

  test(
    'Customer to Individual Technician completes the immutable lifecycle',
    () async {
      await completeLifecycle(
        buyerId: 'demo_customer',
        type: ProviderChoice.individual,
        providerId: 'technician-2',
        company: false,
      );
    },
  );

  test(
    'Customer to Service Provider Company completes the immutable lifecycle',
    () async {
      await completeLifecycle(
        buyerId: 'demo_customer',
        type: ProviderChoice.company,
        providerId: 'company-1',
        company: true,
      );
    },
  );

  test('Corporate Customer to Individual Technician completes the immutable lifecycle', () async {
    await completeLifecycle(
      buyerId: 'demo_corporate',
      type: ProviderChoice.individual,
      providerId: 'technician-2',
      company: false,
    );
  });

  test('Corporate Customer to Service Provider Company completes the immutable lifecycle', () async {
    await completeLifecycle(
      buyerId: 'demo_corporate',
      type: ProviderChoice.company,
      providerId: 'company-1',
      company: true,
    );
  });
}
