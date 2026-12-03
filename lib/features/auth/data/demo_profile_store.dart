import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';

/// In-memory profile edits for the frontend-only demo.
class DemoProfileStore {
  DemoProfileStore._();

  static final Map<String, DemoAccount> _profiles = <String, DemoAccount>{};
  static final Map<String, DemoProfileDetails> _details =
      <String, DemoProfileDetails>{};

  static String _key(String accountId) => 'demo_profile_$accountId';

  static DemoAccount current(DemoAccount account) {
    return _profiles[account.id] ?? account;
  }

  static DemoAccount save(
    DemoAccount account, {
    required String displayName,
    required String email,
    DemoProfileDetails? details,
  }) {
    final updated = DemoAccount(
      id: account.id,
      accountType: account.accountType,
      mobileNumber: account.mobileNumber,
      email: email.trim().toLowerCase(),
      displayName: displayName.trim(),
    );
    _profiles[account.id] = updated;
    if (details != null) _details[account.id] = details;
    return updated;
  }

  static DemoProfileDetails details(DemoAccount account) {
    return _details[account.id] ?? DemoProfileDetails.forAccount(account);
  }

  static Future<DemoAccount> load(DemoAccount account) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key(account.id));
    if (raw == null || raw.isEmpty) return current(account);
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final updated = DemoAccount(
        id: account.id,
        accountType: account.accountType,
        mobileNumber: account.mobileNumber,
        email: json['email'] as String? ?? account.email,
        displayName: json['displayName'] as String? ?? account.displayName,
      );
      _profiles[account.id] = updated;
      _details[account.id] = DemoProfileDetails.fromJson(
        json['details'] is Map<String, dynamic>
            ? json['details'] as Map<String, dynamic>
            : const <String, dynamic>{},
        fallback: DemoProfileDetails.forAccount(account),
      );
      return updated;
    } catch (_) {
      return current(account);
    }
  }

  static Future<void> _persist(DemoAccount account) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key(account.id),
      jsonEncode(<String, dynamic>{
        'displayName': account.displayName,
        'email': account.email,
        'details': details(account).toJson(),
      }),
    );
  }

  static Future<DemoAccount> savePersisted(
    DemoAccount account, {
    required String displayName,
    required String email,
    required DemoProfileDetails details,
  }) async {
    final updated = save(
      account,
      displayName: displayName,
      email: email,
      details: details,
    );
    await _persist(updated);
    return updated;
  }

  static void clear() {
    _profiles.clear();
    _details.clear();
  }
}

class DemoProfileDetails {
  const DemoProfileDetails({
    this.address = '',
    this.city = '',
    this.serviceCategory = '',
    this.serviceAreas = '',
    this.experience = '',
    this.businessType = '',
    this.website = '',
    this.industry = '',
    this.authorizedContact = '',
    this.addresses = const <String>[],
    this.serviceAreaList = const <String>[],
    this.portfolioItems = const <String>[],
    this.documents = const <String>[],
    this.notificationsEnabled = true,
    this.emailNotifications = true,
    this.pushNotifications = true,
  });

  final String address;
  final String city;
  final String serviceCategory;
  final String serviceAreas;
  final String experience;
  final String businessType;
  final String website;
  final String industry;
  final String authorizedContact;
  final List<String> addresses;
  final List<String> serviceAreaList;
  final List<String> portfolioItems;
  final List<String> documents;
  final bool notificationsEnabled;
  final bool emailNotifications;
  final bool pushNotifications;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'address': address,
    'city': city,
    'serviceCategory': serviceCategory,
    'serviceAreas': serviceAreas,
    'experience': experience,
    'businessType': businessType,
    'website': website,
    'industry': industry,
    'authorizedContact': authorizedContact,
    'addresses': addresses,
    'serviceAreaList': serviceAreaList,
    'portfolioItems': portfolioItems,
    'documents': documents,
    'notificationsEnabled': notificationsEnabled,
    'emailNotifications': emailNotifications,
    'pushNotifications': pushNotifications,
  };

  factory DemoProfileDetails.fromJson(
    Map<String, dynamic> json, {
    required DemoProfileDetails fallback,
  }) {
    List<String> list(String key, List<String> defaultValue) =>
        (json[key] as List?)?.whereType<String>().toList() ?? defaultValue;
    return DemoProfileDetails(
      address: json['address'] as String? ?? fallback.address,
      city: json['city'] as String? ?? fallback.city,
      serviceCategory:
          json['serviceCategory'] as String? ?? fallback.serviceCategory,
      serviceAreas: json['serviceAreas'] as String? ?? fallback.serviceAreas,
      experience: json['experience'] as String? ?? fallback.experience,
      businessType: json['businessType'] as String? ?? fallback.businessType,
      website: json['website'] as String? ?? fallback.website,
      industry: json['industry'] as String? ?? fallback.industry,
      authorizedContact:
          json['authorizedContact'] as String? ?? fallback.authorizedContact,
      addresses: list('addresses', fallback.addresses),
      serviceAreaList: list('serviceAreaList', fallback.serviceAreaList),
      portfolioItems: list('portfolioItems', fallback.portfolioItems),
      documents: list('documents', fallback.documents),
      notificationsEnabled:
          json['notificationsEnabled'] as bool? ??
          fallback.notificationsEnabled,
      emailNotifications:
          json['emailNotifications'] as bool? ?? fallback.emailNotifications,
      pushNotifications:
          json['pushNotifications'] as bool? ?? fallback.pushNotifications,
    );
  }

  factory DemoProfileDetails.forAccount(DemoAccount account) {
    return switch (account.accountType) {
      AccountType.individualCustomer => const DemoProfileDetails(),
      AccountType.individualTechnician => const DemoProfileDetails(
        serviceCategory: 'Air conditioning',
        serviceAreas: 'Pune, Maharashtra',
      ),
      AccountType.serviceProviderCompany => const DemoProfileDetails(
        businessType: 'Private limited',
        website: 'https://demo.example.com',
      ),
      AccountType.corporateCustomerCompany => const DemoProfileDetails(
        industry: 'Manufacturing',
        authorizedContact: 'Facility Manager',
      ),
    };
  }
}
