import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/customer/data/customer_request_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_chat_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/saved_professionals_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_request_models.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('customer request submission persists and can be cancelled', () async {
    const repository = DemoCustomerRequestRepository();
    final request = await repository.submit(
      const ServiceRequest(
        id: 'REQ-LOCAL-1',
        serviceName: 'AC Service',
        professionalName: 'Rahul Sharma',
        professionalType: 'Individual Technician',
        date: '25 Nov 2026, 10:00 AM',
        status: RequestStatus.pending,
        location: 'Baner, Pune',
        summary: 'AC is not cooling properly.',
      ),
    );

    expect(request.status, RequestStatus.pending);
    expect((await repository.findById('REQ-LOCAL-1'))?.location, 'Baner, Pune');

    await repository.updateStatus('REQ-LOCAL-1', RequestStatus.cancelled);
    expect(
      (await repository.findById('REQ-LOCAL-1'))?.status,
      RequestStatus.cancelled,
    );
  });

  test('saved professionals remove persists locally', () async {
    const repository = DemoSavedProfessionalsRepository();
    final initial = await repository.loadSaved();
    expect(initial, isEmpty);

    await repository.save('company-1');
    final updated = await repository.loadSaved();
    expect(
      updated.map((professional) => professional.id),
      contains('company-1'),
    );
    await repository.remove('company-1');
    expect(await repository.loadSaved(), isEmpty);
  });
  test(
    'freshly seeded request can be cancelled before a new submission',
    () async {
      const repo = DemoCustomerRequestRepository();
      await repo.updateStatus('REQ-1001', RequestStatus.cancelled);
      expect(
        (await repo.findById('REQ-1001'))?.status,
        RequestStatus.cancelled,
      );
    },
  );

  test('chat messages persist and unread state can be cleared', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'sabsudhrega_demo_session',
      '{"accountId":"demo_customer"}',
    );
    final store = MarketplaceStore(
      owner: 'demo_customer',
      pool: const [
        Candidate(
          'local-electric-a',
          'Rahul Sharma',
          ProviderChoice.individual,
          ['Electrical'],
          'Kothrud, Pune',
          2,
          'free',
        ),
      ],
    );
    final request = await store.submit(
      RequirementInput(
        title: 'Fix wiring issue',
        description: 'The kitchen wiring needs a safe repair.',
        category: 'Electrical',
        subcategory: 'Repair',
        area: 'Kothrud, Pune',
        address: 'Kothrud, Pune',
        when: DateTime.now().add(const Duration(days: 1)),
        type: ProviderChoice.individual,
        channels: {Channel.message},
        consent: true,
        directId: 'local-electric-a',
      ),
    );
    await store.respond(
      request.id,
      'local-electric-a',
      request.deadline!,
      LeadAction.accept,
    );
    const repository = DemoCustomerChatRepository();
    await repository.sendMessage(request.id, 'I will be available after 5 PM.');
    await repository.markRead(request.id);
    final conversation = (await repository.loadConversations()).singleWhere(
      (item) => item.id == request.id,
    );
    expect(conversation.lastMessage, 'I will be available after 5 PM.');
    expect(conversation.unreadCount, 0);
    expect(conversation.messages.last.isMe, true);
  });
}
