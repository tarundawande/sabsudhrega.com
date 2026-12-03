import 'dart:convert';

enum CompanyWorkspaceKind {
  lead,
  customer,
  subscription,
  branch,
  service,
  portfolio,
  quote,
  invoice,
  expense,
  contract,
  report,
  notification,
}

class CompanyWorkspaceItem {
  const CompanyWorkspaceItem({
    required this.id,
    required this.companyId,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.detail,
    required this.branch,
    this.amount = 0,
    this.active = true,
  });

  final String id;
  final String companyId;
  final CompanyWorkspaceKind kind;
  final String title;
  final String subtitle;
  final String status;
  final String detail;
  final String branch;
  final double amount;
  final bool active;

  CompanyWorkspaceItem copyWith({
    String? status,
    String? detail,
    String? branch,
    double? amount,
    bool? active,
  }) => CompanyWorkspaceItem(
    id: id,
    companyId: companyId,
    kind: kind,
    title: title,
    subtitle: subtitle,
    status: status ?? this.status,
    detail: detail ?? this.detail,
    branch: branch ?? this.branch,
    amount: amount ?? this.amount,
    active: active ?? this.active,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'companyId': companyId,
    'kind': kind.name,
    'title': title,
    'subtitle': subtitle,
    'status': status,
    'detail': detail,
    'branch': branch,
    'amount': amount,
    'active': active,
  };

  factory CompanyWorkspaceItem.fromJson(Map<String, dynamic> json) =>
      CompanyWorkspaceItem(
        id: json['id'] as String,
        companyId: json['companyId'] as String,
        kind: CompanyWorkspaceKind.values.byName(json['kind'] as String),
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        status: json['status'] as String,
        detail: json['detail'] as String,
        branch: json['branch'] as String,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        active: json['active'] as bool? ?? true,
      );
}

class CompanyWorkspaceSnapshot {
  const CompanyWorkspaceSnapshot({required this.version, required this.items});

  final int version;
  final List<CompanyWorkspaceItem> items;

  Map<String, dynamic> toJson() => {
    'version': version,
    'items': items.map((item) => item.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  factory CompanyWorkspaceSnapshot.fromJson(Map<String, dynamic> json) =>
      CompanyWorkspaceSnapshot(
        version: json['version'] as int? ?? 1,
        items: (json['items'] as List<dynamic>? ?? const [])
            .map(
              (item) => CompanyWorkspaceItem.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
      );
}
