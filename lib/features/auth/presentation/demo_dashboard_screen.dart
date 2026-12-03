import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_dashboard.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_dashboard.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/individual_customer_dashboard.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/individual_technician_dashboard.dart';

Widget demoDashboardFor(DemoAccount account) {
  switch (account.accountType) {
    case AccountType.individualCustomer:
      return IndividualCustomerDashboard(account: account);
    case AccountType.individualTechnician:
      return IndividualTechnicianDashboard(account: account);
    case AccountType.serviceProviderCompany:
      return ServiceProviderCompanyDashboard(account: account);
    case AccountType.corporateCustomerCompany:
      return CorporateCustomerDashboard(account: account);
  }
}

class DemoDashboardScreen extends StatelessWidget {
  const DemoDashboardScreen({super.key, required this.account});

  final DemoAccount account;

  String _title(AppLocalizations l10n) {
    switch (account.accountType) {
      case AccountType.individualCustomer:
        return 'Individual Customer Dashboard';
      case AccountType.individualTechnician:
        return 'Individual Technician Dashboard';
      case AccountType.serviceProviderCompany:
        return 'Business Dashboard';
      case AccountType.corporateCustomerCompany:
        return 'Corporate / AMC Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          _title(l10n),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _title(l10n),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Demo account ID: ${account.id}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This is a temporary placeholder dashboard.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const SignupView()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brand,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
