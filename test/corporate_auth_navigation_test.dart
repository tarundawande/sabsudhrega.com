import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_dashboard_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/otp_verification_screen.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_dashboard.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_enterprise_screen.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_dashboard.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/individual_technician_dashboard.dart';
import 'package:sabsudhrega_frontend/features/splash/presentation/splash_screen.dart';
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

  test('Corporate demo identities resolve to the canonical account', () async {
    final mobile = await DemoSessionStore.lookup(
      const VerifiedIdentity(
        type: AuthIdentityType.mobile,
        value: '9090909093',
      ),
    );
    final email = await DemoSessionStore.lookup(
      const VerifiedIdentity(
        type: AuthIdentityType.email,
        value: 'demo3@gmail.com',
      ),
    );

    expect(mobile?.id, 'demo_corporate');
    expect(mobile?.accountType, AccountType.corporateCustomerCompany);
    expect(email?.id, 'demo_corporate');
    expect(email?.accountType, AccountType.corporateCustomerCompany);
  });

  test('all demo account switches restore their matching dashboard', () async {
    for (final account in DemoAccountRepository.accounts) {
      await DemoSessionStore.save(account);
      expect((await DemoSessionStore.load())?.id, account.id);
      expect(demoDashboardFor(account), isA<Widget>());
    }

    expect(
      demoDashboardFor(DemoAccountRepository.accounts[0]),
      isA<IndividualCustomerDashboard>(),
    );
    expect(
      demoDashboardFor(DemoAccountRepository.accounts[1]),
      isA<IndividualTechnicianDashboard>(),
    );
    expect(
      demoDashboardFor(DemoAccountRepository.accounts[2]),
      isA<ServiceProviderCompanyDashboard>(),
    );
    expect(
      demoDashboardFor(DemoAccountRepository.accounts[3]),
      isA<CorporateCustomerDashboard>(),
    );

    await DemoSessionStore.clear();
    expect(await DemoSessionStore.load(), isNull);
  });

  testWidgets('Corporate dashboard opens the enterprise Home tab', (
    tester,
  ) async {
    final account = DemoAccountRepository.accounts.last;
    await tester.pumpWidget(wrap(demoDashboardFor(account)));
    await tester.pumpAndSettle();

    expect(find.byType(CorporateCustomerDashboard), findsOneWidget);
    expect(find.byType(CorporateEnterpriseScreen), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Workspace section'), findsOneWidget);
    expect(find.text('Contracts'), findsOneWidget);
  });

  testWidgets('Corporate mobile OTP routes to enterprise Home', (tester) async {
    await tester.pumpWidget(
      wrap(
        const OtpVerificationScreen(
          identityType: AuthIdentityType.mobile,
          identifier: '9090909093',
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.byType(CorporateCustomerDashboard), findsOneWidget);
    expect(find.byType(CorporateEnterpriseScreen), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('Corporate session restoration returns to enterprise Home', (
    tester,
  ) async {
    await DemoSessionStore.save(DemoAccountRepository.accounts.last);
    await tester.pumpWidget(wrap(const SplashScreen()));
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(CorporateCustomerDashboard), findsOneWidget);
    expect(find.byType(CorporateEnterpriseScreen), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });
}
