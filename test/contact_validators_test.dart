import 'package:flutter_test/flutter_test.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import 'package:sabsudhrega_frontend/core/validation/contact_validators.dart';

void main() {
  group('EmailValidator', () {
    test('accepts valid emails', () {
      expect(EmailValidator.validate('user@example.com'), isNull);
      expect(EmailValidator.validate('a.b+c@sub.example.co.uk'), isNull);
    });
    test('rejects invalid emails', () {
      for (final e in [
        'abc',
        'abc@',
        '@gmail.com',
        'abc@gmail',
        'abc..def@gmail.com',
      ]) {
        expect(EmailValidator.validate(e), isNotNull, reason: e);
      }
    });
    test('trims surrounding whitespace', () {
      expect(EmailValidator.validate('  user@example.com  '), isNull);
    });
    test('empty required vs optional', () {
      expect(EmailValidator.validate(''), isNotNull);
      expect(EmailValidator.validate('', required: false), isNull);
    });
    test('normalize trims', () {
      expect(EmailValidator.normalize('  x@y.com  '), 'x@y.com');
    });
  });

  group('PhoneValidator', () {
    test('valid Indian mobile', () {
      expect(PhoneValidator.validate('9876543210', IsoCode.IN), isNull);
    });
    test('invalid Indian mobiles', () {
      expect(PhoneValidator.validate('1234567890', IsoCode.IN), isNotNull);
      expect(PhoneValidator.validate('987654321', IsoCode.IN), isNotNull);
      expect(PhoneValidator.validate('98765432100', IsoCode.IN), isNotNull);
    });
    test('valid US number', () {
      expect(PhoneValidator.validate('2125551234', IsoCode.US), isNull);
    });
    test('invalid country-number combo', () {
      expect(PhoneValidator.validate('9876543210', IsoCode.US), isNotNull);
    });
    test('optional empty', () {
      expect(PhoneValidator.validate('', IsoCode.IN, required: false), isNull);
      expect(
        PhoneValidator.validate('', IsoCode.IN, required: true),
        isNotNull,
      );
    });
    test('E.164 normalization', () {
      expect(PhoneValidator.toE164('9876543210', IsoCode.IN), '+919876543210');
      expect(PhoneValidator.toE164('1234567890', IsoCode.IN), isNull);
    });
    test('parsePasted international', () {
      final r = PhoneValidator.parsePasted('+91 98765 43210');
      expect(r, isNotNull);
      expect(r!.isoCode, IsoCode.IN);
      expect(r.nationalDigits, '9876543210');
    });
    test('mobileLengths India', () {
      expect(PhoneValidator.mobileLengths(IsoCode.IN), contains(10));
    });
  });
}
