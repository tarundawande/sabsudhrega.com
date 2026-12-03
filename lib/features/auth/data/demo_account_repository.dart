import 'package:flutter/foundation.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';

class DemoAccountRepository {
  DemoAccountRepository._();

  static const List<DemoAccount> accounts = <DemoAccount>[
    DemoAccount(
      id: 'demo_customer',
      accountType: AccountType.individualCustomer,
      mobileNumber: '+919090909090',
      email: 'demo@gmail.com',
      displayName: 'Demo Customer',
    ),
    DemoAccount(
      id: 'demo_technician',
      accountType: AccountType.individualTechnician,
      mobileNumber: '+919090909091',
      email: 'demo1@gmail.com',
      displayName: 'Demo Technician',
    ),
    DemoAccount(
      id: 'demo_business',
      accountType: AccountType.serviceProviderCompany,
      mobileNumber: '+919090909092',
      email: 'demo2@gmail.com',
      displayName: 'Demo Business',
    ),
    DemoAccount(
      id: 'demo_corporate',
      accountType: AccountType.corporateCustomerCompany,
      mobileNumber: '+919090909093',
      email: 'demo3@gmail.com',
      displayName: 'Demo Corporate',
    ),
  ];

  static bool get isDemoAuthEnabled => kDebugMode;

  static const String demoOtp = '123456';

  static bool verifyOtp(String otp) => isDemoAuthEnabled && otp == demoOtp;

  static String normalizeMobile(String mobileNumber) {
    final digits = mobileNumber.replaceAll(RegExp(r'\D'), '');
    if (mobileNumber.trim().startsWith('+')) {
      return '+$digits';
    }
    if (digits.length == 10) {
      return '+91$digits';
    }
    return '+$digits';
  }

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static DemoAccount? findByMobile(String mobileNumber) {
    final normalized = normalizeMobile(mobileNumber);
    for (final account in accounts) {
      if (account.mobileNumber == normalized) {
        return account;
      }
    }
    return null;
  }

  static DemoAccount? findByEmail(String email) {
    final normalized = normalizeEmail(email);
    for (final account in accounts) {
      if (account.email == normalized) {
        return account;
      }
    }
    return null;
  }

  static DemoAccount? findByIdentity(VerifiedIdentity identity) {
    switch (identity.type) {
      case AuthIdentityType.mobile:
        return findByMobile(identity.value);
      case AuthIdentityType.email:
      case AuthIdentityType.google:
        return findByEmail(identity.value);
    }
  }
}
