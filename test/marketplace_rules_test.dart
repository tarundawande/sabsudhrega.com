import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MarketplaceStore store;
  late DateTime now;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2030, 1, 3);
    await DemoSessionStore.save(DemoAccountRepository.accounts.first);
    store = MarketplaceStore(
      owner: DemoAccountRepository.accounts.first.id,
      pool: await demoCandidates(),
      clock: () => now,
    );
  });
  RequirementInput draft({
    String? direct,
    String? service,
    Set<Channel> channels = const {Channel.message},
    ProviderChoice type = ProviderChoice.individual,
    String area = 'Pune',
    String note = 'The ceiling fan rattles loudly.',
  }) => RequirementInput(
    title: 'Ceiling fan',
    description: note,
    category: 'Electrical',
    subcategory: 'Repair',
    area: area,
    address: 'Flat 4, Demo Road',
    when: now.add(const Duration(days: 1)),
    type: type,
    channels: channels,
    consent: true,
    directId: direct,
    serviceId: service,
  );
  test('direct grant is scoped to one buyer, provider and selected channels, never to a legacy ID', () async {
    final r = await store.submit(draft(direct: 'technician-2'));
    expect(r.queue, ['technician-2']);
    expect(r.providerChannels('technician-2'), {Channel.message});
    expect(r.providerChannels('company-2'), isEmpty);
    expect(r.customerChannels('technician-2'), isEmpty);
    expect(r.history.where((e) => e['code'] == 'unlock'), hasLength(1));
    expect(
      (await MarketplaceStore(owner: 'buyer-B', pool: store.pool).list()),
      isEmpty,
    );
    await expectLater(
      store.submit(
        draft(
          direct: 'technician-2',
          service: 'company-2:service:electrical:0',
        ),
      ),
      throwsArgumentError,
    );
    final closed = await store.respond(
      r.id,
      r.offered!,
      r.deadline!,
      LeadAction.decline,
    );
    expect(closed.offered, isNull);
    expect(closed.grant, isNull);
    expect(closed.state, MarketState.unmatched);
  });
  test('versioned quote, booking, slot, report, settlement and review survive separate reads', () async {
    var r = await store.submit(draft());
    final provider = r.offered!;
    r = await store.respond(r.id, provider, r.deadline!, LeadAction.accept);
    Future<void> cmd(
      JobAction a, {
      DateTime? slot,
      String text = '',
      int stars = 0,
    }) async {
      r = await store.perform(r, a, slot: slot, text: text, stars: stars);
    }

    await expectLater(
      store.perform(r, JobAction.confirmBooking),
      throwsStateError,
    );
    await cmd(JobAction.issueQuote);
    final old = r;
    await cmd(JobAction.rejectQuote);
    await cmd(JobAction.issueQuote);
    expect(r.latest(JobAction.issueQuote)!['revision'], 2);
    await expectLater(
      store.perform(old, JobAction.acceptQuote),
      throwsStateError,
    );
    now = now.add(const Duration(days: 4));
    await expectLater(
      store.perform(r, JobAction.acceptQuote),
      throwsStateError,
    );
    await cmd(JobAction.issueQuote);
    await cmd(JobAction.acceptQuote);
    expect(r.state, MarketState.quotation);
    await cmd(JobAction.confirmBooking);
    expect(r.state, MarketState.confirmed);
    await cmd(JobAction.proposeSlot, slot: now.add(const Duration(hours: 2)));
    await cmd(JobAction.agreeSlot);
    await cmd(JobAction.proposeSlot, slot: now.add(const Duration(days: 1)));
    await expectLater(store.perform(r, JobAction.startWork), throwsStateError);
    await cmd(JobAction.agreeSlot);
    await cmd(JobAction.startWork);
    await expectLater(store.cancel(r.id), throwsStateError);
    await cmd(JobAction.workReport, text: 'Replaced worn fan mounting.');
    expect(r.invoiceId, isNull);
    await cmd(JobAction.completeWork);
    expect(r.invoiceId, contains(r.id));
    expect(r.receiptId, isNull);
    await cmd(JobAction.startPayment);
    await cmd(JobAction.failPayment);
    expect(r.receiptId, isNull);
    await cmd(JobAction.startPayment);
    await cmd(JobAction.settlePayment);
    await expectLater(
      store.perform(r, JobAction.settlePayment),
      throwsStateError,
    );
    await cmd(JobAction.warranty);
    await cmd(JobAction.amc);
    await cmd(JobAction.review, stars: 4, text: 'Careful work');
    await cmd(JobAction.complaint, text: 'Request a return visit');
    await expectLater(
      store.perform(r, JobAction.review, stars: 5),
      throwsStateError,
    );
    await cmd(JobAction.message, text: 'Thank you');
    final stored = (await MarketplaceStore(
      owner: store.owner,
      pool: store.pool,
    ).list()).single;
    expect(stored.receiptId, contains(r.id));
    expect(stored.totalPaise, 75000);
    expect(stored.latest(JobAction.message)!['provider'], provider);
    expect(stored.latest(JobAction.review)!['stars'], 4);
  });
  test('email-only matched request cannot send a message or create a receipt; cancellation revokes commands', () async {
    var r = await store.submit(draft(channels: {Channel.email}));
    r = await store.respond(r.id, r.offered!, r.deadline!, LeadAction.accept);
    await expectLater(
      store.perform(r, JobAction.message, text: 'private'),
      throwsStateError,
    );
    await expectLater(
      store.perform(r, JobAction.settlePayment),
      throwsStateError,
    );
    r = await store.cancel(r.id);
    await expectLater(store.perform(r, JobAction.issueQuote), throwsStateError);
    expect(r.grant, isNull);
  });
  test('invalid contact choices do not create records; pre-acceptance preview omits contact text', () async {
    await expectLater(store.submit(draft(channels: {})), throwsArgumentError);
    expect(await store.list(), isEmpty);
    final r = await store.submit(
      draft(note: 'Please write to buyer@example.invalid'),
    );
    expect(r.previewDescription, isNull);
    expect(r.grant, isNull);
    expect(r.customerChannels(r.offered!), isEmpty);
  });
  test('decline advances to paid, elapsed deadline advances to nearer free, stale offer cannot win', () async {
    var r = await store.submit(draft());
    expect(store.candidate(r.offered)!.plan, 'paid');
    r = await store.respond(r.id, r.offered!, r.deadline!, LeadAction.decline);
    final paid = r.offered!;
    final expired = r.deadline!;
    expect(store.candidate(paid)!.plan, 'paid');
    now = expired;
    await expectLater(
      store.respond(r.id, paid, expired, LeadAction.accept),
      throwsStateError,
    );
    r = (await store.list()).single;
    expect(store.candidate(r.offered)!.plan, 'free');
    final winner = r.offered!;
    final token = r.deadline!;
    final wins = await Future.wait([
      for (int i = 0; i < 2; i++)
        store
            .respond(r.id, winner, token, LeadAction.accept)
            .then((_) => true, onError: (Object _) => false),
    ]);
    expect(wins, [true, false]);
    r = (await store.list()).single;
    expect(r.state, MarketState.quotation);
    expect(r.offered, isNull);
    expect(r.customerChannels(winner), {Channel.message});
    expect(r.history.where((e) => e['code'] == 'matched'), hasLength(1));
    expect((await store.cancel(r.id)).customerChannels(winner), isEmpty);
  });
  test('company-only, individual-only and both share eligibility gates and deterministic ordering', () async {
    for (final type in ProviderChoice.values) {
      final r = await store.submit(draft(type: type));
      final types = r.queue.map((p) => store.candidate(p)!.type).toSet();
      expect(
        types,
        type == ProviderChoice.both
            ? {ProviderChoice.individual, ProviderChoice.company}
            : {type},
      );
    }
    const tech = ProviderChoice.individual;
    const pool = [
      Candidate('b', 'B', tech, ['Electrical'], 'Pune', 4, 'paid'),
      Candidate('a', 'A', tech, ['Electrical'], 'Pune', 4, 'paid'),
      Candidate('x', 'X', tech, ['Electrical'], 'Pune', 1, 'expired'),
      Candidate(
        's',
        'S',
        tech,
        ['Electrical'],
        'Pune',
        1,
        'paid',
        restricted: true,
      ),
      Candidate(
        'q',
        'Q',
        tech,
        ['Electrical'],
        'Pune',
        1,
        'paid',
        qualified: false,
      ),
      Candidate('f', 'F', tech, ['Electrical'], 'Pune', 1, 'free'),
    ];
    expect(ranked(pool, draft(), 5, store.policy).map((p) => p.id), [
      'a',
      'b',
      'f',
    ]);
  });
  test('unmatched retry stays scoped; cancellation and restart invalidate outstanding offers', () async {
    var r = await store.submit(draft(area: 'Outside coverage'));
    expect(r.state, MarketState.unmatched);
    r = await store.retry(r.id, expand: true);
    expect(r.radius, store.policy.radius + store.policy.expansion);
    expect(r.grant, isNull);
    r = await store.submit(draft());
    final reloaded = MarketplaceStore(
      owner: store.owner,
      pool: store.pool,
      clock: () => now,
    );
    expect((await reloaded.list()).first.deadline, r.deadline);
    await reloaded.cancel(r.id);
    await expectLater(
      store.respond(r.id, r.offered!, r.deadline!, LeadAction.accept),
      throwsStateError,
    );
  });
}
