import 'account_type.dart';

enum AuthIdentityType { mobile, email, google }

class VerifiedIdentity {
  const VerifiedIdentity({required this.type, required this.value});

  final AuthIdentityType type;
  final String value;
}

class AccountLookupResult {
  const AccountLookupResult({
    required this.isNewUser,
    this.account,
    this.accountType,
    this.accountId,
  });

  final bool isNewUser;
  final LinkedAccount? account;
  final AccountType? accountType;
  final String? accountId;

  AccountType? get resolvedAccountType => account?.accountType ?? accountType;
}

enum ContactType { mobile, email, whatsapp }

class AccountIdentity {
  const AccountIdentity({
    required this.type,
    required this.value,
    this.isVerified = false,
    this.isPrimary = false,
  });

  final ContactType type;
  final String value;
  final bool isVerified;
  final bool isPrimary;
}

class LinkedAccount {
  const LinkedAccount({
    required this.id,
    required this.accountType,
    this.primaryMobile,
    this.primaryEmail,
    this.whatsappNumber,
  });

  final String id;
  final AccountType accountType;
  final AccountIdentity? primaryMobile;
  final AccountIdentity? primaryEmail;
  final AccountIdentity? whatsappNumber;
}
