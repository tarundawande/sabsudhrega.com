import 'package:phone_numbers_parser/phone_numbers_parser.dart';
// ignore: implementation_imports
import 'package:phone_numbers_parser/src/metadata/metadata_finder.dart';

import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

/// Reusable email validator used by every screen.
class EmailValidator {
  static final RegExp _structure = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  /// Returns an error message when [value] is invalid, otherwise `null`.
  static String? validate(
    String? value, {
    bool required = true,
    AppLocalizations? l10n,
  }) {
    final email = (value ?? '').trim();
    if (email.isEmpty) {
      if (!required) return null;
      return l10n?.emailRequiredError ?? 'Email is required.';
    }
    if (!_structure.hasMatch(email)) {
      return l10n?.emailInvalidError ?? 'Enter a valid email address.';
    }
    final parts = email.split('@');
    final local = parts[0];
    final domain = parts[1];
    if (local.startsWith('.') || local.endsWith('.') || local.contains('..')) {
      return l10n?.emailInvalidError ?? 'Enter a valid email address.';
    }
    if (domain.startsWith('.') ||
        domain.endsWith('.') ||
        domain.contains('..')) {
      return l10n?.emailInvalidError ?? 'Enter a valid email address.';
    }
    if (email.contains(' ') || email.contains('\t') || email.contains('\n')) {
      return l10n?.emailInvalidError ?? 'Enter a valid email address.';
    }
    return null;
  }

  /// Normalizes an email by trimming surrounding whitespace only.
  static String normalize(String value) => value.trim();
}

/// Reusable phone-number validator backed by `phone_numbers_parser` country
/// metadata. No country-specific lengths are hardcoded.
class PhoneValidator {
  /// Returns an error message when [nationalNumber] is invalid for [isoCode].
  static String? validate(
    String nationalNumber,
    IsoCode isoCode, {
    bool required = true,
    AppLocalizations? l10n,
  }) {
    final digits = nationalNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      if (!required) return null;
      return l10n?.mobileRequiredError ?? 'Mobile number is required.';
    }
    try {
      final phone = PhoneNumber(isoCode: isoCode, nsn: digits);
      if (!phone.isValid(type: PhoneNumberType.mobile)) {
        return l10n?.mobileInvalidError ?? 'Enter a valid mobile number.';
      }
    } catch (_) {
      return l10n?.mobileInvalidError ?? 'Enter a valid mobile number.';
    }
    return null;
  }

  /// Possible mobile number lengths for [isoCode] according to metadata.
  static List<int> mobileLengths(IsoCode isoCode) {
    try {
      final lengths = MetadataFinder.findMetadataLengthForIsoCode(isoCode);
      if (lengths.mobile.isNotEmpty) return lengths.mobile;
      return lengths.general;
    } catch (_) {
      return const <int>[];
    }
  }

  /// Normalizes a valid number into E.164. Returns `null` when invalid.
  static String? toE164(String nationalNumber, IsoCode isoCode) {
    final digits = nationalNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    try {
      final phone = PhoneNumber(isoCode: isoCode, nsn: digits);
      if (!phone.isValid(type: PhoneNumberType.mobile)) return null;
      return phone.international;
    } catch (_) {
      return null;
    }
  }

  /// Best-effort parse of a pasted (possibly international) number into an
  /// iso code + national digits. Returns `null` when it cannot be parsed.
  static ({IsoCode isoCode, String nationalDigits})? parsePasted(String raw) {
    try {
      final phone = PhoneNumber.parse(raw.trim());
      return (isoCode: phone.isoCode, nationalDigits: phone.nsn);
    } catch (_) {
      return null;
    }
  }
}

/// A simple result object for contact validation.
class ContactValidationResult {
  const ContactValidationResult({this.error, this.normalized});

  final String? error;
  final String? normalized;

  bool get isValid => error == null;
}
