import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/operations/presentation/operations_module_screens.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_operations_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  final routes = <(Widget, String)>[
    (const GstSettingsScreen(), 'GST Settings'),
    (const InvoicesScreen(), 'Invoices'),
    (const PaymentsScreen(), 'Payments'),
    (const ReceiptsScreen(), 'Payment Receipts'),
    (const AmcContractsScreen(), 'AMC Contracts'),
    (const WorkReportsScreen(), 'Work Reports'),
    (const DocumentsScreen(), 'Documents'),
    (const CorporateWorkReportsScreen(), 'Work Reports'),
    (const CorporateReceiptsScreen(), 'Payment Receipts'),
    (const CorporateDocumentsScreen(), 'Documents'),
    (const AccountSettingsScreen(), 'Account Settings'),
    (const EmployeeManagementScreen(), 'Employee Management'),
    (const RolesPermissionsScreen(), 'Roles & Permissions'),
    (const NotificationPreferencesScreen(), 'Notification Preferences'),
    (const SecuritySettingsScreen(), 'Security Settings'),
    (const BankDetailsScreen(), 'Bank Details'),
  ];

  for (final route in routes) {
    testWidgets('${route.$2} opens its own destination', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: route.$1,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(route.$2), findsOneWidget);
      expect(
        find.byType(AccountSettingsScreen),
        route.$1 is AccountSettingsScreen ? findsOneWidget : findsNothing,
      );
    });
  }
}
