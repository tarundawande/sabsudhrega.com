import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

/// Temporary, clearly labelled placeholder for account types whose
/// registration form is not implemented yet.
///
/// No account is created from this screen. Real registration happens only
/// after the relevant form is completed.
class AccountTypeRegistrationPlaceholderScreen extends StatelessWidget {
  const AccountTypeRegistrationPlaceholderScreen({
    super.key,
    required this.accountType,
    this.verifiedMobile,
    this.verifiedEmail,
  });

  final AccountType accountType;
  final String? verifiedMobile;
  final String? verifiedEmail;

  String _title(AppLocalizations l10n) {
    switch (accountType) {
      case AccountType.individualCustomer:
        return l10n.accountTypeIndividualCustomerTitle;
      case AccountType.individualTechnician:
        return l10n.accountTypeIndividualTechnicianTitle;
      case AccountType.serviceProviderCompany:
        return l10n.accountTypeServiceProviderTitle;
      case AccountType.corporateCustomerCompany:
        return l10n.accountTypeCorporateCustomerTitle;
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.accountTypePlaceholderBadge,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Icon(
                    Icons.construction_outlined,
                    color: AppColors.brand,
                    size: 56,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _title(l10n),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.accountTypePlaceholderNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
