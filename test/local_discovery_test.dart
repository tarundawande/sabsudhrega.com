import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/service_coverage.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/local_provider_rails.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_explore_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  const repo = DemoCustomerDiscoveryRepository();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Radius, branches, conflicting addresses and reliable reviews determine discovery eligibility/order', () async {
    final people = await repo.loadRecommendedProfessionals();
    final branch = people.singleWhere((p) => p.id == 'company-3');
    expect(branch.location, 'Bengaluru');
    expect(ServiceArea.resolve('411045')!.distance(branch), 5);
    expect(ServiceArea.resolve('Mumbai, 411045'), isNull);
    expect(ServiceArea.nearbyCity(0, 0), isNull);
    final tech = people.singleWhere((p) => p.id == 'technician-2');
    expect(ServiceArea.resolve('Wagholi')!.distance(tech), isNull);
    final single = tech.withRating(5, 1), reliable = tech.withRating(4.6, 30);
    expect(
      const OrganicPolicy().score(reliable, 2),
      greaterThan(const OrganicPolicy().score(single, 2)),
    );
    expect(const OrganicPolicy().ranked(people, 'Unknown city'), isEmpty);
  });
  testWidgets(
    'Rails follow the new address and company View All retains scope and owner',
    (t) async {
      final people = repo.loadRecommendedProfessionals();
      Future<void> show(String location) async {
        await t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: LocalProviderRails(
                  people: people,
                  guest: true,
                  location: location,
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      await show('Baner, Pune');
      expect(find.byKey(const ValueKey('local-technician-2')), findsOneWidget);
      await t.ensureVisible(
        find.byKey(const ValueKey('all-serviceProviderCompany')),
      );
      await t.tap(find.byKey(const ValueKey('all-serviceProviderCompany')));
      await t.pumpAndSettle();
      final list = t.widget<CustomerExploreScreen>(
        find.byType(CustomerExploreScreen),
      );
      expect(list.location, 'Baner, Pune');
      expect(list.providerType, ProfessionalAccountType.serviceProviderCompany);
      expect(find.byKey(const ValueKey('listing-technician-2')), findsNothing);
      expect(find.byKey(const ValueKey('listing-company-3')), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await show('Mumbai');
      expect(find.byKey(const ValueKey('local-technician-2')), findsNothing);
      expect(find.byKey(const ValueKey('local-technician-1')), findsOneWidget);
      await show('Unavailable');
      expect(find.text('Post open requirement'), findsOneWidget);
      expect(find.text('View Company'), findsNothing);
    },
  );
}
