import 'verified_identity.dart';

enum AuthIntent { customerAccess, providerRegistration }

abstract class IdentityVerifier {
  Future<VerifiedIdentity> verifyMobile(String mobileNumber);

  Future<VerifiedIdentity> verifyEmail(String emailAddress);

  Future<VerifiedIdentity> verifyGoogleEmail();
}

abstract class AccountRepository {
  /// Returns the existing account for a verified identity, if any.
  ///
  /// Account type must come from the linked account record, never from the
  /// login method or an unverified identity.
  Future<AccountLookupResult> findAccount(VerifiedIdentity identity);
}

abstract class ContactLinkRepository {
  /// Requests verification for an additional email before it can be linked.
  Future<void> requestEmailVerification(String emailAddress);

  /// Verifies and links an email only after explicit user confirmation.
  Future<void> verifyAndLinkEmail({
    required String emailAddress,
    required String otp,
  });

  /// Requests verification for an additional or replacement mobile number.
  Future<void> requestMobileVerification(String mobileNumber);

  /// Verifies and links a mobile number only after explicit user confirmation.
  Future<void> verifyAndLinkMobile({
    required String mobileNumber,
    required String otp,
  });

  /// Requests independent verification for an optional WhatsApp number.
  Future<void> requestWhatsAppVerification(String whatsAppNumber);

  /// Verifies and links a WhatsApp number only after explicit user confirmation.
  Future<void> verifyAndLinkWhatsApp({
    required String whatsAppNumber,
    required String otp,
  });
}

abstract class AuthRepository {
  Future<void> continueWithCredential(
    String value, {
    required AuthIntent intent,
  });

  Future<void> signInWithGoogle({required AuthIntent intent});

  Future<void> signInWithApple({required AuthIntent intent});

  Future<void> signInWithFacebook({required AuthIntent intent});
}
