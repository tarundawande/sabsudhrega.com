import 'package:sabsudhrega_frontend/features/auth/domain/account_type.dart';

class DemoAccount {
  const DemoAccount({
    required this.id,
    required this.accountType,
    required this.mobileNumber,
    required this.email,
    required this.displayName,
  });

  final String id;
  final AccountType accountType;
  final String mobileNumber;
  final String email;
  final String displayName;
}
