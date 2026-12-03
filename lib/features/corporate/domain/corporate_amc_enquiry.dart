enum CorporateAmcEnquiryStatus {
  draft,
  submitted,
  underReview,
  quoted,
  accepted,
}

class CorporateAmcEnquiry {
  const CorporateAmcEnquiry({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.equipment,
    required this.branch,
    required this.frequency,
    required this.notes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String providerId;
  final String providerName;
  final String equipment;
  final String branch;
  final String frequency;
  final String notes;
  final CorporateAmcEnquiryStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  CorporateAmcEnquiry copyWith({
    String? equipment,
    String? branch,
    String? frequency,
    String? notes,
    CorporateAmcEnquiryStatus? status,
    DateTime? updatedAt,
  }) {
    return CorporateAmcEnquiry(
      id: id,
      providerId: providerId,
      providerName: providerName,
      equipment: equipment ?? this.equipment,
      branch: branch ?? this.branch,
      frequency: frequency ?? this.frequency,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'providerId': providerId,
    'providerName': providerName,
    'equipment': equipment,
    'branch': branch,
    'frequency': frequency,
    'notes': notes,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CorporateAmcEnquiry.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'draft';
    return CorporateAmcEnquiry(
      id: json['id'] as String? ?? '',
      providerId: json['providerId'] as String? ?? '',
      providerName: json['providerName'] as String? ?? '',
      equipment: json['equipment'] as String? ?? '',
      branch: json['branch'] as String? ?? '',
      frequency: json['frequency'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      status: CorporateAmcEnquiryStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => CorporateAmcEnquiryStatus.draft,
      ),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
