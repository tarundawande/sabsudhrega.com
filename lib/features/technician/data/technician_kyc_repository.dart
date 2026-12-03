import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/domain/technician_registration_data.dart';

class TechnicianKycSubmission {
  const TechnicianKycSubmission({
    required this.accountId,
    this.status = KycStatus.pending,
    this.identityFileName,
    this.addressFileName,
    this.profilePhotoName,
    this.submittedAt,
    this.rejectionReason,
    this.resubmissionCount = 0,
  });

  final String accountId;
  final KycStatus status;
  final String? identityFileName;
  final String? addressFileName;
  final String? profilePhotoName;
  final DateTime? submittedAt;
  final String? rejectionReason;
  final int resubmissionCount;

  TechnicianKycSubmission copyWith({
    KycStatus? status,
    String? identityFileName,
    String? addressFileName,
    String? profilePhotoName,
    DateTime? submittedAt,
    String? rejectionReason,
    bool clearRejection = false,
    int? resubmissionCount,
  }) => TechnicianKycSubmission(
    accountId: accountId,
    status: status ?? this.status,
    identityFileName: identityFileName ?? this.identityFileName,
    addressFileName: addressFileName ?? this.addressFileName,
    profilePhotoName: profilePhotoName ?? this.profilePhotoName,
    submittedAt: submittedAt ?? this.submittedAt,
    rejectionReason: clearRejection
        ? null
        : (rejectionReason ?? this.rejectionReason),
    resubmissionCount: resubmissionCount ?? this.resubmissionCount,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'accountId': accountId,
    'status': status.name,
    'identityFileName': identityFileName,
    'addressFileName': addressFileName,
    'profilePhotoName': profilePhotoName,
    'submittedAt': submittedAt?.toIso8601String(),
    'rejectionReason': rejectionReason,
    'resubmissionCount': resubmissionCount,
  };

  factory TechnicianKycSubmission.fromJson(Map<String, dynamic> json) =>
      TechnicianKycSubmission(
        accountId: json['accountId'] as String? ?? 'demo_technician',
        status: KycStatus.values.firstWhere(
          (value) => value.name == json['status'],
          orElse: () => KycStatus.pending,
        ),
        identityFileName: json['identityFileName'] as String?,
        addressFileName: json['addressFileName'] as String?,
        profilePhotoName: json['profilePhotoName'] as String?,
        submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? ''),
        rejectionReason: json['rejectionReason'] as String?,
        resubmissionCount: json['resubmissionCount'] as int? ?? 0,
      );
}

class TechnicianKycRepository {
  const TechnicianKycRepository();

  Future<TechnicianKycSubmission> load(String accountId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString('technician_kyc:$accountId');
    if (raw == null) return TechnicianKycSubmission(accountId: accountId);
    try {
      return TechnicianKycSubmission.fromJson(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
      );
    } on Object {
      return TechnicianKycSubmission(accountId: accountId);
    }
  }

  Future<TechnicianKycSubmission> save(
    TechnicianKycSubmission submission,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'technician_kyc:${submission.accountId}',
      jsonEncode(submission.toJson()),
    );
    return submission;
  }

  Future<TechnicianKycSubmission> reject(TechnicianKycSubmission submission) =>
      save(
        submission.copyWith(
          status: KycStatus.rejected,
          rejectionReason: 'Demo reviewer requested a clearer document.',
        ),
      );

  Future<TechnicianKycSubmission> verify(TechnicianKycSubmission submission) =>
      save(
        submission.copyWith(status: KycStatus.verified, clearRejection: true),
      );

  Future<TechnicianKycSubmission> resubmit(
    TechnicianKycSubmission submission,
  ) => save(
    submission.copyWith(
      status: KycStatus.pending,
      submittedAt: DateTime.now().toUtc(),
      clearRejection: true,
      resubmissionCount: submission.resubmissionCount + 1,
    ),
  );
}
