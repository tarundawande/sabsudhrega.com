/// Lightweight, API-agnostic models for customer-side professional discovery.
///
/// These models deliberately mirror the shape a future Sabsudhrega catalogue /
/// recommendation API is expected to return, so the demo repository below can
/// be swapped for a real implementation without touching any UI.
library;

enum ProfessionalAccountType { individualTechnician, serviceProviderCompany }

class CustomerProfessional {
  const CustomerProfessional({
    required this.id,
    required this.name,
    required this.accountType,
    this.verified = false,
    this.rating,
    this.reviewCount,
    this.experienceYears,
    this.services = const <String>[],
    this.location,
    this.distanceKm,
    this.completedJobs,
    this.radiusKm = 10,
    this.branchDistances = const {},
    this.teamSize,
    this.available = true,
    this.active = true,
    this.imageUrl,
    this.isDemo = false,
  });

  final String id;
  final String name;
  final ProfessionalAccountType accountType;
  final bool verified;
  final double? rating;
  final int? reviewCount;
  final int? experienceYears;
  final List<String> services;
  final String? location;
  final double? distanceKm;
  final int? completedJobs;
  final double radiusKm;
  final Map<String, double> branchDistances;
  final int? teamSize;
  final bool available, active;
  CustomerProfessional withRating(double? average, int count) =>
      CustomerProfessional(
        id: id,
        name: name,
        accountType: accountType,
        verified: verified,
        rating: average,
        reviewCount: count,
        experienceYears: experienceYears,
        services: services,
        location: location,
        imageUrl: imageUrl,
        distanceKm: distanceKm,
        completedJobs: completedJobs,
        isDemo: isDemo,
        radiusKm: radiusKm,
        branchDistances: branchDistances,
        teamSize: teamSize,
        available: available,
        active: active,
      );
  final String? imageUrl;
  final bool isDemo;
}

class WorkShowcaseItem {
  const WorkShowcaseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.professionalName,
    this.providerId,
    this.professionalType = ProfessionalAccountType.individualTechnician,
    this.imageUrl,
    this.beforeImageUrl,
    this.afterImageUrl,
    this.likes = 0,
    this.completedOn,
    this.titleHi,
    this.isDemo = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String professionalName;
  final String? providerId;
  final ProfessionalAccountType professionalType;
  final String? imageUrl;
  final String? beforeImageUrl;
  final String? afterImageUrl;
  final int likes;
  final DateTime? completedOn;
  final String? titleHi;
  final bool isDemo;
}
