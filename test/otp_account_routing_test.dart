import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_selection_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_dashboard_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/individual_technician_dashboard.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_dashboard.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_dashboard.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/otp_verification_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> pumpOtpScreen(
    WidgetTester tester, {
    AuthIdentityType identityType = AuthIdentityType.mobile,
    required String identifier,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OtpVerificationScreen(
          identityType: identityType,
          identifier: identifier,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> submitOtp(WidgetTester tester, String otp) async {
    await tester.enterText(find.byType(TextField), otp);
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
  }

  group('OTP verification gating', () {
    testWidgets('incorrect OTP never opens the account type screen', (
      tester,
    ) async {
      await pumpOtpScreen(tester, identifier: '+919999999999');
      await submitOtp(tester, '999999');

      expect(find.byType(AccountTypeSelectionScreen), findsNothing);
      expect(find.byType(DemoDashboardScreen), findsNothing);
      expect(
        find.text('Incorrect OTP. Use 123456 for the demo.'),
        findsOneWidget,
      );
    });

    testWidgets('correct OTP opens selection screen for unknown mobile', (
      tester,
    ) async {
      await pumpOtpScreen(tester, identifier: '+919999999999');
      await submitOtp(tester, '123456');

      expect(find.byType(AccountTypeSelectionScreen), findsOneWidget);
      expect(find.byType(DemoDashboardScreen), findsNothing);
    });

    testWidgets('correct OTP opens selection screen for unknown email', (
      tester,
    ) async {
      await pumpOtpScreen(
        tester,
        identityType: AuthIdentityType.email,
        identifier: 'unknown@example.com',
      );
      await submitOtp(tester, '123456');

      expect(find.byType(AccountTypeSelectionScreen), findsOneWidget);
      expect(find.byType(DemoDashboardScreen), findsNothing);
    });

    for (final account in DemoAccountRepository.accounts) {
      testWidgets('demo account ${account.id} opens its dashboard', (
        tester,
      ) async {
        await pumpOtpScreen(tester, identifier: account.mobileNumber);
        await submitOtp(tester, '123456');

        if (account.accountType == AccountType.individualCustomer) {
          expect(find.byType(IndividualCustomerDashboard), findsOneWidget);
        } else if (account.accountType == AccountType.individualTechnician) {
          expect(find.byType(IndividualTechnicianDashboard), findsOneWidget);
        } else if (account.accountType == AccountType.serviceProviderCompany) {
          expect(find.byType(ServiceProviderCompanyDashboard), findsOneWidget);
        } else if (account.accountType ==
            AccountType.corporateCustomerCompany) {
          expect(find.byType(CorporateCustomerDashboard), findsOneWidget);
        } else {
          expect(find.byType(DemoDashboardScreen), findsOneWidget);
        }
        expect(find.byType(AccountTypeSelectionScreen), findsNothing);
      });
    }

    testWidgets('demo email account opens its dashboard', (tester) async {
      await pumpOtpScreen(
        tester,
        identityType: AuthIdentityType.email,
        identifier: 'demo@gmail.com',
      );
      await submitOtp(tester, '123456');

      expect(find.byType(IndividualCustomerDashboard), findsOneWidget);
      expect(find.byType(AccountTypeSelectionScreen), findsNothing);
    });
  });
}
