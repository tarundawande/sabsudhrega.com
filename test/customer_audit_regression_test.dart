import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_chat_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/saved_professionals_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/request_service_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DemoSessionStore.clear();
  });

  test('chat storage is isolated by signed-in customer', () async {
    final preferences = await SharedPreferences.getInstance();
    final firstStore = MarketplaceStore(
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
    final first = await firstStore.submit(
      RequirementInput(
        title: 'Private electrical job',
        description: 'A private customer electrical repair is needed.',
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
    await firstStore.respond(
      first.id,
      'local-electric-a',
      first.deadline!,
      LeadAction.accept,
    );
    await preferences.setString(
      'sabsudhrega_demo_session',
      '{"accountId":"demo_customer"}',
    );
    await const DemoCustomerChatRepository().sendMessage(
      first.id,
      'Private first account message',
    );
    await preferences.setString(
      'sabsudhrega_demo_session',
      '{"accountId":"demo_technician"}',
    );
    expect(
      await const DemoCustomerChatRepository().loadConversations(),
      isEmpty,
    );
  });

  test('customer chat is unavailable before marketplace acceptance', () async {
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
    await store.submit(
      RequirementInput(
        title: 'Pending electrical job',
        description: 'A pending electrical repair has no accepted provider.',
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
    expect(
      await const DemoCustomerChatRepository().loadConversations(),
      isEmpty,
    );
  });

  test(
    'malformed saved-professional storage is treated as empty, not a crash',
    () async {
      SharedPreferences.setMockInitialValues({
        'customer_saved_professional_ids:guest': '{not-json',
      });
      await DemoSessionStore.clear();
      expect(
        await const DemoSavedProfessionalsRepository().loadSaved(),
        isEmpty,
      );
    },
  );

  test(
    'customer notifications use only the signed-in buyer partition',
    () async {
      final pool = const [
        Candidate(
          'local-electric-a',
          'Rahul Sharma',
          ProviderChoice.individual,
          ['Electrical'],
          'Kothrud, Pune',
          2,
          'free',
        ),
      ];
      RequirementInput input(String title) => RequirementInput(
        title: title,
        description: 'A notification-scoped electrical repair request.',
        category: 'Electrical',
        subcategory: 'Repair',
        area: 'Kothrud, Pune',
        address: 'Kothrud, Pune',
        when: DateTime.now().add(const Duration(days: 1)),
        type: ProviderChoice.individual,
        channels: {Channel.message},
        consent: true,
        directId: 'local-electric-a',
      );
      await MarketplaceStore(
        owner: 'buyer-a',
        pool: pool,
      ).submit(input('A job'));
      await MarketplaceStore(
        owner: 'buyer-b',
        pool: pool,
      ).submit(input('B job'));
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'sabsudhrega_demo_session',
        '{"accountId":"demo_customer"}',
      );
      await MarketplaceStore(
        owner: 'demo_customer',
        pool: pool,
      ).submit(input('Customer job'));
      final current = await MarketplaceStore.current();
      expect(current, isNotNull);
      expect((await current!.list()).map((row) => row.input.title), [
        'Customer job',
      ]);
    },
  );

  test(
    'fresh saved professionals are empty and saves stay account-scoped',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final first = DemoAccountRepository.accounts.first;
      final second = DemoAccountRepository.accounts[1];
      await preferences.setString(
        'sabsudhrega_demo_session',
        '{"accountId":"${first.id}"}',
      );
      const repository = DemoSavedProfessionalsRepository();
      await repository.save('company-1');

      await preferences.setString(
        'sabsudhrega_demo_session',
        '{"accountId":"${second.id}"}',
      );
      expect(await repository.loadSaved(), isEmpty);
    },
  );

  test(
    'malformed marketplace JSON and records recover as an empty list',
    () async {
      SharedPreferences.setMockInitialValues({
        'marketplace_demo_v1:buyer-a': '[{"not":"a requirement"}, "bad"]',
      });
      final store = MarketplaceStore(owner: 'buyer-a', pool: const []);
      expect(await store.list(), isEmpty);

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('marketplace_demo_v1:buyer-a', '{not-json');
      expect(await store.list(), isEmpty);
    },
  );

  test(
    'legacy post requirement entry point uses the canonical request form',
    () {
      expect(const PostRequirementScreen(), isA<RequestServiceScreen>());
    },
  );
}
