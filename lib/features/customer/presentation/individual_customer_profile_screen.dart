import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'marketplace_tracking.dart';

import 'package:sabsudhrega_frontend/features/demo_data/presentation/demo_marketplace_metrics.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/widgets/profile_widgets.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_profile_editor.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_requests_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_account_screens.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';
import 'package:sabsudhrega_frontend/features/language/presentation/language_selector_screen.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_hub_screen.dart';
import 'package:sabsudhrega_frontend/features/notifications/presentation/notification_center_screen.dart';

import 'customer_activity.dart';
import '../../legal/presentation/faq_screen.dart';
import '../../legal/presentation/legal_page.dart';

import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class IndividualCustomerProfileScreen extends StatefulWidget {
  const IndividualCustomerProfileScreen({super.key, this.account});

  final DemoAccount? account;

  @override
  State<IndividualCustomerProfileScreen> createState() =>
      _IndividualCustomerProfileScreenState();
}

class _IndividualCustomerProfileScreenState
    extends State<IndividualCustomerProfileScreen> {
  DemoAccount? _account;

  DemoAccount? get account => _account ?? widget.account;

  @override
  void initState() {
    super.initState();
    _restoreProfile();
  }

  Future<void> _restoreProfile() async {
    final original = widget.account;
    if (original == null) return;
    final restored = await DemoProfileStore.load(original);
    if (mounted) setState(() => _account = restored);
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();
    return parts.map((part) => part[0].toUpperCase()).join();
  }

  Future<void> _editProfile(BuildContext context) async {
    final current = account;
    if (current == null) return;
    final updated = await Navigator.of(context).push<DemoAccount>(
      MaterialPageRoute(builder: (_) => DemoProfileEditor(account: current)),
    );
    if (updated != null && mounted) setState(() => _account = updated);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final a = account;
    if (a == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!context.mounted) return;
    final key = 'customer_deletion_draft:${a.id}';
    final pending = prefs.containsKey(key);
    final confirmed = await showProfileConfirmationDialog(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      message: pending
          ? marketText(
              context,
              'Withdraw the local deletion request?',
              'स्थानीय खाता हटाने का अनुरोध वापस लें?',
            )
          : marketText(
              context,
              'Save a deletion request on this device? No account or service records will be deleted.',
              'इस डिवाइस पर खाता हटाने का अनुरोध सहेजें? खाता और सेवा रिकॉर्ड नहीं हटेंगे।',
            ),
      cancelLabel: l10n.cancelButton,
      confirmLabel: l10n.confirmButton,
    );
    if (confirmed && context.mounted) {
      final ok = pending
          ? await prefs.remove(key)
          : await prefs.setString(key, DateTime.now().toIso8601String());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? marketText(
                      context,
                      'Preference saved on this device.',
                      'प्राथमिकता इस डिवाइस पर सहेजी गई।',
                    )
                  : marketText(context, 'Could not save.', 'सहेजा नहीं गया।'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = account?.displayName ?? l10n.customerFallbackName;
    final contact = [
      account?.email,
      account?.mobileNumber,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.profileTitle,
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
          ProfileHeader(
            initials: _initials(name),
            title: name,
            subtitle: contact,
            icon: Icons.person_outline,
            trailing: account == null
                ? null
                : VerificationBadge(
                    label: marketText(
                      context,
                      'Local demo account',
                      'स्थानीय डेमो खाता',
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ProfileSection(
            title: l10n.profileAccountSection,
            children: [
              ProfileOptionTile(
                icon: Icons.edit_outlined,
                title: l10n.editProfileButton2,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.location_on_outlined,
                title: l10n.addressesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CustomerAddressesScreen(account: account),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.assignment_outlined,
                title: l10n.myRequestsTitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CustomerRequestsScreen(),
                    ),
                  );
                },
              ),
              ProfileOptionTile(
                icon: Icons.history,
                title: l10n.bookingHistoryTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        const CustomerActivity(ActivityView.history),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.folder_copy_outlined,
                title: l10n.invoicesPaymentsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        const CustomerActivity(ActivityView.documents),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.bookmark_border,
                title: l10n.savedProfessionalsTitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SavedProfessionalsScreen(),
                    ),
                  );
                },
              ),
              ProfileOptionTile(
                icon: Icons.notifications_none,
                title: l10n.notificationsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => NotificationCenterScreen(
                      scopeId: account?.id ?? 'demo_customer',
                    ),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profilePreferencesSection,
            children: [
              ProfileOptionTile(
                icon: Icons.language,
                title: l10n.languageTitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const LanguageSelectorScreen(),
                    ),
                  );
                },
              ),
              ProfileOptionTile(
                icon: Icons.science_outlined,
                title: l10n.discoverDemoSettings,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text(l10n.discoverDemoSettings)),
                      body: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text(l10n.discoverDemo),
                          const DemoMarketplaceMetrics(role: 'customer'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.security_outlined,
                title: l10n.privacySecurityTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CustomerPrivacy(account: account),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profileSupportSection,
            children: [
              ProfileOptionTile(
                icon: Icons.help_outline,
                title: l10n.helpSupportTitle,
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const FaqScreen()));
                },
              ),
              ProfileOptionTile(
                icon: Icons.info_outline,
                title: l10n.aboutUsTitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LegalPageScreen(
                        title: l10n.aboutUsTitle,
                        body: l10n.aboutBody2,
                      ),
                    ),
                  );
                },
              ),
              ProfileOptionTile(
                icon: Icons.gavel,
                title: l10n.legalSupportTitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const LegalSupportHubScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profileSecuritySection,
            children: [
              ProfileOptionTile(
                icon: Icons.delete_outline,
                title: l10n.deleteAccountTitle,
                destructive: true,
                onTap: () => _deleteAccount(context),
              ),
              ProfileOptionTile(
                icon: Icons.logout,
                title: l10n.logoutButton,
                onTap: () async {
                  await DemoSessionStore.clear();
                  if (!context.mounted) return;
                  await Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const SignupView()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
