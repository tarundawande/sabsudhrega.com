import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/corporate_customer_registration_data.dart';

class CorporateCustomerRegistrationDraftStore {
  const CorporateCustomerRegistrationDraftStore({this.organizationScope});

  static const String storageKey = 'corporate_customer_registration_draft';
  final String? organizationScope;

  String get _scopedStorageKey =>
      organizationScope == null || organizationScope!.trim().isEmpty
      ? storageKey
      : '$storageKey:${organizationScope!.trim().toLowerCase()}';

  Future<CorporateCustomerRegistrationDraft?> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_scopedStorageKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return CorporateCustomerRegistrationDraft(
        data: CorporateCustomerRegistrationData.fromJson(decoded),
        savedAt: DateTime.fromMillisecondsSinceEpoch(
          (decoded['savedAt'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save(CorporateCustomerRegistrationData data) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final payload = <String, dynamic>{
        ...data.toJson(),
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      };
      await preferences.setString(_scopedStorageKey, jsonEncode(payload));
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_scopedStorageKey);
    } catch (_) {}
  }
}

class CorporateCustomerRegistrationDraft {
  const CorporateCustomerRegistrationDraft({
    required this.data,
    required this.savedAt,
  });

  final CorporateCustomerRegistrationData data;
  final DateTime savedAt;
}
