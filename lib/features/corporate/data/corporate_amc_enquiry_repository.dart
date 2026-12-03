import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_amc_enquiry.dart';

class CorporateAmcEnquiryRepository {
  const CorporateAmcEnquiryRepository({this.organizationId = 'demo_corporate'});

  final String organizationId;

  String get _enquiriesKey => 'corporate_demo_amc_enquiries:$organizationId';
  String get _draftKey => 'corporate_demo_amc_enquiry_draft:$organizationId';

  Future<List<CorporateAmcEnquiry>> loadEnquiries() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_enquiriesKey);
    if (raw == null || raw.isEmpty) return <CorporateAmcEnquiry>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <CorporateAmcEnquiry>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CorporateAmcEnquiry.fromJson)
          .toList();
    } catch (_) {
      return <CorporateAmcEnquiry>[];
    }
  }

  Future<CorporateAmcEnquiry?> loadDraft(String providerId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_draftKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final draft = CorporateAmcEnquiry.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return draft.providerId == providerId ? draft : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDraft(CorporateAmcEnquiry draft) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_draftKey, jsonEncode(draft.toJson()));
  }

  Future<void> clearDraft() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_draftKey);
  }

  Future<CorporateAmcEnquiry> submit(CorporateAmcEnquiry enquiry) async {
    final now = DateTime.now();
    final submitted = enquiry.copyWith(
      status: CorporateAmcEnquiryStatus.submitted,
      updatedAt: now,
    );
    final enquiries = await loadEnquiries();
    await _writeEnquiries(<CorporateAmcEnquiry>[submitted, ...enquiries]);
    await clearDraft();
    return submitted;
  }

  Future<CorporateAmcEnquiry?> updateStatus(
    String id,
    CorporateAmcEnquiryStatus status,
  ) async {
    final enquiries = await loadEnquiries();
    final index = enquiries.indexWhere((enquiry) => enquiry.id == id);
    if (index == -1) return null;
    final updated = enquiries[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    enquiries[index] = updated;
    await _writeEnquiries(enquiries);
    return updated;
  }

  Future<void> _writeEnquiries(List<CorporateAmcEnquiry> enquiries) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _enquiriesKey,
      jsonEncode(enquiries.map((enquiry) => enquiry.toJson()).toList()),
    );
  }
}
