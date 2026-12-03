import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/company_workspace_models.dart';

class CompanyWorkspaceRepository {
  CompanyWorkspaceRepository({this.companyId = 'demo_business'});

  static const storagePrefix = 'sabsudhrega_company_workspace_v1:';
  final String companyId;
  CompanyWorkspaceSnapshot? _memory;

  String get _key => '$storagePrefix$companyId';

  Future<CompanyWorkspaceSnapshot> load() async {
    if (_memory != null) return _memory!;
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final snapshot = CompanyWorkspaceSnapshot.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map),
        );
        if (snapshot.version == 1 &&
            snapshot.items.every((item) => item.companyId == companyId)) {
          _memory = snapshot;
          return snapshot;
        }
      } on Object {
        // Invalid local demo data is replaced with a deterministic seed.
      }
    }
    final seeded = CompanyWorkspaceSnapshot(version: 1, items: _seed());
    await _save(seeded);
    return seeded;
  }

  Future<CompanyWorkspaceItem> add({
    required CompanyWorkspaceKind kind,
    required String title,
    required String subtitle,
    required String detail,
    String status = 'Draft',
    String branch = 'Head Office',
    double amount = 0,
  }) async {
    final snapshot = await load();
    final item = CompanyWorkspaceItem(
      id: '${kind.name}-${DateTime.now().microsecondsSinceEpoch}',
      companyId: companyId,
      kind: kind,
      title: title,
      subtitle: subtitle,
      status: status,
      detail: detail,
      branch: branch,
      amount: amount,
    );
    await _save(
      CompanyWorkspaceSnapshot(version: 1, items: [...snapshot.items, item]),
    );
    return item;
  }

  Future<CompanyWorkspaceItem> updateStatus(
    String id,
    String status, {
    String? detail,
  }) async {
    final snapshot = await load();
    final current = snapshot.items.firstWhere((item) => item.id == id);
    final updated = current.copyWith(status: status, detail: detail);
    await _save(
      CompanyWorkspaceSnapshot(
        version: 1,
        items: snapshot.items
            .map((item) => item.id == id ? updated : item)
            .toList(),
      ),
    );
    return updated;
  }

  Future<CompanyWorkspaceItem> toggleActive(String id) async {
    final snapshot = await load();
    final current = snapshot.items.firstWhere((item) => item.id == id);
    final updated = current.copyWith(active: !current.active);
    await _save(
      CompanyWorkspaceSnapshot(
        version: 1,
        items: snapshot.items
            .map((item) => item.id == id ? updated : item)
            .toList(),
      ),
    );
    return updated;
  }

  bool can(String role, String action) {
    const permissions = <String, Set<String>>{
      'companyOwner': {'manage', 'finance', 'dispatch', 'approve', 'settings'},
      'companyAdmin': {'manage', 'finance', 'dispatch', 'approve', 'settings'},
      'serviceManager': {'manage', 'dispatch', 'approve'},
      'branchManager': {'manage', 'dispatch'},
      'supervisor': {'dispatch', 'approve'},
      'supportStaff': {'manage'},
      'technician': {'progress'},
    };
    return permissions[role]?.contains(action) ?? false;
  }

  Future<void> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
    _memory = null;
    await load();
  }

  Future<void> _save(CompanyWorkspaceSnapshot snapshot) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, snapshot.encode());
    _memory = snapshot;
  }

  List<CompanyWorkspaceItem> _seed() => [
    _item(
      'lead-1001',
      CompanyWorkspaceKind.lead,
      'Northstar Manufacturing',
      'AMC preventive maintenance request',
      'Consent: email and chat',
      'New',
      'MIDC Bhosari',
    ),
    _item(
      'lead-1002',
      CompanyWorkspaceKind.lead,
      'BluePeak Retail',
      'Electrical panel inspection',
      'Consent: chat only',
      'Quoted',
      'Baner Branch',
    ),
    _item(
      'customer-1001',
      CompanyWorkspaceKind.customer,
      'Northstar Manufacturing',
      'Business customer · 3 active assets',
      'Last service 18 Nov 2026',
      'Active',
      'MIDC Bhosari',
    ),
    _item(
      'subscription-1001',
      CompanyWorkspaceKind.subscription,
      'Professional Marketplace Plan',
      'Eligibility: verified company and active coverage',
      'Renews 31 Dec 2026 · price not configured',
      'Active',
      'All branches',
    ),
    _item(
      'branch-1001',
      CompanyWorkspaceKind.branch,
      'Kothrud Head Office',
      'Primary branch · Pune West',
      '9 active employees',
      'Active',
      'Kothrud',
    ),
    _item(
      'branch-1002',
      CompanyWorkspaceKind.branch,
      'Baner Service Branch',
      'Service dispatch branch · Pune',
      '3 active employees',
      'Active',
      'Baner',
    ),
    _item(
      'service-1001',
      CompanyWorkspaceKind.service,
      'AC Repair and Maintenance',
      'Quote required after inspection',
      'Coverage: Pune West, Pune Central',
      'Published',
      'All branches',
    ),
    _item(
      'service-1002',
      CompanyWorkspaceKind.service,
      'Electrical Panel Inspection',
      'Quote required after inspection',
      'Availability: Mon-Sat · capacity managed',
      'Published',
      'Baner Branch',
    ),
    _item(
      'portfolio-1001',
      CompanyWorkspaceKind.portfolio,
      'MIDC HVAC Retrofit',
      'Completed project · 2026',
      'Images and credentials require review before publishing',
      'Published',
      'Kothrud',
    ),
    _item(
      'quote-1001',
      CompanyWorkspaceKind.quote,
      'Quote · Northstar Manufacturing',
      'AMC preventive maintenance',
      'Version 2 · awaiting customer response',
      'Sent',
      'Kothrud',
    ),
    _item(
      'invoice-1001',
      CompanyWorkspaceKind.invoice,
      'INV-DEMO-1001',
      'Northstar Manufacturing · GST invoice',
      'GST calculated locally · payment separate',
      'Pending payment',
      'Kothrud',
      18500,
    ),
    _item(
      'expense-1001',
      CompanyWorkspaceKind.expense,
      'Technician travel expense',
      'Rahul Sharma · 25 Nov 2026',
      'Receipt reference retained locally',
      'Submitted',
      'Kothrud',
      640,
    ),
    _item(
      'contract-1001',
      CompanyWorkspaceKind.contract,
      'AMC · Northstar Manufacturing',
      'Quarterly preventive maintenance',
      'Renewal reminder 15 Dec 2026',
      'Active',
      'Kothrud',
    ),
    _item(
      'report-1001',
      CompanyWorkspaceKind.report,
      'November operations report',
      '42 completed jobs · 4.7 verified rating',
      'Export is a local demo document',
      'Ready',
      'All branches',
    ),
    _item(
      'notification-1001',
      CompanyWorkspaceKind.notification,
      'KYC review pending',
      'Submit company registration documents for verification',
      'Action required',
      'Unread',
      'All branches',
    ),
  ];

  CompanyWorkspaceItem _item(
    String id,
    CompanyWorkspaceKind kind,
    String title,
    String subtitle,
    String detail,
    String status,
    String branch, [
    double amount = 0,
  ]) => CompanyWorkspaceItem(
    id: id,
    companyId: companyId,
    kind: kind,
    title: title,
    subtitle: subtitle,
    status: status,
    detail: detail,
    branch: branch,
    amount: amount,
  );
}
