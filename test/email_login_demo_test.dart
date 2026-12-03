import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/presentation/demo_account_picker_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/email_login_view.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget wrap(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }

  testWidgets('Google action opens an explicit local demo account state', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const EmailLoginView()));

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(DemoAccountPickerScreen), findsOneWidget);
    expect(
      find.text('Google sign-in is not connected in this local demo.'),
      findsOneWidget,
    );
    expect(find.text('Demo Customer'), findsOneWidget);
    expect(find.text('Demo Technician'), findsOneWidget);
    expect(find.text('Demo Business'), findsOneWidget);
    expect(find.text('Demo Corporate'), findsOneWidget);
  });

  testWidgets('local Google demo account opens its real role dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const EmailLoginView()));

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pumpAndSettle();

    expect(find.byType(IndividualCustomerDashboard), findsOneWidget);
    expect(find.byType(DemoAccountPickerScreen), findsNothing);
  });
}
