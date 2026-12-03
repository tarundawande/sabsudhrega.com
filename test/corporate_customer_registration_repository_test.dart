import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/corporate_customer_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/corporate_customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test(
    'submission persists organization data and restores its session',
    () async {
      const data = CorporateCustomerRegistrationData(
        company: CorporateCustomerProfile(
          registeredName: 'Acme Industries',
          displayName: 'Acme',
          industry: 'Manufacturing',
        ),
        authorizedPerson: CorporateAuthorizedRepresentative(
          fullName: 'Ravi Kumar',
          verifiedMobile: '+919999999999',
        ),
        branches: <CorporateBranch>[
          CorporateBranch(
            id: 'hq',
            name: 'Head Office',
            isPrimary: true,
            address: CustomerAddress(
              label: 'office',
              state: 'Maharashtra',
              city: 'Pune',
              area: 'Kothrud',
              pincode: '411038',
            ),
          ),
        ],
      );

      final repository = const CorporateCustomerRegistrationRepository();
      final first = await repository.submit(data);
      final second = await repository.submit(data);

      expect(second.accountId, first.accountId);
      expect(
        (await repository.byAccount(first.accountId))?.data.company.industry,
        'Manufacturing',
      );
      expect((await DemoSessionStore.load())?.id, first.accountId);
      expect((await DemoSessionStore.load())?.displayName, 'Acme');
    },
  );
}
