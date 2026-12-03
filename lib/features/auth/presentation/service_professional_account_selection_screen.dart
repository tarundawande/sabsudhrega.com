import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_technician_registration_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/service_provider_company_registration_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

enum ServiceProfessionalType { individualTechnician, serviceProviderCompany }

class ServiceProfessionalAccountSelectionScreen extends StatefulWidget {
  const ServiceProfessionalAccountSelectionScreen({
    super.key,
    this.verifiedMobile,
    this.verifiedEmail,
  });

  final String? verifiedMobile;
  final String? verifiedEmail;

  @override
  State<ServiceProfessionalAccountSelectionScreen> createState() =>
      _ServiceProfessionalAccountSelectionScreenState();
}

class _ServiceProfessionalAccountSelectionScreenState
    extends State<ServiceProfessionalAccountSelectionScreen> {
  ServiceProfessionalType? _selectedType;

  void _continue() {
    if (_selectedType == null) {
      return;
    }
    final accountType =
        _selectedType == ServiceProfessionalType.individualTechnician
        ? AccountType.individualTechnician
        : AccountType.serviceProviderCompany;
    if (accountType == AccountType.individualTechnician) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => IndividualTechnicianRegistrationScreen(
            verifiedMobile: widget.verifiedMobile,
            verifiedEmail: widget.verifiedEmail,
          ),
        ),
      );
      return;
    }
    if (accountType == AccountType.serviceProviderCompany) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ServiceProviderCompanyRegistrationScreen(
            verifiedMobile: widget.verifiedMobile,
            verifiedEmail: widget.verifiedEmail,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceProfessionalRegistrationPlaceholderView(
          accountType: accountType,
        ),
      ),
    );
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
          l10n.serviceProfessionalSelectionTitle,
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.serviceProfessionalSelectionSubtitle,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _ServiceProfessionalCard(
                      icon: Icons.handyman_outlined,
                      title: l10n.individualTechnicianTitle,
                      description: l10n.individualTechnicianDescription,
                      selected:
                          _selectedType ==
                          ServiceProfessionalType.individualTechnician,
                      onTap: () => setState(
                        () => _selectedType =
                            ServiceProfessionalType.individualTechnician,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ServiceProfessionalCard(
                      icon: Icons.business_outlined,
                      title: l10n.serviceProviderCompanyTitle,
                      description: l10n.serviceProviderCompanyDescription,
                      selected:
                          _selectedType ==
                          ServiceProfessionalType.serviceProviderCompany,
                      onTap: () => setState(
                        () => _selectedType =
                            ServiceProfessionalType.serviceProviderCompany,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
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
          ],
        ),
      ),
    );
  }
}

class _ServiceProfessionalCard extends StatelessWidget {
  const _ServiceProfessionalCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.accentSurface : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.accentSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.brand, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle,
                  color: AppColors.brand,
                  size: 22,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceProfessionalRegistrationPlaceholderView extends StatelessWidget {
  const ServiceProfessionalRegistrationPlaceholderView({
    super.key,
    required this.accountType,
  });

  final AccountType accountType;

  String _title(AppLocalizations l10n) {
    switch (accountType) {
      case AccountType.individualTechnician:
        return l10n.individualTechnicianTitle;
      case AccountType.serviceProviderCompany:
        return l10n.serviceProviderCompanyTitle;
      default:
        return l10n.accountTypeSelectionTitle;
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
            'Registration flow for this account type will be available soon.',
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
