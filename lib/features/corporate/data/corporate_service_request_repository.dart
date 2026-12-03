import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_service_request.dart';

class CorporateServiceRequestRepository {
  const CorporateServiceRequestRepository({
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  String get _requestsKey => 'corporate_demo_service_requests:$organizationId';
  String get _draftKey =>
      'corporate_demo_service_request_draft:$organizationId';

  Future<List<CorporateServiceRequest>> loadRequests() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_requestsKey);
    if (raw == null || raw.isEmpty) return <CorporateServiceRequest>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <CorporateServiceRequest>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CorporateServiceRequest.fromJson)
          .toList();
    } catch (_) {
      return <CorporateServiceRequest>[];
    }
  }

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_draftKey, jsonEncode(draft));
  }

  Future<Map<String, dynamic>?> loadDraft() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_draftKey);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {
      return null;
    }
  }

  Future<void> clearDraft() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_draftKey);
  }

  Future<CorporateServiceRequest> submit(
    CorporateServiceRequest request,
  ) async {
    final requests = await loadRequests();
    final updated = <CorporateServiceRequest>[request, ...requests];
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _requestsKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
    await clearDraft();
    return request;
  }

  Future<CorporateServiceRequest?> advanceStatus(String id) async {
    final requests = await loadRequests();
    final index = requests.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final current = requests[index];
    final next = switch (current.status) {
      CorporateServiceRequestStatus.submitted =>
        CorporateServiceRequestStatus.assigned,
      CorporateServiceRequestStatus.assigned =>
        CorporateServiceRequestStatus.scheduled,
      CorporateServiceRequestStatus.scheduled =>
        CorporateServiceRequestStatus.completed,
      CorporateServiceRequestStatus.completed => null,
    };
    if (next == null) return current;
    requests[index] = current.copyWith(status: next);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _requestsKey,
      jsonEncode(requests.map((item) => item.toJson()).toList()),
    );
    return requests[index];
  }
}
