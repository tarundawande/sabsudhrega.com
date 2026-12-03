import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/widgets/demo_ui_widgets.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class DemoProfileEditor extends StatefulWidget {
  const DemoProfileEditor({super.key, required this.account});

  final DemoAccount account;

  @override
  State<DemoProfileEditor> createState() => _DemoProfileEditorState();
}

class _DemoProfileEditorState extends State<DemoProfileEditor> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final Map<String, TextEditingController> _detailControllers;
  late final Map<String, TextEditingController> _listControllers;
  bool _loading = true;
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;

  @override
  void initState() {
    super.initState();
    final account = DemoProfileStore.current(widget.account);
    final details = DemoProfileStore.details(account);
    _nameController = TextEditingController(text: account.displayName);
    _emailController = TextEditingController(text: account.email);
    _mobileController = TextEditingController(text: account.mobileNumber);
    _detailControllers = <String, TextEditingController>{
      'address': TextEditingController(text: details.address),
      'city': TextEditingController(text: details.city),
      'serviceCategory': TextEditingController(text: details.serviceCategory),
      'serviceAreas': TextEditingController(text: details.serviceAreas),
      'experience': TextEditingController(text: details.experience),
      'businessType': TextEditingController(text: details.businessType),
      'website': TextEditingController(text: details.website),
      'industry': TextEditingController(text: details.industry),
      'authorizedContact': TextEditingController(
        text: details.authorizedContact,
      ),
    };
    _listControllers = <String, TextEditingController>{
      'addresses': TextEditingController(text: details.addresses.join('\n')),
      'serviceAreaList': TextEditingController(
        text: details.serviceAreaList.join('\n'),
      ),
      'portfolioItems': TextEditingController(
        text: details.portfolioItems.join('\n'),
      ),
      'documents': TextEditingController(text: details.documents.join('\n')),
    };
    _notificationsEnabled = details.notificationsEnabled;
    _emailNotifications = details.emailNotifications;
    _pushNotifications = details.pushNotifications;
    _restore();
  }

  Future<void> _restore() async {
    final account = await DemoProfileStore.load(widget.account);
    if (!mounted) return;
    final details = DemoProfileStore.details(account);
    _nameController.text = account.displayName;
    _emailController.text = account.email;
    for (final entry in _detailControllers.entries) {
      entry.value.text = _detailValue(details, entry.key);
    }
    _listControllers['addresses']!.text = details.addresses.join('\n');
    _listControllers['serviceAreaList']!.text = details.serviceAreaList.join(
      '\n',
    );
    _listControllers['portfolioItems']!.text = details.portfolioItems.join(
      '\n',
    );
    _listControllers['documents']!.text = details.documents.join('\n');
    setState(() {
      _notificationsEnabled = details.notificationsEnabled;
      _emailNotifications = details.emailNotifications;
      _pushNotifications = details.pushNotifications;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    for (final controller in _detailControllers.values) {
      controller.dispose();
    }
    for (final controller in _listControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty || !email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileDetailsInvalidMessage)),
      );
      return;
    }
    final updated = await DemoProfileStore.savePersisted(
      widget.account,
      displayName: name,
      email: email,
      details: DemoProfileDetails(
        address: _detailControllers['address']!.text.trim(),
        city: _detailControllers['city']!.text.trim(),
        serviceCategory: _detailControllers['serviceCategory']!.text.trim(),
        serviceAreas: _detailControllers['serviceAreas']!.text.trim(),
        experience: _detailControllers['experience']!.text.trim(),
        businessType: _detailControllers['businessType']!.text.trim(),
        website: _detailControllers['website']!.text.trim(),
        industry: _detailControllers['industry']!.text.trim(),
        authorizedContact: _detailControllers['authorizedContact']!.text.trim(),
        addresses: _lines('addresses'),
        serviceAreaList: _lines('serviceAreaList'),
        portfolioItems: _lines('portfolioItems'),
        documents: _lines('documents'),
        notificationsEnabled: _notificationsEnabled,
        emailNotifications: _emailNotifications,
        pushNotifications: _pushNotifications,
      ),
    );
    if (mounted) Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final roleFields = switch (widget.account.accountType) {
      AccountType.individualCustomer => <String>['address', 'city'],
      AccountType.individualTechnician => <String>[
        'serviceCategory',
        'serviceAreas',
        'experience',
      ],
      AccountType.serviceProviderCompany => <String>['businessType', 'website'],
      AccountType.corporateCustomerCompany => <String>[
        'industry',
        'authorizedContact',
      ],
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileButton2)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const DemoModeBanner(),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  key: const Key('profile-name-field'),
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.profileNameLabel),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('profile-email-field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _mobileController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: l10n.mobileNumberLabel,
                    helperText: l10n.profileMobileReadOnlyMessage,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ...roleFields.map(
                  (field) => _textField(
                    keyName: field,
                    label: _fieldLabel(l10n, field),
                  ),
                ),
                _multilineField(
                  keyName: 'addresses',
                  label: l10n.profileAddressesLabel,
                  hint: l10n.profileListHint,
                ),
                if (widget.account.accountType ==
                        AccountType.individualTechnician ||
                    widget.account.accountType ==
                        AccountType.serviceProviderCompany)
                  _multilineField(
                    keyName: 'serviceAreaList',
                    label: l10n.profileServiceAreasLabel,
                    hint: l10n.profileListHint,
                  ),
                if (widget.account.accountType ==
                        AccountType.individualTechnician ||
                    widget.account.accountType ==
                        AccountType.serviceProviderCompany)
                  _multilineField(
                    keyName: 'portfolioItems',
                    label: l10n.profilePortfolioLabel,
                    hint: l10n.profileListHint,
                  ),
                if (widget.account.accountType !=
                    AccountType.individualCustomer)
                  _multilineField(
                    keyName: 'documents',
                    label: l10n.profileDocumentsLabel,
                    hint: l10n.profileListHint,
                  ),
                AppFormSection(
                  title: l10n.profilePreferencesSection,
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.notificationsTitle),
                        value: _notificationsEnabled,
                        onChanged: (value) =>
                            setState(() => _notificationsEnabled = value),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.profileEmailNotificationsLabel),
                        value: _emailNotifications,
                        onChanged: _notificationsEnabled
                            ? (value) =>
                                  setState(() => _emailNotifications = value)
                            : null,
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.profilePushNotificationsLabel),
                        value: _pushNotifications,
                        onChanged: _notificationsEnabled
                            ? (value) =>
                                  setState(() => _pushNotifications = value)
                            : null,
                      ),
                    ],
                  ),
                ),
                AppPrimaryButton(
                  label: l10n.saveProfileButton,
                  icon: Icons.save_outlined,
                  onPressed: _save,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSecondaryButton(
                  label: l10n.cancelButton,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
    );
  }

  Widget _textField({required String keyName, required String label}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        key: Key('profile-$keyName-field'),
        controller: _detailControllers[keyName],
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _multilineField({
    required String keyName,
    required String label,
    required String hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        key: Key('profile-$keyName-field'),
        controller: _listControllers[keyName],
        minLines: 2,
        maxLines: 4,
        decoration: InputDecoration(labelText: label, helperText: hint),
      ),
    );
  }

  List<String> _lines(String key) => _listControllers[key]!.text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  String _detailValue(DemoProfileDetails details, String key) {
    return switch (key) {
      'address' => details.address,
      'city' => details.city,
      'serviceCategory' => details.serviceCategory,
      'serviceAreas' => details.serviceAreas,
      'experience' => details.experience,
      'businessType' => details.businessType,
      'website' => details.website,
      'industry' => details.industry,
      'authorizedContact' => details.authorizedContact,
      _ => '',
    };
  }

  String _fieldLabel(AppLocalizations l10n, String field) {
    return switch (field) {
      'address' => l10n.profileAddressLabel,
      'city' => l10n.profileCityLabel,
      'serviceCategory' => l10n.profileServiceCategoryLabel,
      'serviceAreas' => l10n.profileServiceAreasLabel,
      'experience' => l10n.profileExperienceLabel,
      'businessType' => l10n.profileBusinessTypeLabel,
      'website' => l10n.profileWebsiteLabel,
      'industry' => l10n.profileIndustryLabel,
      'authorizedContact' => l10n.profileAuthorizedContactLabel,
      _ => field,
    };
  }
}
