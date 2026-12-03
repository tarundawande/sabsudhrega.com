import 'package:flutter/material.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/language/presentation/language_selector_screen.dart';
import '../data/company_local_repository.dart';
import '../domain/company_local_models.dart';

class CompanySettingsScreen extends StatefulWidget {
  const CompanySettingsScreen({super.key, required this.companyId});
  final String companyId;
  @override
  State<CompanySettingsScreen> createState() => _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends State<CompanySettingsScreen> {
  late final CompanyLocalRepository _repository = CompanyLocalRepository(
    companyId: widget.companyId,
  );
  CompanyLocalSettings _settings = const CompanyLocalSettings();
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final value = await _repository.loadSettings();
    if (mounted) setState(() => _settings = value);
  }

  Future<void> _set(CompanyLocalSettings value) async {
    setState(() => _settings = value);
    await _repository.saveSettings(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companySettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(Icons.info_outline, color: AppColors.brand),
              title: Text(l10n.companyLocalSettingsTitle),
              subtitle: Text(l10n.companyLocalSettingsNotice),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.companyLanguageLabel),
                  subtitle: Text(
                    localeController.value.languageCode == 'hi'
                        ? 'हिन्दी'
                        : 'English',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LanguageSelectorScreen(),
                    ),
                  ),
                ),
                SwitchListTile(
                  title: Text(l10n.companyEmailNotificationsLabel),
                  value: _settings.email,
                  onChanged: (value) => _set(_settings.copyWith(email: value)),
                ),
                SwitchListTile(
                  title: Text(l10n.companyInAppUpdatesLabel),
                  value: _settings.push,
                  onChanged: (value) => _set(_settings.copyWith(push: value)),
                ),
                SwitchListTile(
                  title: Text(l10n.companySmsNotificationsLabel),
                  value: _settings.sms,
                  onChanged: (value) => _set(_settings.copyWith(sms: value)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text(l10n.companySecurityTitle),
              subtitle: Text(l10n.companySecurityNotice),
            ),
          ),
        ],
      ),
    );
  }
}
