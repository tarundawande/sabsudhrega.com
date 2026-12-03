import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/demo_data/demo_data_generator.dart';
import 'package:sabsudhrega_frontend/features/demo_data/demo_data_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'central demo seed has requested counts and stable relationships',
    () async {
      final data = await DemoDataStore.reset();
      expect(data.counts, {
        'customers': 100,
        'technicians': 150,
        'companies': 60,
        'corporates': 30,
        'categories': 40,
        'services': 300,
        'work': 500,
        'requests': 250,
        'amcContracts': 100,
        'reviews': 600,
        'chats': 100,
        'invoices': 150,
      });
      final customerIds = data.customers.map((row) => row['id']).toSet();
      final serviceIds = data.services.map((row) => row['id']).toSet();
      final workIds = data.work.map((row) => row['id']).toSet();
      expect(
        data.work.every((row) => customerIds.contains(row['customerId'])),
        true,
      );
      expect(
        data.requests.every((row) => serviceIds.contains(row['serviceId'])),
        true,
      );
      expect(
        data.reviews.every((row) => workIds.contains(row['workId'])),
        true,
      );
      expect(
        data.invoices.every((row) => workIds.contains(row['workId'])),
        true,
      );
      expect(data.services.first['id'], 'service-1');
      expect(data.services.last['id'], 'service-300');
    },
  );

  test(
    'seed persists and reset does not remove unrelated local data',
    () async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'customer_demo_requests',
        'user-created-request',
      );
      final first = await DemoDataStore.initialize();
      final second = await DemoDataStore.initialize();
      expect(second.customers.first['id'], first.customers.first['id']);
      expect(
        preferences.getString('customer_demo_requests'),
        'user-created-request',
      );
      expect(DemoDataGenerator.version, first.version);
      await DemoDataStore.reset();
      expect(
        preferences.getString('customer_demo_requests'),
        'user-created-request',
      );
    },
  );

  test(
    'customer discovery reads central provider and work relationships',
    () async {
      final repository = const DemoCustomerDiscoveryRepository();
      final providers = await repository.loadRecommendedProfessionals();
      final showcase = await repository.loadWorkShowcase();
      expect(providers.length, 34);
      expect(providers.map((p) => p.id).toSet().length, providers.length);
      expect(showcase.length, greaterThan(6));
      expect(showcase.every((w) => w.completedOn != null), true);
      expect(providers.every((item) => item.isDemo), true);
      expect(
        showcase.every((item) => item.isDemo && item.imageUrl != null),
        true,
      );
      expect(
        showcase.every(
          (work) => providers.any(
            (p) => p.id == work.providerId && p.name == work.professionalName,
          ),
        ),
        true,
      );
    },
  );
}
