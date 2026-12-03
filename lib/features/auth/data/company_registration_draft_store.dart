import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/company_registration_data.dart';

class CompanyRegistrationDraftStore {
  const CompanyRegistrationDraftStore();

  static const String storageKey =
      'service_provider_company_registration_draft';

  Future<CompanyRegistrationDraft?> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(storageKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return CompanyRegistrationDraft(
        data: CompanyRegistrationData.fromJson(decoded),
        savedAt: DateTime.fromMillisecondsSinceEpoch(
          (decoded['savedAt'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save(CompanyRegistrationData data) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final payload = <String, dynamic>{
        ...data.toJson(),
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      };
      await preferences.setString(storageKey, jsonEncode(payload));
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(storageKey);
    } catch (_) {}
  }
}

class CompanyRegistrationDraft {
  const CompanyRegistrationDraft({required this.data, required this.savedAt});

  final CompanyRegistrationData data;
  final DateTime savedAt;
}
