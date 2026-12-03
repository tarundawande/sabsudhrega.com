import 'dart:typed_data';

import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';

/// Legal structure of the registering company.
enum BusinessType {
  proprietorship,
  partnership,
  llp,
  privateLimited,
  publicLimited,
  other,
}

/// Role of the person authorising the registration on behalf of the company.
enum AuthorizedPersonDesignation {
  owner,
  director,
  partner,
  authorizedRepresentative,
  other,
}

/// Verification state of company KYC. The frontend never marks anything
/// verified on its own — only the real backend verification process can.
enum CompanyKycStatus { pending, verified, rejected }

/// KYC document types a company may upload.
enum CompanyKycDocumentType {
  companyPan,
  gstCertificate,
  registrationCertificate,
  authorizedPersonId,
  businessAddressProof,
  other,
}

/// A selected KYC document with its file contents.
class CompanyKycDocument {
  const CompanyKycDocument({required this.type, required this.media});

  final CompanyKycDocumentType type;
  final PickedMedia media;

  String get fileName => media.name;
}

/// Company KYC details. Text data only is persisted by the draft store.
class CompanyKycDetails {
  const CompanyKycDetails({
    this.companyPan = '',
    this.gstin = '',
    this.documents = const <CompanyKycDocument>[],
    this.status = CompanyKycStatus.pending,
  });

  final String companyPan;
  final String gstin;
  final List<CompanyKycDocument> documents;
  final CompanyKycStatus status;

  bool hasDocument(CompanyKycDocumentType type) =>
      documents.any((document) => document.type == type);

  CompanyKycDocument? documentOfType(CompanyKycDocumentType type) {
    for (final document in documents) {
      if (document.type == type) {
        return document;
      }
    }
    return null;
  }

  CompanyKycDetails copyWith({
    String? companyPan,
    String? gstin,
    List<CompanyKycDocument>? documents,
    CompanyKycStatus? status,
  }) {
    return CompanyKycDetails(
      companyPan: companyPan ?? this.companyPan,
      gstin: gstin ?? this.gstin,
      documents: documents ?? this.documents,
      status: status ?? this.status,
    );
  }
}

/// Top-level company profile captured in step 1.
class CompanyProfile {
  const CompanyProfile({
    this.registeredName = '',
    this.displayName = '',
    this.businessType = BusinessType.proprietorship,
    this.yearOfEstablishment,
    this.logo,
    this.website = '',
    this.description = '',
  });

  final String registeredName;
  final String displayName;
  final BusinessType businessType;
  final int? yearOfEstablishment;
  final PickedMedia? logo;
  final String website;
  final String description;

  CompanyProfile copyWith({
    String? registeredName,
    String? displayName,
    BusinessType? businessType,
    int? yearOfEstablishment,
    bool clearYear = false,
    PickedMedia? logo,
    bool clearLogo = false,
    String? website,
    String? description,
  }) {
    return CompanyProfile(
      registeredName: registeredName ?? this.registeredName,
      displayName: displayName ?? this.displayName,
      businessType: businessType ?? this.businessType,
      yearOfEstablishment: clearYear
          ? null
          : (yearOfEstablishment ?? this.yearOfEstablishment),
      logo: clearLogo ? null : (logo ?? this.logo),
      website: website ?? this.website,
      description: description ?? this.description,
    );
  }
}

/// Person authorising the registration on behalf of the company (step 2).
class AuthorizedRepresentative {
  const AuthorizedRepresentative({
    this.fullName = '',
    this.designation = AuthorizedPersonDesignation.owner,
    this.verifiedMobile,
    this.verifiedEmail,
    this.alternateContact = '',
  });

  final String fullName;
  final AuthorizedPersonDesignation designation;
  final String? verifiedMobile;
  final String? verifiedEmail;
  final String alternateContact;

  AuthorizedRepresentative copyWith({
    String? fullName,
    AuthorizedPersonDesignation? designation,
    String? verifiedMobile,
    String? verifiedEmail,
    String? alternateContact,
  }) {
    return AuthorizedRepresentative(
      fullName: fullName ?? this.fullName,
      designation: designation ?? this.designation,
      verifiedMobile: verifiedMobile ?? this.verifiedMobile,
      verifiedEmail: verifiedEmail ?? this.verifiedEmail,
      alternateContact: alternateContact ?? this.alternateContact,
    );
  }
}

/// A service selected by the company. `subcategoryIds` holds the concrete
/// services chosen under `categoryId`, each independently identifiable so it
/// can be assigned to a team later.
class CompanyServiceSelection {
  const CompanyServiceSelection({
    required this.categoryId,
    this.subcategoryIds = const <String>[],
  });

  final String categoryId;
  final List<String> subcategoryIds;

  CompanyServiceSelection copyWith({List<String>? subcategoryIds}) {
    return CompanyServiceSelection(
      categoryId: categoryId,
      subcategoryIds: subcategoryIds ?? this.subcategoryIds,
    );
  }
}

/// A branch / office of the company (step 4).
class CompanyBranch {
  const CompanyBranch({
    required this.id,
    this.name = '',
    this.contactPerson = '',
    this.phone = '',
    this.email = '',
    this.address,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String contactPerson;
  final String phone;
  final String email;
  final CustomerAddress? address;
  final bool isPrimary;

  CompanyBranch copyWith({
    String? name,
    String? contactPerson,
    String? phone,
    String? email,
    CustomerAddress? address,
    bool? isPrimary,
  }) {
    return CompanyBranch(
      id: id,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

/// A service coverage area distinct from any branch address.
class ServiceCoverageArea {
  const ServiceCoverageArea({
    required this.id,
    this.label = '',
    required this.state,
    required this.city,
    required this.area,
    required this.pincode,
    this.source = 'manual',
  });

  final String id;
  final String label;
  final String state;
  final String city;
  final String area;
  final String pincode;
  final String source;

  String get display {
    final parts = <String>[
      area,
      city,
      state,
      pincode,
    ].where((value) => value.trim().isNotEmpty).toList();
    return parts.join(', ');
  }
}

/// A team inside the company (step 5). `specializationIds` references service
/// subcategory (or category) ids the team handles. Employee/task modules will
/// attach to this entity later.
class CompanyTeam {
  const CompanyTeam({
    required this.id,
    this.name = '',
    this.specializationIds = const <String>[],
    this.leaderName = '',
    this.leaderPhone = '',
    this.leaderEmail = '',
    this.branchId,
  });

  final String id;
  final String name;
  final List<String> specializationIds;
  final String leaderName;
  final String leaderPhone;
  final String leaderEmail;

  /// Optional branch this team is based at.
  final String? branchId;

  CompanyTeam copyWith({
    String? name,
    List<String>? specializationIds,
    String? leaderName,
    String? leaderPhone,
    String? leaderEmail,
    String? branchId,
    bool clearBranch = false,
  }) {
    return CompanyTeam(
      id: id,
      name: name ?? this.name,
      specializationIds: specializationIds ?? this.specializationIds,
      leaderName: leaderName ?? this.leaderName,
      leaderPhone: leaderPhone ?? this.leaderPhone,
      leaderEmail: leaderEmail ?? this.leaderEmail,
      branchId: clearBranch ? null : (branchId ?? this.branchId),
    );
  }
}

/// Normalized team ↔ service assignment, derived from [CompanyTeam].
/// Provided so future employee/task modules can consume a flat list.
class TeamServiceAssignment {
  const TeamServiceAssignment({required this.teamId, required this.serviceId});

  final String teamId;
  final String serviceId;
}

/// Everything captured during the company registration wizard.
class CompanyRegistrationData {
  const CompanyRegistrationData({
    this.company = const CompanyProfile(),
    this.authorizedPerson = const AuthorizedRepresentative(),
    this.serviceSelections = const <CompanyServiceSelection>[],
    this.branches = const <CompanyBranch>[],
    this.coverageAreas = const <ServiceCoverageArea>[],
    this.teams = const <CompanyTeam>[],
    this.kyc = const CompanyKycDetails(),
  });

  final CompanyProfile company;
  final AuthorizedRepresentative authorizedPerson;
  final List<CompanyServiceSelection> serviceSelections;
  final List<CompanyBranch> branches;
  final List<ServiceCoverageArea> coverageAreas;
  final List<CompanyTeam> teams;
  final CompanyKycDetails kyc;

  CompanyKycStatus get kycStatus => kyc.status;

  List<String> get selectedCategoryIds =>
      serviceSelections.map((selection) => selection.categoryId).toList();

  List<String> get selectedSubcategoryIds {
    final ids = <String>[];
    for (final selection in serviceSelections) {
      ids.addAll(selection.subcategoryIds);
    }
    return ids;
  }

  /// Flat list of team ↔ service assignments for future modules.
  List<TeamServiceAssignment> get teamServiceAssignments {
    final result = <TeamServiceAssignment>[];
    for (final team in teams) {
      for (final serviceId in team.specializationIds) {
        result.add(
          TeamServiceAssignment(teamId: team.id, serviceId: serviceId),
        );
      }
    }
    return result;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'company': <String, dynamic>{
        'registeredName': company.registeredName,
        'displayName': company.displayName,
        'businessType': company.businessType.name,
        'yearOfEstablishment': company.yearOfEstablishment,
        'website': company.website,
        'description': company.description,
        'logoName': company.logo?.name,
      },
      'authorizedPerson': <String, dynamic>{
        'fullName': authorizedPerson.fullName,
        'designation': authorizedPerson.designation.name,
        'verifiedMobile': authorizedPerson.verifiedMobile,
        'verifiedEmail': authorizedPerson.verifiedEmail,
        'alternateContact': authorizedPerson.alternateContact,
      },
      'serviceSelections': serviceSelections
          .map(
            (selection) => <String, dynamic>{
              'categoryId': selection.categoryId,
              'subcategoryIds': selection.subcategoryIds,
            },
          )
          .toList(),
      'branches': branches
          .map(
            (branch) => <String, dynamic>{
              'id': branch.id,
              'name': branch.name,
              'contactPerson': branch.contactPerson,
              'phone': branch.phone,
              'email': branch.email,
              'isPrimary': branch.isPrimary,
              'address': branch.address == null
                  ? null
                  : <String, dynamic>{
                      'label': branch.address!.label,
                      'state': branch.address!.state,
                      'city': branch.address!.city,
                      'area': branch.address!.area,
                      'pincode': branch.address!.pincode,
                      'house': branch.address!.house,
                      'building': branch.address!.building,
                      'street': branch.address!.street,
                      'landmark': branch.address!.landmark,
                      'fullAddress': branch.address!.fullAddress,
                    },
            },
          )
          .toList(),
      'coverageAreas': coverageAreas
          .map(
            (area) => <String, dynamic>{
              'id': area.id,
              'label': area.label,
              'state': area.state,
              'city': area.city,
              'area': area.area,
              'pincode': area.pincode,
              'source': area.source,
            },
          )
          .toList(),
      'teams': teams
          .map(
            (team) => <String, dynamic>{
              'id': team.id,
              'name': team.name,
              'specializationIds': team.specializationIds,
              'leaderName': team.leaderName,
              'leaderPhone': team.leaderPhone,
              'leaderEmail': team.leaderEmail,
              'branchId': team.branchId,
            },
          )
          .toList(),
      'kyc': <String, dynamic>{
        'companyPan': kyc.companyPan,
        'gstin': kyc.gstin,
        'status': kyc.status.name,
        'documents': kyc.documents
            .map(
              (document) => <String, dynamic>{
                'type': document.type.name,
                'name': document.fileName,
                'mimeType': document.media.mimeType,
              },
            )
            .toList(),
      },
    };
  }

  factory CompanyRegistrationData.fromJson(Map<String, dynamic> json) {
    final companyJson = json['company'];
    final company = companyJson is Map<String, dynamic>
        ? CompanyProfile(
            registeredName: (companyJson['registeredName'] as String?) ?? '',
            displayName: (companyJson['displayName'] as String?) ?? '',
            businessType: BusinessType.values.firstWhere(
              (value) => value.name == companyJson['businessType'],
              orElse: () => BusinessType.proprietorship,
            ),
            yearOfEstablishment: (companyJson['yearOfEstablishment'] as num?)
                ?.toInt(),
            logo: (companyJson['logoName'] as String?) == null
                ? null
                : PickedMedia(
                    name: companyJson['logoName'] as String,
                    bytes: Uint8List(0),
                  ),
            website: (companyJson['website'] as String?) ?? '',
            description: (companyJson['description'] as String?) ?? '',
          )
        : const CompanyProfile();

    final personJson = json['authorizedPerson'];
    final person = personJson is Map<String, dynamic>
        ? AuthorizedRepresentative(
            fullName: (personJson['fullName'] as String?) ?? '',
            designation: AuthorizedPersonDesignation.values.firstWhere(
              (value) => value.name == personJson['designation'],
              orElse: () => AuthorizedPersonDesignation.owner,
            ),
            verifiedMobile: personJson['verifiedMobile'] as String?,
            verifiedEmail: personJson['verifiedEmail'] as String?,
            alternateContact: (personJson['alternateContact'] as String?) ?? '',
          )
        : const AuthorizedRepresentative();

    final selections = <CompanyServiceSelection>[];
    final rawSelections = json['serviceSelections'];
    if (rawSelections is List) {
      for (final item in rawSelections) {
        if (item is Map<String, dynamic>) {
          selections.add(
            CompanyServiceSelection(
              categoryId: (item['categoryId'] as String?) ?? '',
              subcategoryIds:
                  (item['subcategoryIds'] as List?)
                      ?.map((value) => value.toString())
                      .toList() ??
                  const <String>[],
            ),
          );
        }
      }
    }

    final branches = <CompanyBranch>[];
    final rawBranches = json['branches'];
    if (rawBranches is List) {
      for (final item in rawBranches) {
        if (item is Map<String, dynamic>) {
          CustomerAddress? address;
          final rawAddress = item['address'];
          if (rawAddress is Map<String, dynamic>) {
            address = CustomerAddress(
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
          branches.add(
            CompanyBranch(
              id: (item['id'] as String?) ?? 'branch_${branches.length}',
              name: (item['name'] as String?) ?? '',
              contactPerson: (item['contactPerson'] as String?) ?? '',
              phone: (item['phone'] as String?) ?? '',
              email: (item['email'] as String?) ?? '',
              address: address,
              isPrimary: (item['isPrimary'] as bool?) ?? false,
            ),
          );
        }
      }
    }

    final coverage = <ServiceCoverageArea>[];
    final rawCoverage = json['coverageAreas'];
    if (rawCoverage is List) {
      for (final item in rawCoverage) {
        if (item is Map<String, dynamic>) {
          coverage.add(
            ServiceCoverageArea(
              id: (item['id'] as String?) ?? 'coverage_${coverage.length}',
              label: (item['label'] as String?) ?? '',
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

    final teams = <CompanyTeam>[];
    final rawTeams = json['teams'];
    if (rawTeams is List) {
      for (final item in rawTeams) {
        if (item is Map<String, dynamic>) {
          teams.add(
            CompanyTeam(
              id: (item['id'] as String?) ?? 'team_${teams.length}',
              name: (item['name'] as String?) ?? '',
              specializationIds:
                  (item['specializationIds'] as List?)
                      ?.map((value) => value.toString())
                      .toList() ??
                  const <String>[],
              leaderName: (item['leaderName'] as String?) ?? '',
              leaderPhone: (item['leaderPhone'] as String?) ?? '',
              leaderEmail: (item['leaderEmail'] as String?) ?? '',
              branchId: item['branchId'] as String?,
            ),
          );
        }
      }
    }

    final rawKyc = json['kyc'];
    final documents = <CompanyKycDocument>[];
    if (rawKyc is Map<String, dynamic> && rawKyc['documents'] is List) {
      for (final item in rawKyc['documents'] as List) {
        if (item is Map<String, dynamic>) {
          final type = CompanyKycDocumentType.values.firstWhere(
            (value) => value.name == item['type'],
            orElse: () => CompanyKycDocumentType.other,
          );
          documents.add(
            CompanyKycDocument(
              type: type,
              media: PickedMedia(
                name: item['name'] as String? ?? '',
                bytes: Uint8List(0),
                mimeType: item['mimeType'] as String?,
              ),
            ),
          );
        }
      }
    }
    final kyc = rawKyc is Map<String, dynamic>
        ? CompanyKycDetails(
            companyPan: (rawKyc['companyPan'] as String?) ?? '',
            gstin: (rawKyc['gstin'] as String?) ?? '',
            documents: documents,
            status: CompanyKycStatus.values.firstWhere(
              (value) => value.name == rawKyc['status'],
              orElse: () => CompanyKycStatus.pending,
            ),
          )
        : const CompanyKycDetails();

    return CompanyRegistrationData(
      company: company,
      authorizedPerson: person,
      serviceSelections: selections,
      branches: branches,
      coverageAreas: coverage,
      teams: teams,
      kyc: kyc,
    );
  }
}
