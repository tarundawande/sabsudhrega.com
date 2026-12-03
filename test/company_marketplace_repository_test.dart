import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/company/data/company_marketplace_repository.dart';
import 'package:sabsudhrega_frontend/features/company/domain/company_marketplace_models.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'Company history exposes a declined offer without exposing it as live',
    () async {
      final store = MarketplaceStore(
        owner: 'buyer-company-history',
        pool: [
          Candidate(
            'company-1',
            'CoolCare Services',
            ProviderChoice.company,
            const ['Electrical'],
            'Pune',
            2,
            'paid',
            specialties: const {'Repair'},
          ),
        ],
      );
      await store.submit(
        RequirementInput(
          title: 'Electrical repair',
          description: 'Repair the electrical panel at the Pune facility.',
          category: 'Electrical',
          subcategory: 'Repair',
          area: 'Pune',
          address: 'Pune facility',
          when: DateTime.now().add(const Duration(days: 1)),
          type: ProviderChoice.company,
          channels: const {Channel.message},
          consent: true,
          commercial: true,
        ),
      );
      final repository = CompanyMarketplaceRepository(
        identity: CompanyMarketplaceIdentity.forAccount('demo_business'),
      );

      final offer = (await repository.leads()).single;
      await repository.respond(offer, LeadAction.decline);

      expect(await repository.leads(), isEmpty);
      final history = await repository.history();
      expect(history, hasLength(1));
      expect(history.single.historyLabel, 'Declined');
    },
  );
}
