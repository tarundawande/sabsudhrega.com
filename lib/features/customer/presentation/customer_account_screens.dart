import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';

import 'marketplace_tracking.dart';
import 'customer_activity.dart';

import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class CustomerAddressesScreen extends StatefulWidget {
  const CustomerAddressesScreen({super.key, this.account});

  final DemoAccount? account;

  @override
  State<CustomerAddressesScreen> createState() =>
      _CustomerAddressesScreenState();
}

class _CustomerAddressesScreenState extends State<CustomerAddressesScreen> {
  late List<String> _addresses;

  @override
  void initState() {
    super.initState();
    _addresses = widget.account == null
        ? <String>['Kothrud, Pune']
        : DemoProfileStore.details(widget.account!).addresses.toList();
    if (_addresses.isEmpty) _addresses.add('Kothrud, Pune');
  }

  Future<void> _addAddress([int? index]) async {
    String value = index == null ? '' : _addresses[index];
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(marketText(context, 'Service address', 'सेवा पता')),
        content: TextFormField(
          initialValue: value,
          onChanged: (v) => value = v,
          autofocus: true,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: marketText(context, 'Address and city', 'पता और शहर'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, value.trim()),
            child: Text(marketText(context, 'Save', 'सहेजें')),
          ),
        ],
      ),
    );
    if (!mounted || saved == null || saved.isEmpty) return;
    setState(() {
      if (index == null) {
        _addresses.add(saved);
      } else {
        _addresses[index] = saved;
      }
    });
    await _persist();
  }

  Future<void> _persist() async {
    final account = widget.account;
    if (account == null) return;
    final details = DemoProfileStore.details(account);
    await DemoProfileStore.savePersisted(
      account,
      displayName: DemoProfileStore.current(account).displayName,
      email: DemoProfileStore.current(account).email,
      details: DemoProfileDetails.fromJson(<String, dynamic>{
        'addresses': _addresses,
        'address': _addresses.first,
      }, fallback: details),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.addressesTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _addresses.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == _addresses.length) {
            return OutlinedButton.icon(
              onPressed: _addAddress,
              icon: const Icon(Icons.add),
              label: Text(l10n.addNewAddressButton),
            );
          }
          return WorkspacePanel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.location_on_outlined,
                color: AppColors.brand,
              ),
              title: Text(_addresses[index]),
              onTap: () => _addAddress(index),
              subtitle: index == 0
                  ? Text(marketText(context, 'Primary address', 'मुख्य पता'))
                  : TextButton(
                      onPressed: () async {
                        setState(
                          () =>
                              _addresses.insert(0, _addresses.removeAt(index)),
                        );
                        await _persist();
                      },
                      child: Text(
                        marketText(context, 'Make primary', 'मुख्य पता बनाएँ'),
                      ),
                    ),
              trailing: IconButton(
                onPressed: _addresses.length == 1
                    ? null
                    : () async {
                        setState(() => _addresses.removeAt(index));
                        await _persist();
                      },
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CustomerBookingHistoryScreen extends StatelessWidget {
  const CustomerBookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomerActivity(ActivityView.history);
  }
}

class CustomerPrivacy extends StatefulWidget {
  const CustomerPrivacy({super.key, this.account});
  final DemoAccount? account;
  @override
  State<CustomerPrivacy> createState() => _PrivacyState();
}

class _PrivacyState extends State<CustomerPrivacy> {
  bool busy = false;
  @override
  Widget build(BuildContext c) {
    final a = widget.account;
    String t(String en, String hi) => marketText(c, en, hi);
    final enabled =
        a != null && DemoProfileStore.details(a).notificationsEnabled;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Privacy & preferences', 'गोपनीयता और प्राथमिकताएँ')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(t('Contact consent', 'संपर्क की सहमति')),
            subtitle: Text(
              t(
                'Each request has its own contact choices. Only the matched professional sees your permitted channels.',
                'हर ज़रूरत की संपर्क पसंद अलग है। केवल चुना गया पेशेवर अनुमत माध्यम देख सकता है।',
              ),
            ),
          ),
          SwitchListTile(
            value: enabled,
            title: Text(t('Show service notifications', 'सेवा सूचनाएँ दिखाएँ')),
            subtitle: Text(
              t(
                'Your job timeline stays available in My Requests.',
                'मेरी ज़रूरतों में प्रगति हमेशा उपलब्ध रहेगी।',
              ),
            ),
            onChanged: a == null || busy
                ? null
                : (v) async {
                    setState(() => busy = true);
                    try {
                      await DemoProfileStore.savePersisted(
                        a,
                        displayName: a.displayName,
                        email: a.email,
                        details: DemoProfileDetails.fromJson({
                          'notificationsEnabled': v,
                        }, fallback: DemoProfileStore.details(a)),
                      );
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  },
          ),
          Text(
            t(
              'Demo records stay on this device. Use fictional information.',
              'डेमो रिकॉर्ड इस डिवाइस पर रहते हैं। काल्पनिक जानकारी उपयोग करें।',
            ),
          ),
        ],
      ),
    );
  }
}
