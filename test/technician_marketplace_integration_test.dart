import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/service_review.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_marketplace_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_marketplace_models.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/technician_registration_data.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_models.dart';
import 'package:sabsudhrega_frontend/features/auth/data/technician_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_kyc_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_expense_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Candidate candidate(String id) => Candidate(
    id,
    'Rahul Sharma',
    ProviderChoice.individual,
    const ['Electrical'],
    'Pune',
    2,
    'paid',
    specialties: const {'Fan Repair'},
  );

  RequirementInput input() => RequirementInput(
    title: 'Kitchen wiring',
    description: 'Replace the damaged kitchen wiring safely.',
    category: 'Electrical',
    subcategory: 'Fan Repair',
    area: 'Pune',
    address: 'Pune',
    when: DateTime.now().add(const Duration(days: 1)),
    type: ProviderChoice.individual,
    channels: const {Channel.message},
    consent: true,
  );

  test('technician inbox reads only the matching buyer partition', () async {
    final customer = MarketplaceStore(
      owner: 'buyer-a',
      pool: [candidate('technician-2')],
    );
    await customer.submit(input());
    final repository = DemoTechnicianMarketplaceRepository(
      identity: TechnicianIdentity.forAccount('demo_technician'),
    );
    expect(
      (await repository.leads()).single.requirement.input.title,
      'Kitchen wiring',
    );

    final other = MarketplaceStore(
      owner: 'buyer-b',
      pool: [candidate('technician-1')],
    );
    await other.submit(input());
    expect((await repository.leads()).length, 1);
  });

  test(
    'technician dashboard derives location and canonical marketplace counts',
    () async {
      final customer = MarketplaceStore(
        owner: 'buyer-dashboard',
        pool: [candidate('technician-2')],
      );
      await customer.submit(input());
      final repository = DemoTechnicianMarketplaceRepository(
        identity: TechnicianIdentity.forAccount('demo_technician'),
      );

      final dashboard = await repository.dashboard();

      expect(dashboard.leads, hasLength(1));
      expect(dashboard.jobs, isEmpty);
      expect(dashboard.primaryLocation, contains('Kothrud'));
      expect(dashboard.averageRating, isNull);
      expect(dashboard.pendingPayments, 0);
    },
  );

  test(
    'technician dashboard counts outstanding canonical job payment',
    () async {
      final customer = MarketplaceStore(
        owner: 'buyer-payment',
        pool: [candidate('technician-2')],
      );
      await customer.submit(input());
      final repository = DemoTechnicianMarketplaceRepository(
        identity: TechnicianIdentity.forAccount('demo_technician'),
      );
      var lead = (await repository.leads()).single;
      await repository.respond(lead, LeadAction.accept);
      var job = (await repository.jobs()).single;
      await repository.perform(
        job,
        JobAction.issueQuote,
        visitPaise: 1000,
        labourPaise: 2500,
      );
      var customerRecord = (await customer.list()).single;
      customerRecord = await customer.perform(
        customerRecord,
        JobAction.acceptQuote,
      );
      customerRecord = await customer.perform(
        customerRecord,
        JobAction.confirmBooking,
      );
      customerRecord = await customer.perform(
        customerRecord,
        JobAction.proposeSlot,
        slot: DateTime.now().add(const Duration(days: 1)),
      );
      customerRecord = await customer.perform(
        customerRecord,
        JobAction.agreeSlot,
      );
      job = (await repository.jobs()).single;
      await repository.perform(job, JobAction.startWork);
      await repository.perform(
        (await repository.jobs()).single,
        JobAction.workReport,
        text: 'Inspection completed and findings recorded.',
      );
      await customer.perform(
        (await customer.list()).single,
        JobAction.completeWork,
      );

      final dashboard = await repository.dashboard();

      expect(dashboard.pendingPayments, 3500);
      expect(dashboard.activeJobs, 0);
    },
  );

  test(
    'acceptance and provider quote use the shared customer lifecycle',
    () async {
      final customer = MarketplaceStore(
        owner: 'buyer-a',
        pool: [candidate('technician-2')],
      );
      await customer.submit(input());
      final repository = DemoTechnicianMarketplaceRepository(
        identity: TechnicianIdentity.forAccount('demo_technician'),
      );
      final lead = (await repository.leads()).single;
      final job = MarketplaceTechnicianJob(
        buyerId: lead.buyerId,
        requirement: (await repository.respond(
          lead,
          LeadAction.accept,
        )).requirement,
        providerId: 'technician-2',
      );
      final quoted = await repository.perform(job, JobAction.issueQuote);
      expect(quoted.requirement.latest(JobAction.issueQuote), isNotNull);
      expect(
        (await repository.jobs()).single.requirement.state,
        MarketState.quotation,
      );
    },
  );

  test('technician drafts never serialize raw Aadhaar or PAN values', () {
    final data = TechnicianRegistrationData(
      fullName: 'Demo Technician',
      kyc: const TechnicianKycDetails(
        legalName: 'Demo Technician',
        aadhaarNumber: '123456789012',
        panNumber: 'ABCDE1234F',
      ),
    );
    final json = data.toJson().toString();
    expect(json, isNot(contains('123456789012')));
    expect(json, isNot(contains('ABCDE1234F')));
    expect(json, contains('hasSensitiveIdentity'));
  });

  test(
    'technician profile collections support scoped delete and radius state',
    () async {
      final repository = const DemoTechnicianRepository();
      await repository.saveService(
        const TechnicianService(
          id: 'local-service',
          category: 'Electrical',
          subcategory: 'Switch repair',
        ),
      );
      await repository.saveLocation(
        const TechnicianLocation(
          id: 'local-location',
          label: 'Service zone',
          state: 'Maharashtra',
          city: 'Pune',
          area: 'Aundh',
          pincode: '411007',
          serviceRadiusKm: 15,
        ),
      );
      expect(
        (await repository.loadLocations())
            .firstWhere((location) => location.id == 'local-location')
            .serviceRadiusKm,
        15,
      );

      await repository.deleteService('local-service');
      await repository.deleteLocation('local-location');
      expect(
        (await repository.loadServices()).where((s) => s.id == 'local-service'),
        isEmpty,
      );
      expect(
        (await repository.loadLocations()).where(
          (location) => location.id == 'local-location',
        ),
        isEmpty,
      );
    },
  );

  test(
    'technician portfolio records can be removed from the public demo source',
    () async {
      final repository = const DemoTechnicianRepository();
      await repository.savePortfolio(
        const TechnicianPortfolioItem(
          id: 'local-work',
          title: 'Demo wiring project',
          category: 'Electrical',
          description: 'Illustrative work record.',
        ),
      );
      expect(
        (await repository.loadPortfolio()).any(
          (item) => item.id == 'local-work',
        ),
        isTrue,
      );
      await repository.deletePortfolio('local-work');
      expect(
        (await repository.loadPortfolio()).any(
          (item) => item.id == 'local-work',
        ),
        isFalse,
      );
    },
  );

  test(
    'registration submission is idempotent and starts pending KYC',
    () async {
      const repository = TechnicianRegistrationRepository();
      const data = TechnicianRegistrationData(
        fullName: 'Local Technician',
        verifiedMobile: '+919999999999',
        serviceCategoryIds: ['electrical'],
        serviceSubcategoryIds: ['repair'],
      );
      final first = await repository.submit(data);
      final second = await repository.submit(data);
      expect(second.accountId, first.accountId);
      expect(first.providerId, startsWith('local-provider-'));
      expect(first.status, KycStatus.pending);
      expect((await repository.list()).length, 1);
    },
  );

  test('registration without contact fields keeps one account, session and KYC record', () async {
    const repository = TechnicianRegistrationRepository();
    const data = TechnicianRegistrationData(fullName: 'No Contact Technician');

    final first = await repository.submit(data);
    final second = await repository.submit(data);
    final session = await DemoSessionStore.load();

    expect(second.accountId, first.accountId);
    expect(session?.id, first.accountId);
    expect(session?.accountType, AccountType.individualTechnician);
    expect((await repository.list()), hasLength(1));
    expect(
      (await repository.byAccount(first.accountId))?.status,
      KycStatus.pending,
    );
  });

  test('KYC rejection and resubmission preserve account scope without raw documents', () async {
    const repository = TechnicianKycRepository();
    const submission = TechnicianKycSubmission(
      accountId: 'technician-a',
      identityFileName: 'identity-label.pdf',
      addressFileName: 'address-label.pdf',
    );
    await repository.save(submission);
    final rejected = await repository.reject(submission);
    expect(rejected.status, KycStatus.rejected);
    expect(rejected.rejectionReason, isNotEmpty);
    final resubmitted = await repository.resubmit(rejected);
    expect(resubmitted.status, KycStatus.pending);
    expect(resubmitted.resubmissionCount, 1);
    expect((await repository.load('technician-b')).accountId, 'technician-b');
    expect(resubmitted.toJson().keys, isNot(contains('documentBytes')));
  });

  test('expense records remain isolated by technician account', () async {
    const repository = TechnicianExpenseRepository();
    await repository.save(
      'technician-a',
      const TechnicianExpense(
        id: 'fuel-1',
        title: 'Fuel',
        amountPaise: 12000,
        date: '2026-12-02',
      ),
    );
    expect((await repository.list('technician-a')).single.amountPaise, 12000);
    expect(await repository.list('technician-b'), isEmpty);
  });

  test('customer and technician share quote revision, job chat, completion and review state', () async {
    final customer = MarketplaceStore(
      owner: 'demo_customer',
      pool: [candidate('technician-2')],
    );
    await customer.submit(input());
    final repository = DemoTechnicianMarketplaceRepository(
      identity: TechnicianIdentity.forAccount('demo_technician'),
    );
    var lead = (await repository.leads()).single;
    lead = await repository.respond(lead, LeadAction.accept);
    var job = (await repository.jobs()).single;
    job = await repository.perform(
      job,
      JobAction.issueQuote,
      visitPaise: 20000,
      labourPaise: 80000,
      partsPaise: 5000,
      expiryDays: 5,
    );
    expect(job.requirement.totalPaise, 105000);

    var customerRecord = (await customer.list()).single;
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.acceptQuote,
    );
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.confirmBooking,
    );
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.proposeSlot,
      slot: DateTime.now().add(const Duration(days: 1)),
    );
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.agreeSlot,
    );
    job = (await repository.jobs()).single;
    job = await repository.perform(job, JobAction.startWork);
    job = await repository.perform(
      job,
      JobAction.message,
      text: 'I have reached the service area.',
    );
    job = await repository.perform(
      job,
      JobAction.workReport,
      text: 'Inspection completed and findings recorded.',
    );
    customerRecord = (await customer.list()).single;
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.completeWork,
    );
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.startPayment,
    );
    customerRecord = await customer.perform(
      customerRecord,
      JobAction.settlePayment,
    );
    await DemoSessionStore.save(
      const DemoAccount(
        id: 'demo_customer',
        accountType: AccountType.individualCustomer,
        mobileNumber: '+919999999998',
        email: 'demo@gmail.com',
        displayName: 'Connected Buyer',
      ),
    );
    customerRecord = await customer.submitReview(
      customerRecord.id,
      ReviewDraft(5, text: 'Clear work report and good communication.'),
    );
    expect(customerRecord.receiptId, isNotNull);
    expect(customerRecord.latest(JobAction.message), isNotNull);
    expect(customerRecord.pendingReview, isFalse);
    expect(
      (await MarketplaceStore.publishedFor('technician-2')).single.stars,
      5,
    );
  });
}
