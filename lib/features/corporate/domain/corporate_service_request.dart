enum CorporateServiceRequestStatus { submitted, assigned, scheduled, completed }

class CorporateServiceRequest {
  const CorporateServiceRequest({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.service,
    required this.branch,
    required this.requirements,
    required this.preferredDate,
    required this.preferredTime,
    required this.attachments,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String providerId;
  final String providerName;
  final String service;
  final String branch;
  final String requirements;
  final String preferredDate;
  final String preferredTime;
  final List<String> attachments;
  final CorporateServiceRequestStatus status;
  final DateTime createdAt;

  CorporateServiceRequest copyWith({CorporateServiceRequestStatus? status}) =>
      CorporateServiceRequest(
        id: id,
        providerId: providerId,
        providerName: providerName,
        service: service,
        branch: branch,
        requirements: requirements,
        preferredDate: preferredDate,
        preferredTime: preferredTime,
        attachments: attachments,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'providerId': providerId,
    'providerName': providerName,
    'service': service,
    'branch': branch,
    'requirements': requirements,
    'preferredDate': preferredDate,
    'preferredTime': preferredTime,
    'attachments': attachments,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CorporateServiceRequest.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'submitted';
    return CorporateServiceRequest(
      id: json['id'] as String? ?? '',
      providerId: json['providerId'] as String? ?? '',
      providerName: json['providerName'] as String? ?? '',
      service: json['service'] as String? ?? '',
      branch: json['branch'] as String? ?? '',
      requirements: json['requirements'] as String? ?? '',
      preferredDate: json['preferredDate'] as String? ?? '',
      preferredTime: json['preferredTime'] as String? ?? '',
      attachments:
          (json['attachments'] as List?)?.whereType<String>().toList() ??
          const <String>[],
      status: CorporateServiceRequestStatus.values.firstWhere(
        (value) => value.name == status,
        orElse: () => CorporateServiceRequestStatus.submitted,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
