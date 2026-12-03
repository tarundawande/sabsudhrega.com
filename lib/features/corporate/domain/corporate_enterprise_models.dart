import 'dart:convert';

enum CorporateRecordKind {
  branch,
  asset,
  request,
  approval,
  maintenance,
  contract,
  vendor,
  invoice,
  expense,
  purchaseOrder,
  teamMember,
  report,
  notification,
  review,
}

class CorporateRecord {
  const CorporateRecord({
    required this.id,
    required this.organizationId,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.detail,
    required this.branchId,
    this.assetId,
    this.providerId,
    this.amount = 0,
    this.active = true,
    this.authorized = true,
    this.history = const [],
  });

  final String id;
  final String organizationId;
  final CorporateRecordKind kind;
  final String title;
  final String subtitle;
  final String status;
  final String detail;
  final String branchId;
  final String? assetId;
  final String? providerId;
  final double amount;
  final bool active;
  final bool authorized;
  final List<String> history;

  CorporateRecord copyWith({
    String? status,
    String? detail,
    String? branchId,
    String? assetId,
    String? providerId,
    double? amount,
    bool? active,
    bool? authorized,
    List<String>? history,
  }) => CorporateRecord(
    id: id,
    organizationId: organizationId,
    kind: kind,
    title: title,
    subtitle: subtitle,
    status: status ?? this.status,
    detail: detail ?? this.detail,
    branchId: branchId ?? this.branchId,
    assetId: assetId ?? this.assetId,
    providerId: providerId ?? this.providerId,
    amount: amount ?? this.amount,
    active: active ?? this.active,
    authorized: authorized ?? this.authorized,
    history: history ?? this.history,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'organizationId': organizationId,
    'kind': kind.name,
    'title': title,
    'subtitle': subtitle,
    'status': status,
    'detail': detail,
    'branchId': branchId,
    'assetId': assetId,
    'providerId': providerId,
    'amount': amount,
    'active': active,
    'authorized': authorized,
    'history': history,
  };

  factory CorporateRecord.fromJson(Map<String, dynamic> json) =>
      CorporateRecord(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String,
        kind: CorporateRecordKind.values.byName(json['kind'] as String),
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        status: json['status'] as String,
        detail: json['detail'] as String,
        branchId: json['branchId'] as String,
        assetId: json['assetId'] as String?,
        providerId: json['providerId'] as String?,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        active: json['active'] as bool? ?? true,
        authorized: json['authorized'] as bool? ?? true,
        history: (json['history'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
      );
}

class CorporateEnterpriseSnapshot {
  const CorporateEnterpriseSnapshot({
    required this.version,
    required this.organizationId,
    required this.records,
  });

  final int version;
  final String organizationId;
  final List<CorporateRecord> records;

  Map<String, dynamic> toJson() => {
    'version': version,
    'organizationId': organizationId,
    'records': records.map((record) => record.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  factory CorporateEnterpriseSnapshot.fromJson(Map<String, dynamic> json) =>
      CorporateEnterpriseSnapshot(
        version: json['version'] as int? ?? 1,
        organizationId: json['organizationId'] as String,
        records: (json['records'] as List<dynamic>? ?? const [])
            .map(
              (record) => CorporateRecord.fromJson(
                Map<String, dynamic>.from(record as Map),
              ),
            )
            .toList(),
      );
}
