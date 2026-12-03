import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_inner_screens.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('corporate providers search and open local detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CorporateProvidersScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CoolCare Services Pvt. Ltd.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'does-not-exist');
    await tester.pump();
    expect(find.text('No providers match this search.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'coolcare');
    await tester.pump();
    await tester.tap(find.text('CoolCare Services Pvt. Ltd.'));
    await tester.pumpAndSettle();

    expect(find.text('Coverage'), findsOneWidget);
    expect(find.text('Request AMC quote'), findsOneWidget);
    await tester.tap(find.text('Request AMC quote'));
    await tester.pumpAndSettle();
    expect(find.text('AMC enquiry'), findsOneWidget);
    await tester.tap(find.text('Review enquiry'));
    await tester.pump();
    expect(find.text('Enter the equipment needing coverage.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('amc-equipment-field')),
      'Plant 1 split AC',
    );
    await tester.dragFrom(const Offset(400, 520), const Offset(0, -240));
    await tester.pump();
    await tester.tap(find.text('Review enquiry'));
    await tester.pump();
    expect(find.text('Review AMC enquiry'), findsOneWidget);
    await tester.dragFrom(const Offset(400, 520), const Offset(0, -180));
    await tester.pump();
    await tester.ensureVisible(find.byType(ElevatedButton).last);
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('AMC enquiry submitted locally'),
      findsOneWidget,
    );
  });

  testWidgets('external provider actions explain demo limits', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CorporateProviderDetailScreen(
          provider: CorporateProvider(
            id: 'CP-1',
            name: 'CoolCare Services Pvt. Ltd.',
            verified: true,
            contractSummary: 'Pune coverage',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(find.text('External contact unavailable in demo'), findsOneWidget);
    expect(find.text('Open scoped enquiry'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text('External contact unavailable in demo'), findsOneWidget);
  });
}
