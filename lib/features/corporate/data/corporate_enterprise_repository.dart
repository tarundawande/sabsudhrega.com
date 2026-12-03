import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';

import '../domain/corporate_enterprise_models.dart';

class CorporateEnterpriseRepository {
  CorporateEnterpriseRepository({this.organizationId = 'demo_corporate'});

  static const storagePrefix = 'sabsudhrega_corporate_enterprise_v1:';
  final String organizationId;
  CorporateEnterpriseSnapshot? _memory;

  String get _key => '$storagePrefix$organizationId';

  Future<CorporateEnterpriseSnapshot> load() async {
    if (_memory != null) return _memory!;
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final snapshot = CorporateEnterpriseSnapshot.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map),
        );
        if (snapshot.version == 1 &&
            snapshot.organizationId == organizationId &&
            snapshot.records.every(
              (record) => record.organizationId == organizationId,
            )) {
          _memory = snapshot;
          return snapshot;
        }
      } on Object {
        // Corrupt local demo state is replaced with a deterministic seed.
      }
    }
    final seeded = CorporateEnterpriseSnapshot(
      version: 1,
      organizationId: organizationId,
      records: _seed(),
    );
    await _save(seeded);
    return seeded;
  }

  Future<CorporateRecord> add({
    required CorporateRecordKind kind,
    required String title,
    required String subtitle,
    required String detail,
    String status = 'Draft',
    String branchId = 'branch-plant-1',
    String? assetId,
    String? providerId,
    double amount = 0,
  }) async {
    final snapshot = await load();
    final record = CorporateRecord(
      id: '${kind.name}-${DateTime.now().microsecondsSinceEpoch}',
      organizationId: organizationId,
      kind: kind,
      title: title,
      subtitle: subtitle,
      status: status,
      detail: detail,
      branchId: branchId,
      assetId: assetId,
      providerId: providerId,
      amount: amount,
      history: ['created'],
    );
    await _save(
      CorporateEnterpriseSnapshot(
        version: 1,
        organizationId: organizationId,
        records: [...snapshot.records, record],
      ),
    );
    return record;
  }

  Future<CorporateRecord> transition(
    String id,
    String next, {
    String? reason,
  }) async {
    final snapshot = await load();
    final current = snapshot.records.firstWhere((record) => record.id == id);
    final updated = current.copyWith(
      status: next,
      detail: reason ?? current.detail,
      history: [...current.history, next],
    );
    await _replace(updated, snapshot);
    return updated;
  }

  Future<CorporateRecord> toggleActive(String id) async {
    final snapshot = await load();
    final current = snapshot.records.firstWhere((record) => record.id == id);
    final updated = current.copyWith(
      active: !current.active,
      status: current.active ? 'Archived' : 'Active',
      history: [
        ...current.history,
        current.active ? 'archived' : 'reactivated',
      ],
    );
    await _replace(updated, snapshot);
    return updated;
  }

  Future<CorporateRecord> approve(
    String id,
    String role, {
    String reason = 'Approved locally',
  }) async {
    if (!can(role, 'approve')) {
      throw StateError('Role $role cannot approve records.');
    }
    final snapshot = await load();
    final current = snapshot.records.firstWhere((record) => record.id == id);
    if (current.kind != CorporateRecordKind.approval &&
        current.kind != CorporateRecordKind.request) {
      throw StateError('Record is not approval-controlled.');
    }
    var approvalDetail = reason;
    if (current.kind == CorporateRecordKind.request &&
        current.status == 'Pending approval') {
      final canonicalId = await submitMarketplaceRequirement(
        title: current.title,
        description: current.detail.length < 10
            ? '$reason. Corporate service request.'
            : current.detail,
        category: 'Electrical',
        subcategory: 'Repair',
        area: 'Pune',
        address: current.branchId,
      );
      approvalDetail = '$reason · canonical requirement $canonicalId';
    }
    final updated = current.copyWith(
      status: 'Approved',
      detail: approvalDetail,
      history: [...current.history, 'approved:$role'],
    );
    await _replace(updated, snapshot);
    return updated;
  }

  Future<CorporateRecord> recordDemoPayment(String id, String role) async {
    if (!can(role, 'finance')) {
      throw StateError('Role $role cannot record payments.');
    }
    final snapshot = await load();
    final current = snapshot.records.firstWhere((record) => record.id == id);
    if (current.kind != CorporateRecordKind.invoice) {
      throw StateError('Record is not an invoice.');
    }
    final next = switch (current.status) {
      'Outstanding' => 'Payment initiated',
      'Payment initiated' => 'Paid',
      _ => throw StateError('Invoice is not awaiting a demo payment step.'),
    };
    final updated = current.copyWith(
      status: next,
      detail: 'Local demo payment state; no gateway transaction.',
      history: [...current.history, '$next:$role'],
    );
    await _replace(updated, snapshot);
    return updated;
  }

  Future<CorporateRecord> submitReview(
    String id,
    String role,
    String text,
  ) async {
    if (!can(role, 'review')) {
      throw StateError('Role $role cannot review services.');
    }
    final snapshot = await load();
    if (snapshot.records.any(
      (record) =>
          record.kind == CorporateRecordKind.review && record.assetId == id,
    )) {
      throw StateError('A review already exists for this completed service.');
    }
    final job = snapshot.records.firstWhere((record) => record.id == id);
    if (job.status != 'Completed') {
      throw StateError('Only completed work can be reviewed.');
    }
    return add(
      kind: CorporateRecordKind.review,
      title: 'Verified review · ${job.title}',
      subtitle: text,
      detail: 'Immutable after submission',
      status: 'Submitted',
      branchId: job.branchId,
      assetId: id,
      providerId: job.providerId,
    );
  }

  bool can(String role, String action) {
    const matrix = <String, Set<String>>{
      'organizationAdmin': {'manage', 'approve', 'finance', 'review', 'invite'},
      'branchManager': {'manage', 'approve', 'review'},
      'facilityManager': {'manage', 'review'},
      'financeManager': {'finance', 'approve'},
      'requester': {'create', 'review'},
    };
    return matrix[role]?.contains(action) ?? false;
  }

  Future<String> submitMarketplaceRequirement({
    required String title,
    required String description,
    required String category,
    required String subcategory,
    required String area,
    required String address,
    String? directProviderId,
    ProviderChoice type = ProviderChoice.both,
  }) async {
    final store = MarketplaceStore(
      owner: organizationId,
      pool: await demoCandidates(),
    );
    final request = await store.submit(
      RequirementInput(
        title: title,
        description: description,
        category: category,
        subcategory: subcategory,
        area: area,
        address: address,
        when: DateTime.now().add(const Duration(days: 1)),
        type: type,
        directId: directProviderId,
        channels: const {Channel.message},
        consent: true,
        commercial: true,
      ),
    );
    return request.id;
  }

  Future<void> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
    _memory = null;
    await load();
  }

  Future<void> _replace(
    CorporateRecord updated,
    CorporateEnterpriseSnapshot snapshot,
  ) => _save(
    CorporateEnterpriseSnapshot(
      version: 1,
      organizationId: organizationId,
      records: snapshot.records
          .map((record) => record.id == updated.id ? updated : record)
          .toList(),
    ),
  );

  Future<void> _save(CorporateEnterpriseSnapshot snapshot) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, snapshot.encode());
    _memory = snapshot;
  }

  List<CorporateRecord> _seed() => [
    _record(
      'branch-plant-1',
      CorporateRecordKind.branch,
      'Plant 1',
      'Pune manufacturing facility',
      'Facility manager: Asha Kulkarni',
      'Active',
      'branch-plant-1',
    ),
    _record(
      'branch-plant-2',
      CorporateRecordKind.branch,
      'Plant 2',
      'Pune warehouse and dispatch',
      'Facility manager: Rohan Mehta',
      'Active',
      'branch-plant-2',
    ),
    _record(
      'asset-ac-1',
      CorporateRecordKind.asset,
      'Daikin Split AC 1.5T',
      'AST-001 · Plant 1 · HVAC',
      'Warranty expires 30 Jun 2027 · Daikin FTKF50',
      'Covered',
      'branch-plant-1',
      'asset-ac-1',
    ),
    _record(
      'asset-panel-1',
      CorporateRecordKind.asset,
      'Schneider Electrical Panel',
      'AST-002 · Plant 2 · Electrical',
      'Installed 15 Mar 2024 · maintenance quarterly',
      'Covered',
      'branch-plant-2',
      'asset-panel-1',
    ),
    _record(
      'request-1001',
      CorporateRecordKind.request,
      'AC not cooling',
      'Plant 1 · asset AST-001 · Both providers',
      'Consent: in-app only · canonical marketplace requirement',
      'Pending approval',
      'branch-plant-1',
      'asset-ac-1',
      'company-1',
    ),
    _record(
      'request-1002',
      CorporateRecordKind.request,
      'Panel tripping under load',
      'Plant 2 · asset AST-002 · Company selected',
      'Direct provider request remains requirement-scoped',
      'Scheduled',
      'branch-plant-2',
      'asset-panel-1',
      'company-1',
    ),
    _record(
      'approval-1001',
      CorporateRecordKind.approval,
      'Quote approval · AC maintenance',
      'Finance threshold review',
      'Decision reason required; separate from provider acceptance',
      'Pending',
      'branch-plant-1',
      'asset-ac-1',
    ),
    _record(
      'maintenance-1001',
      CorporateRecordKind.maintenance,
      'Quarterly HVAC preventive visit',
      'Plant 1 · checklist due 15 Dec 2026',
      'Recurring schedule: quarterly · reminder enabled',
      'Upcoming',
      'branch-plant-1',
      'asset-ac-1',
    ),
    _record(
      'contract-1001',
      CorporateRecordKind.contract,
      'AMC · CoolCare Services',
      'Plant 1 and Plant 2 · annual maintenance',
      'Enquiry converted only after explicit contract confirmation',
      'Active',
      'branch-plant-1',
      null,
      'company-1',
      25000,
    ),
    _record(
      'vendor-1001',
      CorporateRecordKind.vendor,
      'CoolCare Services Pvt. Ltd.',
      'Company provider · Pune coverage',
      'Verified public profile and completed work history',
      'Saved',
      'branch-plant-1',
      null,
      'company-1',
    ),
    _record(
      'vendor-1002',
      CorporateRecordKind.vendor,
      'Deccan Electrical',
      'Individual technician · Pune',
      'Previously engaged · contact remains job-scoped',
      'Previously engaged',
      'branch-plant-2',
      null,
      'technician-1',
    ),
    _record(
      'invoice-1001',
      CorporateRecordKind.invoice,
      'INV-2026-001',
      'CoolCare Services · GST invoice',
      'Payment remains separate; receipt only after settlement',
      'Outstanding',
      'branch-plant-1',
      null,
      'company-1',
      25000,
    ),
    _record(
      'expense-1001',
      CorporateRecordKind.expense,
      'November maintenance spend',
      'Plant 1 · HVAC parts and travel',
      'Cost allocation: branch and asset',
      'Pending approval',
      'branch-plant-1',
      'asset-ac-1',
      null,
      6400,
    ),
    _record(
      'po-1001',
      CorporateRecordKind.purchaseOrder,
      'PO-2026-044',
      'AC preventive maintenance procurement',
      'Local demo purchase order; no bank transaction',
      'Draft',
      'branch-plant-1',
      'asset-ac-1',
      'company-1',
      18500,
    ),
    _record(
      'team-1001',
      CorporateRecordKind.teamMember,
      'Asha Kulkarni',
      'Facility Manager · Plant 1',
      'Role: facilityManager · invitation accepted',
      'Active',
      'branch-plant-1',
    ),
    _record(
      'team-1002',
      CorporateRecordKind.teamMember,
      'Vikram Shah',
      'Finance Manager · Organization',
      'Role: financeManager · invitation pending',
      'Invited',
      'organization',
    ),
    _record(
      'report-1001',
      CorporateRecordKind.report,
      'November maintenance report',
      'Branch, asset and vendor summary',
      'Derived from local records; no fabricated live metric',
      'Ready',
      'organization',
    ),
    _record(
      'notification-1001',
      CorporateRecordKind.notification,
      'Approval requires attention',
      'Quote approval · Plant 1',
      'Reminder is local demo state',
      'Unread',
      'branch-plant-1',
    ),
  ];

  CorporateRecord _record(
    String id,
    CorporateRecordKind kind,
    String title,
    String subtitle,
    String detail,
    String status,
    String branchId, [
    String? assetId,
    String? providerId,
    double amount = 0,
  ]) => CorporateRecord(
    id: id,
    organizationId: organizationId,
    kind: kind,
    title: title,
    subtitle: subtitle,
    status: status,
    detail: detail,
    branchId: branchId,
    assetId: assetId,
    providerId: providerId,
    amount: amount,
    history: const ['seeded'],
  );
}
