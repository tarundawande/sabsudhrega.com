class TechnicianRequirement {
  const TechnicianRequirement({
    required this.id,
    required this.service,
    required this.summary,
    required this.location,
    required this.postedDate,
    this.urgency,
  });

  final String id;
  final String service;
  final String summary;
  final String location;
  final String postedDate;
  final String? urgency;

  TechnicianRequirement copyWith({String? status}) => this;
}

class TechnicianServiceRequest {
  const TechnicianServiceRequest({
    required this.id,
    required this.customerName,
    required this.service,
    required this.location,
    required this.requestedDate,
    required this.status,
  });

  final String id;
  final String customerName;
  final String service;
  final String location;
  final String requestedDate;
  final String status;
}

class TechnicianJob {
  const TechnicianJob({
    required this.id,
    required this.customerName,
    required this.service,
    required this.schedule,
    required this.location,
    required this.status,
  });

  final String id;
  final String customerName;
  final String service;
  final String schedule;
  final String location;
  final String status;

  TechnicianJob copyWith({String? status}) => TechnicianJob(
    id: id,
    customerName: customerName,
    service: service,
    schedule: schedule,
    location: location,
    status: status ?? this.status,
  );
}

class TechnicianService {
  const TechnicianService({
    required this.id,
    required this.category,
    required this.subcategory,
    this.experience = 0,
    this.description = '',
    this.active = true,
  });

  final String id;
  final String category;
  final String subcategory;
  final int experience;
  final String description;
  final bool active;

  TechnicianService copyWith({bool? active}) => TechnicianService(
    id: id,
    category: category,
    subcategory: subcategory,
    experience: experience,
    description: description,
    active: active ?? this.active,
  );
}

class TechnicianLocation {
  const TechnicianLocation({
    required this.id,
    required this.label,
    required this.state,
    required this.city,
    required this.area,
    required this.pincode,
    this.isPrimary = false,
    this.serviceRadiusKm = 10,
  });

  final String id;
  final String label;
  final String state;
  final String city;
  final String area;
  final String pincode;
  final bool isPrimary;

  final double serviceRadiusKm;

  String get display => '$area, $city, $state $pincode';

  TechnicianLocation copyWith({bool? isPrimary, double? serviceRadiusKm}) =>
      TechnicianLocation(
        id: id,
        label: label,
        state: state,
        city: city,
        area: area,
        pincode: pincode,
        isPrimary: isPrimary ?? this.isPrimary,
        serviceRadiusKm: serviceRadiusKm ?? this.serviceRadiusKm,
      );
}

class TechnicianPortfolioItem {
  const TechnicianPortfolioItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.date,
    this.mediaRefs = const <String>[],
    this.beforeAfter = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String? date;
  final List<String> mediaRefs;
  final bool beforeAfter;

  TechnicianPortfolioItem copyWith({
    List<String>? mediaRefs,
    bool? beforeAfter,
  }) => TechnicianPortfolioItem(
    id: id,
    title: title,
    category: category,
    description: description,
    date: date,
    mediaRefs: mediaRefs ?? this.mediaRefs,
    beforeAfter: beforeAfter ?? this.beforeAfter,
  );
}
