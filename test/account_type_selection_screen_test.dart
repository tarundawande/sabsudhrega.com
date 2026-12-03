import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_registration_placeholder_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_selection_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_customer_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_technician_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/service_provider_company_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/corporate_customer_registration_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  const enTitles = <String>[
    'Individual Customer',
    'Individual Technician',
    'Service Provider Company / Business',
    'Corporate Customer Company (AMC Customer)',
  ];

  Widget wrap(Widget home, {Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  Future<void> openSelectionScreen(WidgetTester tester) async {
    await tester.pumpWidget(wrap(const _BackHost()));
    Navigator.of(tester.element(find.byType(_BackHost))).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const AccountTypeSelectionScreen(verifiedMobile: '+919999999999'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> selectCard(WidgetTester tester, String title) async {
    final finder = find.text(title);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('AccountTypeSelectionScreen', () {
    testWidgets('shows heading, subtitle and all four options', (tester) async {
      await openSelectionScreen(tester);

      expect(find.text('Choose Your Account Type'), findsOneWidget);
      expect(
        find.text('How would you like to join Sabsudhrega?'),
        findsOneWidget,
      );
      for (final title in enTitles) {
        expect(find.text(title), findsOneWidget);
      }
      expect(find.text('Continue'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byIcon(Icons.handyman_outlined), findsOneWidget);
      expect(find.byIcon(Icons.business_outlined), findsOneWidget);
      expect(find.byIcon(Icons.corporate_fare_outlined), findsOneWidget);
    });

    testWidgets('Continue stays disabled until an option is selected', (
      tester,
    ) async {
      await openSelectionScreen(tester);

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);

      await selectCard(tester, 'Individual Technician');

      final enabled = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(enabled.onPressed, isNotNull);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(3));
    });

    testWidgets('only one card can be selected at a time', (tester) async {
      await openSelectionScreen(tester);

      await selectCard(tester, 'Individual Customer');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      await selectCard(tester, 'Corporate Customer Company (AMC Customer)');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(3));
    });

    testWidgets('Continue opens Individual Customer registration', (
      tester,
    ) async {
      await openSelectionScreen(tester);

      await selectCard(tester, 'Individual Customer');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.byType(IndividualCustomerRegistrationScreen), findsOneWidget);
      expect(
        find.byType(AccountTypeRegistrationPlaceholderScreen),
        findsNothing,
      );
    });

    testWidgets('Continue opens Individual Technician registration', (
      tester,
    ) async {
      await openSelectionScreen(tester);

      await selectCard(tester, 'Individual Technician');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(
        find.byType(IndividualTechnicianRegistrationScreen),
        findsOneWidget,
      );
      expect(
        find.byType(AccountTypeRegistrationPlaceholderScreen),
        findsNothing,
      );
      expect(find.text('Individual Technician Registration'), findsOneWidget);
      expect(find.byKey(const Key('fullNameField')), findsOneWidget);
    });

    testWidgets('Continue opens Service Provider Company registration', (
      tester,
    ) async {
      await openSelectionScreen(tester);

      await selectCard(tester, 'Service Provider Company / Business');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(
        find.byType(ServiceProviderCompanyRegistrationScreen),
        findsOneWidget,
      );
      expect(
        find.text('Service Provider Company Registration'),
        findsOneWidget,
      );
    });

    testWidgets('Continue opens Corporate Customer registration', (
      tester,
    ) async {
      await openSelectionScreen(tester);

      await selectCard(tester, 'Corporate Customer Company (AMC Customer)');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.byType(CorporateCustomerRegistrationScreen), findsOneWidget);
      expect(find.text('Corporate Customer Registration'), findsOneWidget);
    });

    testWidgets('back button pops back to the previous screen', (tester) async {
      await openSelectionScreen(tester);
      expect(find.byType(AccountTypeSelectionScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(AccountTypeSelectionScreen), findsNothing);
      expect(find.byType(_BackHost), findsOneWidget);
    });

    testWidgets('back button on technician registration returns to selection', (
      tester,
    ) async {
      await openSelectionScreen(tester);
      await selectCard(tester, 'Individual Technician');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(
        find.byType(IndividualTechnicianRegistrationScreen),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(IndividualTechnicianRegistrationScreen), findsNothing);
      expect(find.byType(AccountTypeSelectionScreen), findsOneWidget);
    });

    testWidgets('small screen layout does not overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await openSelectionScreen(tester);

      for (final title in enTitles) {
        final finder = find.text(title);
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        expect(finder, findsOneWidget);
      }

      await selectCard(tester, 'Corporate Customer Company (AMC Customer)');
      expect(find.text('Continue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide screen keeps content centred and constrained', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await openSelectionScreen(tester);

      final card = find.ancestor(
        of: find.text('Individual Customer'),
        matching: find.byType(InkWell),
      );
      final cardRect = tester.getRect(card);
      expect(cardRect.width, lessThanOrEqualTo(440));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Hindi translations', (tester) async {
      await tester.pumpWidget(
        wrap(const AccountTypeSelectionScreen(), locale: const Locale('hi')),
      );
      await tester.pumpAndSettle();

      expect(find.text('अपना खाता प्रकार चुनें'), findsOneWidget);
      expect(
        find.text('आप सबसुधरेगा पर किस रूप में जुड़ना चाहते हैं?'),
        findsOneWidget,
      );
      expect(find.text('व्यक्तिगत ग्राहक'), findsOneWidget);
      expect(find.text('Individual Technician'), findsOneWidget);
      expect(find.text('Service Provider Company / Business'), findsOneWidget);
      expect(
        find.text('Corporate Grahak Company (AMC Customer)'),
        findsOneWidget,
      );
    });
  });
}

class _BackHost extends StatelessWidget {
  const _BackHost();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('previous screen')));
  }
}
