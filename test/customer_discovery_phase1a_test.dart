import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_explore_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/discovery_home_body.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/discovery_index.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> show(
    WidgetTester t,
    Widget page, {
    String lang = 'en',
    double scale = 1,
    double width = 390,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: w!,
        ),
        home: page,
      ),
    );
    await t.pumpAndSettle();
  }

  Finder key(String value) => find.byKey(ValueKey(value));
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  testWidgets('unknown or absent ID never opens a same-name or first profile', (
    t,
  ) async {
    for (final id in ['deleted-id', null]) {
      await show(
        t,
        TechnicianProfileScreen(
          key: ValueKey(id),
          technicianId: id,
          name: 'Aarav Mehta 1',
        ),
      );
      expect(find.text('This professional is unavailable.'), findsOneWidget);
      expect(find.text('Aarav Mehta 1'), findsNothing);
    }
  });
  testWidgets(
    'service row retains selection; explicit save and exact company profile; back retains query, filter and sort',
    (t) async {
      await show(t, const CustomerExploreScreen(location: 'Baner, Pune'));
      await tap(t, key('category-plumbing'));
      await tap(t, key('service-plumbing-leak-repair'));
      expect(
        t.widget<Text>(key('selection')).data,
        contains('Tap & leak repair'),
      );
      await t.enterText(key('discovery-search'), 'Vikram');
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.tune));
      final l = AppLocalizations.of(
        t.element(find.byType(CheckboxListTile).first),
      )!;
      await tap(t, find.widgetWithText(ChoiceChip, l.filterCompany));
      await tap(t, find.widgetWithText(ChoiceChip, l.discoverRating));
      await tap(t, find.widgetWithText(FilledButton, l.discoverResults));
      expect(key('listing-technician-3'), findsNothing);
      await tap(t, key('save-company-3'));
      final prefs = await SharedPreferences.getInstance();
      expect(
        jsonDecode(prefs.getString('customer_saved_professional_ids:guest')!),
        unorderedEquals(['company-3']),
      );
      await tap(t, key('listing-company-3'));
      final profile = t.widget<TechnicianProfileScreen>(
        find.byType(TechnicianProfileScreen),
      );
      expect(profile.technicianId, 'company-3');
      expect(profile.selectedService, 'Tap & leak repair');
      expect(profile.location, 'Baner, Pune');
      await tap(t, find.byIcon(Icons.arrow_back).first);
      await t.pumpAndSettle();
      expect(
        t.widget<TextField>(key('discovery-search')).controller!.text,
        'Vikram',
      );
      expect(find.textContaining(l.discoverRating), findsOneWidget);
      expect(key('listing-company-3'), findsOneWidget);
    },
  );
  testWidgets(
    'category-wide results retain trade; guest bookmark does not write',
    (t) async {
      await show(
        t,
        const CustomerExploreScreen(
          categoryId: 'electrical',
          location: 'Baner, Pune',
          isGuest: true,
        ),
      );
      final l = AppLocalizations.of(t.element(key('selection')))!;
      await tap(t, find.text(l.viewProfessionalsButton));
      expect(t.widget<Text>(key('selection')).data, 'Electrical & Wiring');
      await tap(t, key('save-technician-2'));
      expect(find.text(l.loginRequiredTitle), findsOneWidget);
      expect(
        (await SharedPreferences.getInstance()).containsKey(
          'customer_saved_professional_ids:guest',
        ),
        false,
      );
    },
  );
  testWidgets('home location, full catalog, portfolio owner, Explore tab', (
    t,
  ) async {
    await show(
      t,
      const IndividualCustomerDashboard(serviceLocation: 'Kothrud, Pune'),
    );
    await tap(t, find.text('Kothrud, Pune'));
    await tap(t, find.text('Baner, Pune'));
    await tap(t, find.text('View All'));
    expect(key('category-carpentry'), findsOneWidget);
    expect(key('category-painting'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(t, find.text('View work'));
    expect(
      t.widget<WorkDetailScreen>(find.byType(WorkDetailScreen)).item.providerId,
      'company-2',
    );
    await tap(t, find.byIcon(Icons.arrow_back).first);
    await t.pumpAndSettle();
    await tap(t, key('local-technician-2'));
    expect(
      t
          .widget<TechnicianProfileScreen>(find.byType(TechnicianProfileScreen))
          .technicianId,
      'technician-2',
    );
    await tap(t, find.byIcon(Icons.arrow_back).first);
    await t.pumpAndSettle();
    await tap(t, find.byIcon(Icons.explore_outlined).last);
    expect(find.text('Baner, Pune'), findsOneWidget);
    expect(find.text('Demo marketplace data'), findsNothing);
  });
  testWidgets('Hindi search, recents, clear and no matches at enlarged text', (
    t,
  ) async {
    await show(
      t,
      const CustomerExploreScreen(),
      lang: 'hi',
      scale: 2,
      width: 320,
    );
    await t.enterText(key('discovery-search'), 'नल');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(key('service-plumbing-leak-repair'), findsOneWidget);
    await t.enterText(key('discovery-search'), 'xxxx');
    await t.pumpAndSettle();
    final l = AppLocalizations.of(t.element(key('discovery-search')))!;
    expect(find.text(l.discoverEmpty), findsOneWidget);
    await tap(t, find.byTooltip(l.discoverClear));
    expect(find.widgetWithText(ActionChip, 'नल'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('loading failure retry and invalid category are distinct', (
    t,
  ) async {
    final repository = _FlakyDiscovery();
    await show(
      t,
      CustomerExploreScreen(
        discoveryRepository: repository,
        resultsOnly: true,
        location: 'Mumbai',
      ),
    );
    expect(find.text('Couldn’t load local discovery data.'), findsOneWidget);
    await tap(t, find.text('Try again'));
    expect(key('listing-technician-1'), findsOneWidget);
    await show(
      t,
      const CustomerExploreScreen(
        key: ValueKey('invalid'),
        categoryId: 'deleted',
      ),
    );
    expect(find.byKey(const ValueKey('selection')), findsNothing);
    expect(key('listing-technician-1'), findsNothing);
  });
  testWidgets(
    'back retains exact scroll offset and filter dismissal does not apply',
    (t) async {
      await show(
        t,
        const CustomerExploreScreen(resultsOnly: true, location: 'Baner, Pune'),
      );
      await t.drag(find.byType(ListView).first, const Offset(0, -510));
      await t.pumpAndSettle();
      final list = t.widget<ListView>(find.byType(ListView).first);
      final visible = find.byType(ListTile).hitTestable().first;
      await t.ensureVisible(visible);
      await t.pumpAndSettle();
      final offset = list.controller!.offset;
      await tap(t, visible);
      expect(find.byType(TechnicianProfileScreen), findsOneWidget);
      await tap(t, find.byIcon(Icons.arrow_back).first);
      expect(list.controller!.offset, closeTo(offset, .01));
      list.controller!.jumpTo(0);
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.tune));
      await tap(t, find.widgetWithText(ChoiceChip, 'Company'));
      Navigator.of(t.element(find.byType(CheckboxListTile).first)).pop();
      await t.pumpAndSettle();
      expect(key('listing-technician-2'), findsOneWidget);
    },
  );
  testWidgets(
    'hero company search opens local results without a visual replacement',
    (t) async {
      await show(
        t,
        const IndividualCustomerDashboard(
          serviceLocation: 'Baner, Pune',
          isGuest: true,
        ),
      );
      await t.enterText(find.byType(TextField).first, 'Vikram Services');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(key('listing-company-3'), findsOneWidget);
      await tap(t, key('listing-company-3'));
      expect(
        t
            .widget<TechnicianProfileScreen>(
              find.byType(TechnicianProfileScreen),
            )
            .isGuest,
        true,
      );
    },
  );
  testWidgets(
    'below hero and provider entry fit Hindi 2x on narrow and wide screens',
    (t) async {
      final repo = const DemoCustomerDiscoveryRepository();
      final categories = await const LocalDemoServiceCatalogRepository()
          .loadCategories();
      final people = await repo.loadRecommendedProfessionals();
      final work = await repo.loadWorkShowcase();
      for (final width in [320.0, 600.0]) {
        await show(
          t,
          Scaffold(
            body: SingleChildScrollView(
              child: DiscoveryHomeBody(
                categories: Future.value(categories),
                professionals: Future.value(people),
                work: Future.value(work),
                location: 'Baner, Pune',
                isGuest: false,
              ),
            ),
          ),
          lang: 'hi',
          scale: 2,
          width: width,
        );
        await t.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -400),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await show(
          t,
          const TechnicianProfileScreen(technicianId: 'technician-2'),
          lang: 'hi',
          scale: 2,
          width: width,
        );
        await t.drag(find.byType(ListView).first, const Offset(0, -600));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    },
  );
  test('local city, Hindi catalog search, company search and ordering use local records', () async {
    final catalog = await const LocalDemoServiceCatalogRepository()
        .loadCategories();
    final people = await const DemoCustomerDiscoveryRepository()
        .loadRecommendedProfessionals();
    final rows = discoveryResults(
      people: people,
      catalog: catalog,
      query: 'इलेक्ट्रिकल',
      location: 'Baner, Pune',
      localOnly: true,
      sort: DiscoverySort.experience,
    );
    expect(rows, isNotEmpty);
    expect(
      rows.every(
        (p) => p.location == 'Pune' && p.services.contains('Electrical'),
      ),
      isTrue,
    );
    expect(
      rows.first.experienceYears,
      greaterThanOrEqualTo(rows.last.experienceYears!),
    );
    expect(
      discoveryResults(
        people: people,
        catalog: catalog,
        query: 'Vikram Services',
        type: ProfessionalAccountType.serviceProviderCompany,
      ).single.id,
      'company-3',
    );
  });
}

class _FlakyDiscovery extends CustomerDiscoveryRepository {
  int calls = 0;
  @override
  Future<List<CustomerProfessional>> loadRecommendedProfessionals() async {
    if (calls++ == 0) throw StateError('demo storage failure');
    return const DemoCustomerDiscoveryRepository()
        .loadRecommendedProfessionals();
  }

  @override
  Future<List<WorkShowcaseItem>> loadWorkShowcase() async => [];
}
