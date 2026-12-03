import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/discovery_search.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/discovery_index.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_explore_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('exact, word and prefix ranking reject inside-word acronym matches', () {
    expect(searchScore('AC', ['Washing machine']), 0);
    expect(searchScore('AC', ['Facility Management']), 0);
    expect(searchScore('AC', ['AC Repair']), greaterThan(0));
    expect(searchScore('Vik', ['Vikram Deshmukh']), greaterThan(0));
    expect(searchScore('repair AC', ['AC repair']), greaterThan(0));
    expect(
      searchScore('AC', ['AC']),
      greaterThan(searchScore('AC', ['AC repair'])),
    );
  });
  test('shared catalog suggestions support English Hindi Hinglish and rank relevant AC tasks', () async {
    final catalog = await const LocalDemoServiceCatalogRepository()
        .loadCategories();
    for (final query in [
      'AC',
      'एसी',
      'ए सी',
      'air conditioner',
      'ac servicing',
    ]) {
      final results = serviceSuggestions(catalog, query);
      expect(results, isNotEmpty, reason: query);
      expect(
        results.every((r) => r.category.id == 'ac-cooling'),
        isTrue,
        reason: query,
      );
    }
    final ac = serviceSuggestions(catalog, 'AC');
    expect(ac.first.service?.id, 'ac-service');
    expect(ac.any((r) => r.service?.id == 'ac-installation'), true);
    for (final query in ['bijli', 'बिजली', 'electrician']) {
      expect(
        serviceSuggestions(catalog, query).first.category.id,
        'electrical',
      );
    }
    for (final query in ['nal', 'प्लंबर', 'plumber', 'Plumbing']) {
      expect(serviceSuggestions(catalog, query).first.category.id, 'plumbing');
    }
    expect(
      serviceSuggestions(catalog, 'ac thanda nahi').first.service?.id,
      'ac-gas',
    );
  });
  test(
    'professional relevance honors service, city and category boundaries',
    () async {
      final catalog = await const LocalDemoServiceCatalogRepository()
          .loadCategories();
      final people = await const DemoCustomerDiscoveryRepository()
          .loadRecommendedProfessionals();
      for (final query in ['AC', 'एसी', 'ac servicing']) {
        final result = discoveryResults(
          people: people,
          catalog: catalog,
          query: query,
        );
        expect(result, isNotEmpty);
        expect(result.first.services.contains('AC Repair'), true);
        expect(
          result.every(
            (p) => p.services.any(
              (s) => s == 'AC Repair' || s == 'Commercial HVAC',
            ),
          ),
          true,
        );
      }
      final c = catalog.firstWhere((c) => c.id == 'plumbing');
      expect(
        discoveryResults(
          people: people,
          catalog: catalog,
          query: 'AC',
          category: c,
        ),
        isEmpty,
      );
      expect(
        discoveryResults(
          people: people,
          catalog: catalog,
          query: 'bijli',
          location: 'Baner, Pune',
          localOnly: true,
        ).every((p) => p.location == 'Pune'),
        true,
      );
    },
  );
  Future<void> show(WidgetTester t, Widget page, {String locale = 'en'}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetViewInsets);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            disableAnimations: true,
            padding: const EdgeInsets.only(top: 28),
          ),
          child: w!,
        ),
        home: page,
      ),
    );
    await t.pumpAndSettle();
  }

  Finder key(String k) => find.byKey(ValueKey(k));
  for (final language in ['en', 'hi']) {
    testWidgets(
      '$language suggestions never move hero/search; keyboard and Android back remain safe',
      (t) async {
        await show(
          t,
          const IndividualCustomerDashboard(serviceLocation: 'Baner, Pune'),
          locale: language,
        );
        final hero = t.getRect(key('approved-hero'));
        final field = t.getRect(key('hero-search'));
        await t.enterText(key('hero-search'), 'AC');
        await t.pumpAndSettle();
        expect(t.getRect(key('approved-hero')), hero);
        expect(t.getRect(key('hero-search')), field);
        expect(
          t.getTopLeft(key('hero-search-surface')).dy,
          greaterThanOrEqualTo(hero.bottom),
        );
        expect(key('hero-suggestion-appliance-washing-machine'), findsNothing);
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.pumpAndSettle();
        expect(t.getRect(key('approved-hero')), hero);
        expect(t.getRect(key('hero-search')), field);
        expect(
          t.getTopLeft(key('hero-search-surface')).dy,
          greaterThanOrEqualTo(hero.bottom),
        );
        // OS first dismisses the IME; app back then closes suggestions, not Home.
        t.view.viewInsets = const FakeViewPadding();
        await t.pumpAndSettle();
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.byType(IndividualCustomerDashboard), findsOneWidget);
        expect(key('hero-search-surface'), findsNothing);
        expect(t.widget<TextField>(key('hero-search')).controller!.text, 'AC');
        await t.tap(key('hero-search'));
        await t.pumpAndSettle();
        await t.tap(key('hero-suggestion-ac-service'));
        await t.pumpAndSettle();
        expect(find.byType(CustomerExploreScreen), findsOneWidget);
        expect(
          t.widget<TextField>(key('discovery-search')).focusNode!.hasFocus,
          false,
        );
        expect(
          t
              .widget<CustomerExploreScreen>(find.byType(CustomerExploreScreen))
              .serviceId,
          'ac-service',
        );
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(
          t.widget<TextField>(key('hero-search')).focusNode!.hasFocus,
          false,
        );
        expect(t.testTextInput.isVisible, false);
        expect(t.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'profile push/back and submission dismiss focus without dropping results state',
    (t) async {
      await show(
        t,
        const CustomerExploreScreen(resultsOnly: true, location: 'Bengaluru'),
      );
      await t.enterText(key('discovery-search'), 'Vikram');
      await t.pumpAndSettle();
      final field = t.widget<TextField>(key('discovery-search'));
      expect(field.focusNode!.hasFocus, true);
      final listing = key('listing-technician-3');
      await t.ensureVisible(listing);
      await t.tap(listing);
      await t.pumpAndSettle();
      expect(find.byType(TechnicianProfileScreen), findsOneWidget);
      expect(field.focusNode!.hasFocus, false);
      await t.tap(find.byIcon(Icons.arrow_back).first);
      await t.pumpAndSettle();
      expect(field.focusNode!.hasFocus, false);
      expect(field.controller!.text, 'Vikram');
      expect(t.testTextInput.isVisible, false);
      await t.tap(key('discovery-search'));
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(field.focusNode!.hasFocus, false);
      expect(field.controller!.text, 'Vikram');
    },
  );
}
