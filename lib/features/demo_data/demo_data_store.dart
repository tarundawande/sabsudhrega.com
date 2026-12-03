import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'demo_data_generator.dart';
import 'demo_data_models.dart';

class DemoDataStore {
  const DemoDataStore._();

  static const _key = 'sabsudhrega_central_demo_data_v1';
  static DemoDataSnapshot? _memory;

  /// Returns the deterministic seed immediately for widgets and tests. Persistence
  /// is handled by [initialize] without making the first frame depend on a
  /// platform SharedPreferences channel.
  static DemoDataSnapshot get snapshot {
    return _memory ??= DemoDataGenerator.generate();
  }

  static Future<DemoDataSnapshot> initialize() async {
    if (_memory != null) return _memory!;
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded != null && encoded.isNotEmpty) {
      try {
        final stored = DemoDataSnapshot.fromJson(
          jsonDecode(encoded) as Map<String, dynamic>,
        );
        if (stored.version == DemoDataGenerator.version &&
            _hasExpectedCounts(stored)) {
          _memory = stored;
          return stored;
        }
      } on Object {
        // A corrupted demo seed is replaced, without touching other app data.
      }
    }
    final generated = snapshot;
    await preferences.setString(_key, jsonEncode(generated.toJson()));
    _memory = generated;
    return generated;
  }

  static Future<DemoDataSnapshot> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
    _memory = null;
    return initialize();
  }

  static bool _hasExpectedCounts(DemoDataSnapshot data) {
    final counts = data.counts;
    return counts['customers'] == 100 &&
        counts['technicians'] == 150 &&
        counts['companies'] == 60 &&
        counts['corporates'] == 30 &&
        counts['categories'] == 40 &&
        counts['services'] == 300 &&
        counts['work'] == 500 &&
        counts['requests'] == 250 &&
        counts['amcContracts'] == 100 &&
        counts['reviews'] == 600 &&
        counts['chats'] == 100 &&
        counts['invoices'] == 150;
  }
}
