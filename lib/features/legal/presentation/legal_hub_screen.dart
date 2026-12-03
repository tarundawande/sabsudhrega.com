import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/widgets/profile_widgets.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/legal/presentation/faq_screen.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_page.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/grievance_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class LegalSupportHubScreen extends StatelessWidget {
  const LegalSupportHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.legalSupportTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          ProfileSection(
            title: l10n.legalSectionTitle,
            children: [
              _LegalTile(
                title: l10n.privacyPolicyTitle,
                body: l10n.privacyPolicyBody,
              ),
              _LegalTile(title: l10n.termsTitle2, body: l10n.termsBody2),
              _LegalTile(title: l10n.refundTitle, body: l10n.refundBody),
              _LegalTile(title: l10n.paymentTitle, body: l10n.paymentBody),
              _LegalTile(
                title: l10n.disclaimerTitle,
                body: l10n.disclaimerBody,
              ),
              _LegalTile(
                title: l10n.serviceTermsTitle,
                body: l10n.serviceTermsBody,
              ),
              _LegalTile(
                title: l10n.userConductTitle,
                body: l10n.userConductBody,
              ),
              _LegalTile(
                title: l10n.technicianGuidelinesTitle,
                body: l10n.technicianGuidelinesBody,
              ),
              _LegalTile(title: l10n.safetyTitle, body: l10n.safetyBody),
              _LegalTile(
                title: l10n.accountDeletionTitle,
                body: l10n.accountDeletionBody,
              ),
            ],
          ),
          ProfileSection(
            title: l10n.supportSectionTitle,
            children: [
              _NavTile(
                icon: Icons.help_center_outlined,
                title: l10n.helpCenterTitle,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const FaqScreen())),
              ),
              _LegalTile(
                title: l10n.contactSupportTitle,
                body: l10n.contactBody,
              ),
              _NavTile(
                icon: Icons.report_problem_outlined,
                title: l10n.reportProblemTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReportUserScreen()),
                ),
              ),
              _NavTile(
                icon: Icons.gavel,
                title: l10n.grievanceTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GrievanceScreen()),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.aboutSectionTitle,
            children: [
              _LegalTile(title: l10n.aboutUsTitle, body: l10n.aboutBody2),
              _LegalTile(title: l10n.appInfoTitle, body: l10n.appInfoBody),
              _LegalTile(title: l10n.licensesTitle, body: l10n.licensesBody),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegalTile extends StatelessWidget {
  const _LegalTile({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ProfileOptionTile(
      icon: Icons.description_outlined,
      title: title,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LegalPageScreen(title: title, body: body),
          ),
        );
      },
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ProfileOptionTile(icon: icon, title: title, onTap: onTap);
  }
}
