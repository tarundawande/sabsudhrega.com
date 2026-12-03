import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo_account_repository.dart';
import '../domain/demo_account.dart';
import '../domain/account_type.dart';
import '../domain/verified_identity.dart';
import '../domain/customer_registration_data.dart';
import '../domain/technician_registration_data.dart';
import '../domain/company_registration_data.dart';
import '../domain/corporate_customer_registration_data.dart';
import 'demo_profile_store.dart';

class DemoSessionStore {
  DemoSessionStore._();

  static const _key = 'sabsudhrega_demo_session';
  static const _buyers = 'local_customer_accounts_v1';
  static const _technicians = 'local_technician_accounts_v1';
  static const _companies = 'local_company_accounts_v1';
  static const _corporates = 'local_corporate_accounts_v1';
  static List<DemoAccount> _registered(SharedPreferences p) => [
    for (final m in jsonDecode(p.getString(_buyers) ?? '[]'))
      DemoAccount(
        id: m['id'],
        accountType: AccountType.individualCustomer,
        mobileNumber: m['mobile'],
        email: m['email'],
        displayName: m['name'],
      ),
  ];

  static List<DemoAccount> _registeredTechnicians(SharedPreferences p) => [
    for (final m in jsonDecode(p.getString(_technicians) ?? '[]'))
      DemoAccount(
        id: m['id'],
        accountType: AccountType.individualTechnician,
        mobileNumber: m['mobile'] ?? '',
        email: m['email'] ?? '',
        displayName: m['name'],
      ),
  ];
  static List<DemoAccount> _registeredCompanies(SharedPreferences p) => [
    for (final m in jsonDecode(p.getString(_companies) ?? '[]'))
      DemoAccount(
        id: m['id'],
        accountType: AccountType.serviceProviderCompany,
        mobileNumber: m['mobile'] ?? '',
        email: m['email'] ?? '',
        displayName: m['name'],
      ),
  ];
  static List<DemoAccount> _registeredCorporates(SharedPreferences p) => [
    for (final m in jsonDecode(p.getString(_corporates) ?? '[]'))
      DemoAccount(
        id: m['id'],
        accountType: AccountType.corporateCustomerCompany,
        mobileNumber: m['mobile'] ?? '',
        email: m['email'] ?? '',
        displayName: m['name'],
      ),
  ];
  static Future<DemoAccount?> lookup(VerifiedIdentity identity) async {
    if (!kDebugMode) return null;
    final fixed = DemoAccountRepository.findByIdentity(identity);
    if (fixed != null) return fixed;
    final mobile = identity.type == AuthIdentityType.mobile;
    final value = mobile
        ? DemoAccountRepository.normalizeMobile(identity.value)
        : DemoAccountRepository.normalizeEmail(identity.value);
    final preferences = await SharedPreferences.getInstance();
    return [
      ..._registered(preferences),
      ..._registeredTechnicians(preferences),
      ..._registeredCompanies(preferences),
      ..._registeredCorporates(preferences),
    ].where((a) => (mobile ? a.mobileNumber : a.email) == value).firstOrNull;
  }

  static Future<DemoAccount> registerBuyer(CustomerRegistrationData d) async {
    if (!kDebugMode ||
        d.fullName.trim().length < 2 ||
        d.savedAddresses.isEmpty ||
        ((d.verifiedMobile ?? '').isEmpty && (d.verifiedEmail ?? '').isEmpty)) {
      throw ArgumentError('Invalid local registration');
    }
    final p = await SharedPreferences.getInstance();
    final rows = _registered(p);
    final mobile = d.verifiedMobile == null
        ? ''
        : DemoAccountRepository.normalizeMobile(d.verifiedMobile!);
    final email = (d.verifiedEmail ?? '').trim().toLowerCase();
    if ([...DemoAccountRepository.accounts, ...rows].any(
      (a) =>
          mobile.isNotEmpty && a.mobileNumber == mobile ||
          email.isNotEmpty && a.email == email,
    )) {
      throw StateError('Already registered');
    }
    final a = DemoAccount(
      id: 'local-buyer-${DateTime.now().microsecondsSinceEpoch}',
      accountType: AccountType.individualCustomer,
      mobileNumber: mobile,
      email: email,
      displayName: d.fullName.trim(),
    );
    final addresses = [
      for (final address in [
        ...d.savedAddresses.where((a) => a.isDefault),
        ...d.savedAddresses.where((a) => !a.isDefault),
      ])
        '${address.streetLine}, ${address.display}',
    ];
    await DemoProfileStore.savePersisted(
      a,
      displayName: a.displayName,
      email: email,
      details: DemoProfileDetails(
        address: addresses.first,
        addresses: addresses,
        city: d.currentServiceLocation?.city ?? d.savedAddresses.first.city,
      ),
    );
    if (!await p.setString(
      _buyers,
      jsonEncode([
        for (final x in [...rows, a])
          {
            'id': x.id,
            'mobile': x.mobileNumber,
            'email': x.email,
            'name': x.displayName,
          },
      ]),
    )) {
      throw StateError('Storage unavailable');
    }
    await save(a);
    return a;
  }

  static Future<DemoAccount> registerTechnician({
    required String accountId,
    required TechnicianRegistrationData data,
  }) async {
    if (!kDebugMode || data.fullName.trim().length < 2) {
      throw ArgumentError('Invalid local registration');
    }
    final preferences = await SharedPreferences.getInstance();
    final rows = _registeredTechnicians(preferences);
    final existing = rows
        .where((account) => account.id == accountId)
        .firstOrNull;
    if (existing != null) {
      await save(existing);
      return existing;
    }
    final account = DemoAccount(
      id: accountId,
      accountType: AccountType.individualTechnician,
      mobileNumber: (data.verifiedMobile ?? '').trim(),
      email: (data.verifiedEmail ?? '').trim().toLowerCase(),
      displayName: data.fullName.trim(),
    );
    final stored = await preferences.setString(
      _technicians,
      jsonEncode([
        for (final item in [...rows, account])
          {
            'id': item.id,
            'mobile': item.mobileNumber,
            'email': item.email,
            'name': item.displayName,
          },
      ]),
    );
    if (!stored) throw StateError('Storage unavailable');
    await save(account);
    return account;
  }

  static Future<DemoAccount> registerCompany({
    required String accountId,
    required CompanyRegistrationData data,
  }) async {
    if (!kDebugMode || data.company.registeredName.trim().length < 2) {
      throw ArgumentError('Invalid local registration');
    }
    final preferences = await SharedPreferences.getInstance();
    final rows = _registeredCompanies(preferences);
    final existing = rows
        .where((account) => account.id == accountId)
        .firstOrNull;
    final account =
        existing ??
        DemoAccount(
          id: accountId,
          accountType: AccountType.serviceProviderCompany,
          mobileNumber: (data.authorizedPerson.verifiedMobile ?? '').trim(),
          email: (data.authorizedPerson.verifiedEmail ?? '')
              .trim()
              .toLowerCase(),
          displayName:
              (data.company.displayName.trim().isEmpty
                      ? data.company.registeredName
                      : data.company.displayName)
                  .trim(),
        );
    await DemoProfileStore.savePersisted(
      account,
      displayName: account.displayName,
      email: account.email,
      details: DemoProfileDetails(
        address:
            data.branches
                .where((branch) => branch.isPrimary)
                .firstOrNull
                ?.address
                ?.fullAddress ??
            '',
        city:
            data.branches
                .where((branch) => branch.isPrimary)
                .firstOrNull
                ?.address
                ?.city ??
            '',
        serviceCategory: data.selectedCategoryIds.join(', '),
        serviceAreas: data.coverageAreas.map((area) => area.display).join('; '),
        businessType: data.company.businessType.name,
        website: data.company.website,
        authorizedContact: data.authorizedPerson.fullName,
        addresses: [
          for (final branch in data.branches)
            if (branch.address != null) branch.address!.fullAddress,
        ],
        serviceAreaList: [for (final area in data.coverageAreas) area.display],
        documents: [
          for (final document in data.kyc.documents) document.fileName,
        ],
      ),
    );
    if (existing == null) {
      final stored = await preferences.setString(
        _companies,
        jsonEncode([
          for (final item in [...rows, account])
            {
              'id': item.id,
              'mobile': item.mobileNumber,
              'email': item.email,
              'name': item.displayName,
            },
        ]),
      );
      if (!stored) throw StateError('Storage unavailable');
    }
    await save(account);
    return account;
  }

  static Future<DemoAccount> registerCorporate({
    required String accountId,
    required CorporateCustomerRegistrationData data,
  }) async {
    if (!kDebugMode || data.company.registeredName.trim().length < 2) {
      throw ArgumentError('Invalid local registration');
    }
    final preferences = await SharedPreferences.getInstance();
    final rows = _registeredCorporates(preferences);
    final existing = rows
        .where((account) => account.id == accountId)
        .firstOrNull;
    final account =
        existing ??
        DemoAccount(
          id: accountId,
          accountType: AccountType.corporateCustomerCompany,
          mobileNumber: data.authorizedPerson.verifiedMobile ?? '',
          email: (data.authorizedPerson.verifiedEmail ?? '')
              .trim()
              .toLowerCase(),
          displayName: data.company.displayName.trim().isEmpty
              ? data.company.registeredName.trim()
              : data.company.displayName.trim(),
        );
    await preferences.setString(
      _corporates,
      jsonEncode([
        for (final item in [
          ...rows.where((item) => item.id != accountId),
          account,
        ])
          {
            'id': item.id,
            'mobile': item.mobileNumber,
            'email': item.email,
            'name': item.displayName,
          },
      ]),
    );
    await save(account);
    return account;
  }

  static Future<void> save(DemoAccount account) async {
    if (!kDebugMode) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _key,
        jsonEncode(<String, String>{
          'accountId': account.id,
          'identity': account.mobileNumber,
        }),
      );
    } on Object {
      // Demo auth must remain usable in widget tests without a platform store.
    }
  }

  static Future<DemoAccount?> load() async {
    if (!kDebugMode) return null;
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final accountId = (jsonDecode(raw) as Map<String, dynamic>)['accountId'];
      if (accountId is! String) return null;
      for (final account in [
        ...DemoAccountRepository.accounts,
        ..._registered(preferences),
        ..._registeredTechnicians(preferences),
        ..._registeredCompanies(preferences),
        ..._registeredCorporates(preferences),
      ]) {
        if (account.id == accountId) return account;
      }
    } on Object {
      return null;
    }
    return null;
  }

  static Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_key);
    } on Object {
      // Logout remains a local navigation action when storage is unavailable.
    }
  }
}
