import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('English and Hindi ARB catalogs stay structurally identical', () {
    final english = _load('lib/l10n/app_en.arb');
    final hindi = _load('lib/l10n/app_hi.arb');

    expect(hindi.keys.toSet(), equals(english.keys.toSet()));
    for (final key in english.keys) {
      expect(english[key], isNot(isEmpty), reason: 'English key: $key');
      expect(hindi[key], isNot(isEmpty), reason: 'Hindi key: $key');
    }
  });

  test('Company settings copy is present in both locales', () {
    final english = _load('lib/l10n/app_en.arb');
    final hindi = _load('lib/l10n/app_hi.arb');
    const keys = <String>[
      'companySettingsTitle',
      'companyWorkspaceTitle',
      'companyMarketplaceTitle',
      'companyPortfolioReviews',
      'companySupportComplaints',
      'companySecurityTitle',
    ];

    for (final key in keys) {
      expect(english[key], isA<String>());
      expect(hindi[key], isA<String>());
    }
  });
}
