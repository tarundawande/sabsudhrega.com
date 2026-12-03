import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';

/// Legal structure of the corporate customer company.
enum CorporateCompanyType {
  proprietorship,
  partnership,
  llp,
  privateLimited,
  publicLimited,
  government,
  societyTrust,
  other,
}

/// Role of the person authorising the registration.
enum CorporateAuthorizedDesignation {
  owner,
  director,
  facilityManager,
  admin,
  purchaseManager,
  authorizedRepresentative,
  other,
}

/// Verification state of corporate KYC.
enum CorporateKycStatus { pending, verified, rejected }

/// KYC document types for a corporate customer.
enum CorporateKycDocumentType {
  companyPan,
  gstCertificate,
  registrationCertificate,
  authorizedPersonId,
  businessAddressProof,
  other,
}

/// A selected KYC document with its file contents.
class CorporateKycDocument {
  const CorporateKycDocument({required this.type, required this.media});

  final CorporateKycDocumentType type;
  final PickedMedia media;

  String get fileName => media.name;
}

/// Corporate KYC details.
class CorporateKycDetails {
  const CorporateKycDetails({
    this.companyPan = '',
    this.gstin = '',
    this.documents = const <CorporateKycDocument>[],
    this.status = CorporateKycStatus.pending,
  });

  final String companyPan;
  final String gstin;
  final List<CorporateKycDocument> documents;
  final CorporateKycStatus status;

  CorporateKycDocument? documentOfType(CorporateKycDocumentType type) {
    for (final document in documents) {
      if (document.type == type) return document;
    }
    return null;
  }

  CorporateKycDetails copyWith({
    String? companyPan,
    String? gstin,
    List<CorporateKycDocument>? documents,
    CorporateKycStatus? status,
  }) {
    return CorporateKycDetails(
      companyPan: companyPan ?? this.companyPan,
      gstin: gstin ?? this.gstin,
      documents: documents ?? this.documents,
      status: status ?? this.status,
    );
  }
}

/// Top-level corporate company profile (step 1).
class CorporateCustomerProfile {
  const CorporateCustomerProfile({
    this.registeredName = '',
    this.displayName = '',
    this.companyType = CorporateCompanyType.privateLimited,
    this.industry = '',
    this.yearOfEstablishment,
    this.logo,
    this.website = '',
    this.description = '',
  });

  final String registeredName;
  final String displayName;
  final CorporateCompanyType companyType;
  final String industry;
  final int? yearOfEstablishment;
  final PickedMedia? logo;
  final String website;
  final String description;

  CorporateCustomerProfile copyWith({
    String? registeredName,
    String? displayName,
    CorporateCompanyType? companyType,
    String? industry,
    int? yearOfEstablishment,
    bool clearYear = false,
    PickedMedia? logo,
    bool clearLogo = false,
    String? website,
    String? description,
  }) {
    return CorporateCustomerProfile(
      registeredName: registeredName ?? this.registeredName,
      displayName: displayName ?? this.displayName,
      companyType: companyType ?? this.companyType,
      industry: industry ?? this.industry,
      yearOfEstablishment: clearYear
          ? null
          : (yearOfEstablishment ?? this.yearOfEstablishment),
      logo: clearLogo ? null : (logo ?? this.logo),
      website: website ?? this.website,
      description: description ?? this.description,
    );
  }
}

/// Authorized person (step 2).
class CorporateAuthorizedRepresentative {
  const CorporateAuthorizedRepresentative({
    this.fullName = '',
    this.designation = CorporateAuthorizedDesignation.owner,
    this.verifiedMobile,
    this.verifiedEmail,
    this.alternateContact = '',
  });

  final String fullName;
  final CorporateAuthorizedDesignation designation;
  final String? verifiedMobile;
  final String? verifiedEmail;
  final String alternateContact;

  CorporateAuthorizedRepresentative copyWith({
    String? fullName,
    CorporateAuthorizedDesignation? designation,
    String? verifiedMobile,
    String? verifiedEmail,
    String? alternateContact,
  }) {
    return CorporateAuthorizedRepresentative(
      fullName: fullName ?? this.fullName,
      designation: designation ?? this.designation,
      verifiedMobile: verifiedMobile ?? this.verifiedMobile,
      verifiedEmail: verifiedEmail ?? this.verifiedEmail,
      alternateContact: alternateContact ?? this.alternateContact,
    );
  }
}

/// A branch / location (step 3).
class CorporateBranch {
  const CorporateBranch({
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

  CorporateBranch copyWith({
    String? name,
    String? contactPerson,
    String? phone,
    String? email,
    CustomerAddress? address,
    bool? isPrimary,
  }) {
    return CorporateBranch(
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

/// Equipment / asset entry (step 4).
class CorporateEquipmentAsset {
  const CorporateEquipmentAsset({
    required this.id,
    this.category = '',
    this.name = '',
    this.quantity = 1,
    this.brand = '',
    this.model = '',
    this.installationYear,
    this.branchId,
    this.notes = '',
  });

  final String id;
  final String category;
  final String name;
  final int quantity;
  final String brand;
  final String model;
  final int? installationYear;
  final String? branchId;
  final String notes;

  CorporateEquipmentAsset copyWith({
    String? category,
    String? name,
    int? quantity,
    String? brand,
    String? model,
    int? installationYear,
    bool clearYear = false,
    String? branchId,
    bool clearBranch = false,
    String? notes,
  }) {
    return CorporateEquipmentAsset(
      id: id,
      category: category ?? this.category,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      installationYear: clearYear
          ? null
          : (installationYear ?? this.installationYear),
      branchId: clearBranch ? null : (branchId ?? this.branchId),
      notes: notes ?? this.notes,
    );
  }
}

/// A maintenance requirement entry (step 5).
class CorporateMaintenanceRequirement {
  const CorporateMaintenanceRequirement({
    required this.id,
    this.serviceCategoryIds = const <String>[],
    this.serviceSubcategoryIds = const <String>[],
    this.requirementType = 'amc',
    this.frequency = 'asNeeded',
    this.description = '',
  });

  final String id;
  final List<String> serviceCategoryIds;
  final List<String> serviceSubcategoryIds;
  final String requirementType; // amc / regular / onDemand
  final String
  frequency; // monthly / quarterly / halfYearly / yearly / asNeeded
  final String description;

  CorporateMaintenanceRequirement copyWith({
    List<String>? serviceCategoryIds,
    List<String>? serviceSubcategoryIds,
    String? requirementType,
    String? frequency,
    String? description,
  }) {
    return CorporateMaintenanceRequirement(
      id: id,
      serviceCategoryIds: serviceCategoryIds ?? this.serviceCategoryIds,
      serviceSubcategoryIds:
          serviceSubcategoryIds ?? this.serviceSubcategoryIds,
      requirementType: requirementType ?? this.requirementType,
      frequency: frequency ?? this.frequency,
      description: description ?? this.description,
    );
  }
}

/// Everything captured during the corporate customer registration wizard.
class CorporateCustomerRegistrationData {
  const CorporateCustomerRegistrationData({
    this.company = const CorporateCustomerProfile(),
    this.authorizedPerson = const CorporateAuthorizedRepresentative(),
    this.branches = const <CorporateBranch>[],
    this.equipment = const <CorporateEquipmentAsset>[],
    this.requirements = const <CorporateMaintenanceRequirement>[],
    this.kyc = const CorporateKycDetails(),
  });

  final CorporateCustomerProfile company;
  final CorporateAuthorizedRepresentative authorizedPerson;
  final List<CorporateBranch> branches;
  final List<CorporateEquipmentAsset> equipment;
  final List<CorporateMaintenanceRequirement> requirements;
  final CorporateKycDetails kyc;

  CorporateKycStatus get kycStatus => kyc.status;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'company': <String, dynamic>{
        'registeredName': company.registeredName,
        'displayName': company.displayName,
        'companyType': company.companyType.name,
        'industry': company.industry,
        'yearOfEstablishment': company.yearOfEstablishment,
        'website': company.website,
        'description': company.description,
      },
      'authorizedPerson': <String, dynamic>{
        'fullName': authorizedPerson.fullName,
        'designation': authorizedPerson.designation.name,
        'verifiedMobile': authorizedPerson.verifiedMobile,
        'verifiedEmail': authorizedPerson.verifiedEmail,
        'alternateContact': authorizedPerson.alternateContact,
      },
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
      'equipment': equipment
          .map(
            (e) => <String, dynamic>{
              'id': e.id,
              'category': e.category,
              'name': e.name,
              'quantity': e.quantity,
              'brand': e.brand,
              'model': e.model,
              'installationYear': e.installationYear,
              'branchId': e.branchId,
              'notes': e.notes,
            },
          )
          .toList(),
      'requirements': requirements
          .map(
            (r) => <String, dynamic>{
              'id': r.id,
              'serviceCategoryIds': r.serviceCategoryIds,
              'serviceSubcategoryIds': r.serviceSubcategoryIds,
              'requirementType': r.requirementType,
              'frequency': r.frequency,
              'description': r.description,
            },
          )
          .toList(),
      'kyc': <String, dynamic>{
        'companyPan': kyc.companyPan,
        'gstin': kyc.gstin,
      },
    };
  }

  factory CorporateCustomerRegistrationData.fromJson(
    Map<String, dynamic> json,
  ) {
    final companyJson = json['company'];
    final company = companyJson is Map<String, dynamic>
        ? CorporateCustomerProfile(
            registeredName: (companyJson['registeredName'] as String?) ?? '',
            displayName: (companyJson['displayName'] as String?) ?? '',
            companyType: CorporateCompanyType.values.firstWhere(
              (value) => value.name == companyJson['companyType'],
              orElse: () => CorporateCompanyType.privateLimited,
            ),
            industry: (companyJson['industry'] as String?) ?? '',
            yearOfEstablishment: (companyJson['yearOfEstablishment'] as num?)
                ?.toInt(),
            website: (companyJson['website'] as String?) ?? '',
            description: (companyJson['description'] as String?) ?? '',
          )
        : const CorporateCustomerProfile();

    final personJson = json['authorizedPerson'];
    final person = personJson is Map<String, dynamic>
        ? CorporateAuthorizedRepresentative(
            fullName: (personJson['fullName'] as String?) ?? '',
            designation: CorporateAuthorizedDesignation.values.firstWhere(
              (value) => value.name == personJson['designation'],
              orElse: () => CorporateAuthorizedDesignation.owner,
            ),
            verifiedMobile: personJson['verifiedMobile'] as String?,
            verifiedEmail: personJson['verifiedEmail'] as String?,
            alternateContact: (personJson['alternateContact'] as String?) ?? '',
          )
        : const CorporateAuthorizedRepresentative();

    final branches = <CorporateBranch>[];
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
            CorporateBranch(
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

    final equipment = <CorporateEquipmentAsset>[];
    final rawEquipment = json['equipment'];
    if (rawEquipment is List) {
      for (final item in rawEquipment) {
        if (item is Map<String, dynamic>) {
          equipment.add(
            CorporateEquipmentAsset(
              id: (item['id'] as String?) ?? 'asset_${equipment.length}',
              category: (item['category'] as String?) ?? '',
              name: (item['name'] as String?) ?? '',
              quantity: (item['quantity'] as num?)?.toInt() ?? 1,
              brand: (item['brand'] as String?) ?? '',
              model: (item['model'] as String?) ?? '',
              installationYear: (item['installationYear'] as num?)?.toInt(),
              branchId: item['branchId'] as String?,
              notes: (item['notes'] as String?) ?? '',
            ),
          );
        }
      }
    }

    final requirements = <CorporateMaintenanceRequirement>[];
    final rawRequirements = json['requirements'];
    if (rawRequirements is List) {
      for (final item in rawRequirements) {
        if (item is Map<String, dynamic>) {
          requirements.add(
            CorporateMaintenanceRequirement(
              id: (item['id'] as String?) ?? 'req_${requirements.length}',
              serviceCategoryIds:
                  (item['serviceCategoryIds'] as List?)
                      ?.map((value) => value.toString())
                      .toList() ??
                  const <String>[],
              serviceSubcategoryIds:
                  (item['serviceSubcategoryIds'] as List?)
                      ?.map((value) => value.toString())
                      .toList() ??
                  const <String>[],
              requirementType: (item['requirementType'] as String?) ?? 'amc',
              frequency: (item['frequency'] as String?) ?? 'asNeeded',
              description: (item['description'] as String?) ?? '',
            ),
          );
        }
      }
    }

    final rawKyc = json['kyc'];
    final kyc = rawKyc is Map<String, dynamic>
        ? CorporateKycDetails(
            companyPan: (rawKyc['companyPan'] as String?) ?? '',
            gstin: (rawKyc['gstin'] as String?) ?? '',
          )
        : const CorporateKycDetails();

    return CorporateCustomerRegistrationData(
      company: company,
      authorizedPerson: person,
      branches: branches,
      equipment: equipment,
      requirements: requirements,
      kyc: kyc,
    );
  }
}
