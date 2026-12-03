import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/technician_registration_data.dart';

/// Persists an unfinished Individual Technician registration so the user can
/// leave the wizard ("Continue Later") and resume it later.
///
/// Uses [SharedPreferences], the same storage the app already uses for the
/// selected language, so no new architecture is introduced. Only text data
/// is stored — photos and KYC documents stay in memory for the session.
class TechnicianRegistrationDraftStore {
  const TechnicianRegistrationDraftStore();

  static const String storageKey = 'individual_technician_registration_draft';

  Future<TechnicianRegistrationDraft?> load() async {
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
      return TechnicianRegistrationDraft(
        data: TechnicianRegistrationData.fromJson(decoded),
        savedAt: DateTime.fromMillisecondsSinceEpoch(
          (decoded['savedAt'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (_) {
      // A corrupt or unavailable draft must never block registration.
      return null;
    }
  }

  Future<void> save(TechnicianRegistrationData data) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final payload = <String, dynamic>{
        ...data.toJson(),
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      };
      await preferences.setString(storageKey, jsonEncode(payload));
    } catch (_) {
      // Draft saving is best-effort; the form itself stays in memory.
    }
  }

  Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(storageKey);
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}

/// A saved draft together with when it was written.
class TechnicianRegistrationDraft {
  const TechnicianRegistrationDraft({
    required this.data,
    required this.savedAt,
  });

  final TechnicianRegistrationData data;
  final DateTime savedAt;
}
