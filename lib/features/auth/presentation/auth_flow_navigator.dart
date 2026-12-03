import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_selection_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_dashboard_screen.dart';

/// Future navigation helper for the automatic login/sign-up flow.
///
/// Verification and account detection are intentionally not implemented yet.
/// This helper only defines where a verified result should route.
class AuthFlowNavigator {
  const AuthFlowNavigator();

  Future<void> routeAfterVerification(
    BuildContext context,
    AccountLookupResult result,
  ) async {
    if (result.isNewUser) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AccountTypeSelectionScreen()),
      );
      return;
    }

    final accountType = result.accountType;
    if (accountType != null) {
      final linked = result.account;
      final account = DemoAccount(
        id: result.accountId ?? linked?.id ?? 'local-demo-account',
        accountType: accountType,
        mobileNumber: linked?.primaryMobile?.value ?? '',
        email: linked?.primaryEmail?.value ?? '',
        displayName: 'Local demo account',
      );
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => demoDashboardFor(account)),
      );
    }
  }
}
