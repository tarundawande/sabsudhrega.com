import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_customer_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_technician_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/service_provider_company_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/corporate_customer_registration_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class AccountTypeSelectionScreen extends StatefulWidget {
  const AccountTypeSelectionScreen({
    super.key,
    this.verifiedMobile,
    this.verifiedEmail,
  });

  final String? verifiedMobile;
  final String? verifiedEmail;

  @override
  State<AccountTypeSelectionScreen> createState() =>
      _AccountTypeSelectionScreenState();
}

class _AccountTypeSelectionScreenState
    extends State<AccountTypeSelectionScreen> {
  AccountType? _selectedType;

  void _continue() {
    if (_selectedType == null) {
      return;
    }
    final type = _selectedType!;
    switch (type) {
      case AccountType.individualCustomer:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => IndividualCustomerRegistrationScreen(
              verifiedMobile: widget.verifiedMobile,
              verifiedEmail: widget.verifiedEmail,
            ),
          ),
        );
        return;
      case AccountType.individualTechnician:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => IndividualTechnicianRegistrationScreen(
              verifiedMobile: widget.verifiedMobile,
              verifiedEmail: widget.verifiedEmail,
            ),
          ),
        );
        return;
      case AccountType.serviceProviderCompany:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ServiceProviderCompanyRegistrationScreen(
              verifiedMobile: widget.verifiedMobile,
              verifiedEmail: widget.verifiedEmail,
            ),
          ),
        );
        return;
      case AccountType.corporateCustomerCompany:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CorporateCustomerRegistrationScreen(
              verifiedMobile: widget.verifiedMobile,
              verifiedEmail: widget.verifiedEmail,
            ),
          ),
        );
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = <_AccountTypeItem>[
      _AccountTypeItem(
        type: AccountType.individualCustomer,
        icon: Icons.person_outline,
        title: l10n.accountTypeIndividualCustomerTitle,
        description: l10n.accountTypeIndividualCustomerDescription,
      ),
      _AccountTypeItem(
        type: AccountType.individualTechnician,
        icon: Icons.handyman_outlined,
        title: l10n.accountTypeIndividualTechnicianTitle,
        description: l10n.accountTypeIndividualTechnicianDescription,
      ),
      _AccountTypeItem(
        type: AccountType.serviceProviderCompany,
        icon: Icons.business_outlined,
        title: l10n.accountTypeServiceProviderTitle,
        description: l10n.accountTypeServiceProviderDescription,
      ),
      _AccountTypeItem(
        type: AccountType.corporateCustomerCompany,
        icon: Icons.corporate_fare_outlined,
        title: l10n.accountTypeCorporateCustomerTitle,
        description: l10n.accountTypeCorporateCustomerDescription,
      ),
    ];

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
          l10n.accountTypeSelectionTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.accountTypeSelectionHeading,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.accountTypeSelectionSubtitle,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _AccountTypeCard(
                              item: item,
                              selected: _selectedType == item.type,
                              onTap: () =>
                                  setState(() => _selectedType = item.type),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _selectedType == null ? null : _continue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.brand.withValues(
                          alpha: 0.38,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(l10n.continueButton),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTypeItem {
  const _AccountTypeItem({
    required this.type,
    required this.icon,
    required this.title,
    required this.description,
  });

  final AccountType type;
  final IconData icon;
  final String title;
  final String description;
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _AccountTypeItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.title,
      child: Material(
        color: selected ? AppColors.accentSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.brand : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.brand.withValues(alpha: 0.14)
                        : AppColors.accentSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: AppColors.brand, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? AppColors.brand : AppColors.textSecondary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountTypeNextStepView extends StatelessWidget {
  const AccountTypeNextStepView({super.key, required this.type});

  final AccountType type;

  String _title(AppLocalizations l10n) {
    switch (type) {
      case AccountType.individualCustomer:
        return l10n.individualCustomerTitle;
      case AccountType.individualTechnician:
        return l10n.individualTechnicianTitle;
      case AccountType.serviceProviderCompany:
        return l10n.serviceProviderCompanyTitle;
      case AccountType.corporateCustomerCompany:
        return l10n.corporateCustomerCompanyTitle;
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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.accountTypeNextStep,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
