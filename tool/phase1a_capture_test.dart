import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_explore_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['Inter', 'NotoSansDevanagari', 'MaterialIcons']) {
      await (FontLoader(family)..addFont(
            rootBundle.load(
              family == 'MaterialIcons'
                  ? 'fonts/MaterialIcons-Regular.otf'
                  : 'assets/fonts/$family.ttf',
            ),
          ))
          .load();
    }
  });
  const phase = String.fromEnvironment('CAPTURE', defaultValue: 'after');
  const output = String.fromEnvironment(
    'OUTPUT',
    defaultValue: 'customer_phase_1a',
  );
  for (final language in ['en', 'hi']) {
    testWidgets('record $language dashboard', (tester) async {
      // Test-only capture harness, invoked explicitly with flutter test.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c).copyWith(disableAnimations: true),
            child: w!,
          ),
          home: const IndividualCustomerDashboard(
            serviceLocation: 'Baner, Pune',
          ),
        ),
      );
      Future<void> capture(String surface) async {
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../docs/$output/$phase-$surface-$language.png'),
        );
      }

      await capture('home');
      await tester.dragFrom(const Offset(160, 700), const Offset(0, -510));
      await capture('showcase');
      await tester.tap(find.byIcon(Icons.explore_outlined).last);
      await capture('explore');
      if (phase == 'after') {
        await tester.enterText(
          find.byKey(const ValueKey('discovery-search')),
          'Plumbing',
        );
        await capture('search');
        await tester.ensureVisible(
          find.byKey(const ValueKey('service-plumbing-leak-repair')),
        );
        await tester.tap(
          find.byKey(const ValueKey('service-plumbing-leak-repair')),
        );
        await capture('results');
        await tester.tap(find.byIcon(Icons.tune));
        await capture('filters');
        Navigator.of(tester.element(find.byType(CheckboxListTile).first)).pop();
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('listing-technician-3')),
        );
        await tester.tap(find.byKey(const ValueKey('listing-technician-3')));
        await capture('profile-entry');
        expect(find.byType(TechnicianProfileScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(TechnicianProfileScreen)))
            .pop();
        await tester.pumpAndSettle();
        expect(find.byType(CustomerExploreScreen), findsOneWidget);
      }
    });
  }
}
