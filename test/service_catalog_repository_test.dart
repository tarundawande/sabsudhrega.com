import 'package:flutter_test/flutter_test.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';

void main() {
  test(
    'local demo catalog has stable bilingual category and service records',
    () async {
      final categories = await const LocalDemoServiceCatalogRepository()
          .loadCategories();

      expect(
        categories.map((category) => category.id).toSet().length,
        categories.length,
      );
      expect(
        categories.map((category) => category.id),
        containsAll(<String>['plumbing', 'electrical', 'ac-cooling']),
      );

      final serviceIds = <String>{};
      for (final category in categories) {
        expect(category.name, isNotEmpty);
        expect(category.localized('en'), category.name);
        expect(category.localized('hi'), isNotEmpty);
        for (final service in category.subcategories) {
          expect(serviceIds.add(service.id), isTrue);
          expect(service.name, isNotEmpty);
          expect(service.localized('en'), service.name);
          expect(service.localized('hi'), isNotEmpty);
        }
      }
      expect(serviceIds, containsAll(<String>['ac-service', 'electrical-fan']));
    },
  );
}
