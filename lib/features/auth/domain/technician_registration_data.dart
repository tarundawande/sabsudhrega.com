import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';

/// Verification state of the KYC documents submitted by a technician.
///
/// The frontend only ever *displays* this state: `verified` / `rejected` can
/// only come back from the real Sabsudhrega backend verification process, so
/// a newly registered technician is always `pending`.
enum KycStatus { pending, verified, rejected }

/// KYC documents an Individual Technician must provide.
enum KycDocumentType { identityProof, addressProof }

/// A selected KYC document together with its file contents.
class TechnicianKycDocument {
  const TechnicianKycDocument({required this.type, required this.media});

  final KycDocumentType type;
  final PickedMedia media;

  String get fileName => media.name;
}

/// KYC details captured during Individual Technician registration.
class TechnicianKycDetails {
  const TechnicianKycDetails({
    this.legalName = '',
    this.aadhaarNumber = '',
    this.panNumber = '',
    this.identityProof,
    this.addressProof,
    this.status = KycStatus.pending,
  });

  final String legalName;
  final String aadhaarNumber;
  final String panNumber;
  final TechnicianKycDocument? identityProof;
  final TechnicianKycDocument? addressProof;
  final KycStatus status;

  bool get hasIdentityProof => identityProof != null;
  bool get hasAddressProof => addressProof != null;

  TechnicianKycDetails copyWith({
    String? legalName,
    String? aadhaarNumber,
    String? panNumber,
    TechnicianKycDocument? identityProof,
    TechnicianKycDocument? addressProof,
    KycStatus? status,
    bool clearIdentityProof = false,
    bool clearAddressProof = false,
  }) {
    return TechnicianKycDetails(
      legalName: legalName ?? this.legalName,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      panNumber: panNumber ?? this.panNumber,
      identityProof: clearIdentityProof
          ? null
          : (identityProof ?? this.identityProof),
      addressProof: clearAddressProof
          ? null
          : (addressProof ?? this.addressProof),
      status: status ?? this.status,
    );
  }
}

/// Everything an Individual Technician enters during the registration
/// wizard. Used by the review step, the "Continue Later" draft and, once the
/// backend exists, the registration submission call.
class TechnicianRegistrationData {
  const TechnicianRegistrationData({
    required this.fullName,
    this.verifiedMobile,
    this.verifiedEmail,
    this.serviceCategoryIds = const <String>[],
    this.serviceSubcategoryIds = const <String>[],
    this.workAddress,
    this.coverageLocations = const <ServiceLocation>[],
    this.kyc = const TechnicianKycDetails(),
    this.profilePhoto,
  });

  final String fullName;
  final String? verifiedMobile;
  final String? verifiedEmail;
  final List<String> serviceCategoryIds;
  final List<String> serviceSubcategoryIds;
  final CustomerAddress? workAddress;
  final List<ServiceLocation> coverageLocations;
  final TechnicianKycDetails kyc;
  final PickedMedia? profilePhoto;

  KycStatus get kycStatus => kyc.status;

  /// Serialises the text data of the form for "Continue Later" drafts.
  ///
  /// Media contents (profile photo and KYC documents) are intentionally not
  /// persisted: they stay in memory for the current session only, so a
  /// resumed draft never claims files that are no longer available.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'fullName': fullName,
      'verifiedMobile': verifiedMobile,
      'verifiedEmail': verifiedEmail,
      'serviceCategoryIds': serviceCategoryIds,
      'serviceSubcategoryIds': serviceSubcategoryIds,
      'workAddress': workAddress == null
          ? null
          : <String, dynamic>{
              'label': workAddress!.label,
              'state': workAddress!.state,
              'city': workAddress!.city,
              'area': workAddress!.area,
              'pincode': workAddress!.pincode,
              'house': workAddress!.house,
              'building': workAddress!.building,
              'street': workAddress!.street,
              'landmark': workAddress!.landmark,
              'fullAddress': workAddress!.fullAddress,
            },
      'coverageLocations': coverageLocations
          .map(
            (location) => <String, dynamic>{
              'state': location.state,
              'city': location.city,
              'area': location.area,
              'pincode': location.pincode,
              'source': location.source,
            },
          )
          .toList(),
      'kyc': <String, dynamic>{
        'legalName': kyc.legalName,
        // Aadhaar/PAN are intentionally never written to local draft storage.
        // A production implementation must use an encrypted upload boundary.
        'hasSensitiveIdentity':
            kyc.aadhaarNumber.isNotEmpty || kyc.panNumber.isNotEmpty,
      },
    };
  }

  factory TechnicianRegistrationData.fromJson(Map<String, dynamic> json) {
    CustomerAddress? workAddress;
    final rawAddress = json['workAddress'];
    if (rawAddress is Map<String, dynamic>) {
      workAddress = CustomerAddress(
        label: (rawAddress['label'] as String?) ?? 'home',
        state: (rawAddress['state'] as String?) ?? '',
        city: (rawAddress['city'] as String?) ?? '',
        area: (rawAddress['area'] as String?) ?? '',
        pincode: (rawAddress['pincode'] as String?) ?? '',
        house: (rawAddress['house'] as String?) ?? '',
        building: (rawAddress['building'] as String?) ?? '',
        street: (rawAddress['street'] as String?) ?? '',
        landmark: (rawAddress['landmark'] as String?) ?? '',
        fullAddress: (rawAddress['fullAddress'] as String?) ?? '',
      );
    }

    final coverage = <ServiceLocation>[];
    final rawCoverage = json['coverageLocations'];
    if (rawCoverage is List) {
      for (final item in rawCoverage) {
        if (item is Map<String, dynamic>) {
          coverage.add(
            ServiceLocation(
              state: (item['state'] as String?) ?? '',
              city: (item['city'] as String?) ?? '',
              area: (item['area'] as String?) ?? '',
              pincode: (item['pincode'] as String?) ?? '',
              source: (item['source'] as String?) ?? 'manual',
            ),
          );
        }
      }
    }

    final rawKyc = json['kyc'];
    final kyc = rawKyc is Map<String, dynamic>
        ? TechnicianKycDetails(
            legalName: (rawKyc['legalName'] as String?) ?? '',
          )
        : const TechnicianKycDetails();

    return TechnicianRegistrationData(
      fullName: (json['fullName'] as String?) ?? '',
      verifiedMobile: json['verifiedMobile'] as String?,
      verifiedEmail: json['verifiedEmail'] as String?,
      serviceCategoryIds:
          (json['serviceCategoryIds'] as List?)
              ?.map((value) => value.toString())
              .toList() ??
          const <String>[],
      serviceSubcategoryIds:
          (json['serviceSubcategoryIds'] as List?)
              ?.map((value) => value.toString())
              .toList() ??
          const <String>[],
      workAddress: workAddress,
      coverageLocations: coverage,
      kyc: kyc,
    );
  }
}
