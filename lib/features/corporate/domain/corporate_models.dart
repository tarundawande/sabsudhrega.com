class AmcContract {
  const AmcContract({
    required this.id,
    required this.provider,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.coveredServices = const <String>[],
  });

  final String id;
  final String provider;
  final String type;
  final String startDate;
  final String endDate;
  final String status;
  final List<String> coveredServices;
}

class CorporateEquipment {
  const CorporateEquipment({
    required this.id,
    required this.name,
    required this.brand,
    required this.model,
    required this.assetId,
    required this.location,
    required this.installationDate,
    required this.coverage,
  });

  final String id;
  final String name;
  final String brand;
  final String model;
  final String assetId;
  final String location;
  final String installationDate;
  final String coverage;
}

class CorporateTicket {
  const CorporateTicket({
    required this.id,
    required this.title,
    required this.equipment,
    required this.provider,
    required this.createdDate,
    required this.status,
    this.description = '',
  });

  final String id;
  final String title;
  final String equipment;
  final String provider;
  final String createdDate;
  final String status;
  final String description;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'equipment': equipment,
    'provider': provider,
    'createdDate': createdDate,
    'status': status,
    'description': description,
  };

  factory CorporateTicket.fromJson(Map<String, dynamic> json) {
    return CorporateTicket(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      equipment: json['equipment'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      createdDate: json['createdDate'] as String? ?? '',
      status: json['status'] as String? ?? 'Open',
      description: json['description'] as String? ?? '',
    );
  }
}

class CorporateInvoice {
  const CorporateInvoice({
    required this.id,
    required this.provider,
    required this.date,
    required this.amount,
    required this.status,
    this.related,
  });

  final String id;
  final String provider;
  final String date;
  final String amount;
  final String status;
  final String? related;
}

class CorporateProvider {
  const CorporateProvider({
    required this.id,
    required this.name,
    this.verified = false,
    this.contractSummary = '',
    this.location = '',
    this.services = const <String>[],
    this.availability = '',
  });

  final String id;
  final String name;
  final bool verified;
  final String contractSummary;
  final String location;
  final List<String> services;
  final String availability;
}

class CorporateBranch {
  const CorporateBranch({
    required this.id,
    required this.name,
    required this.address,
    this.contactPerson,
  });

  final String id;
  final String name;
  final String address;
  final String? contactPerson;
}

class CorporateInvitation {
  const CorporateInvitation({
    required this.id,
    required this.provider,
    required this.status,
  });

  final String id;
  final String provider;
  final String status;
}
