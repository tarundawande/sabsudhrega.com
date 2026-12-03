import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';
import 'package:sabsudhrega_frontend/features/demo_data/demo_data_store.dart';

import '../domain/public_profile_models.dart';
import 'public_professional_repository.dart';

/// Repository boundary for customer-side professional discovery.
///
/// The UI depends only on this interface; the demo implementation below can be
/// replaced by the real Sabsudhrega recommendation/portfolio API later.
abstract class CustomerDiscoveryRepository {
  Future<List<CustomerProfessional>> loadRecommendedProfessionals();
  Future<List<WorkShowcaseItem>> loadWorkShowcase();

  void close() {}
}

const localLeadProfessionals = [
  CustomerProfessional(
    id: 'local-electric-a',
    name: 'Deccan Electrical',
    accountType: ProfessionalAccountType.individualTechnician,
    services: ['Electrical'],
    location: 'Pune',
    distanceKm: 2,
    isDemo: true,
  ),
  CustomerProfessional(
    id: 'local-electric-b',
    name: 'Pune Repair Partner',
    accountType: ProfessionalAccountType.individualTechnician,
    services: ['Electrical'],
    location: 'Pune',
    distanceKm: 1,
    isDemo: true,
  ),
];

/// Clearly labelled demo/sample implementation used until the real
/// recommendation and portfolio APIs are available.
class DemoCustomerDiscoveryRepository implements CustomerDiscoveryRepository {
  const DemoCustomerDiscoveryRepository();

  @override
  Future<List<CustomerProfessional>> loadRecommendedProfessionals() async {
    final data = DemoDataStore.snapshot;
    final technicians = data.technicians.take(24).map((row) {
      final summary = ReviewSummary(
        data.reviews
            .where((r) => r['providerId'] == row['id'])
            .map((r) => (r['rating'] as num).toInt()),
      );
      final skills = (row['skills'] as List<dynamic>).cast<String>();
      return CustomerProfessional(
        id: row['id'] as String,
        name: row['name'] as String,
        accountType: ProfessionalAccountType.individualTechnician,
        verified: true,
        rating: summary.average,
        reviewCount: summary.total,
        experienceYears: row['experienceYears'] as int,
        services: skills,
        location: row['city'] as String,
        imageUrl: _portraits[row['id']],
        available: row['availability'] != 'Busy today',
        distanceKm: 1.5 + (row['completedJobs'] as int) % 8,
        completedJobs: row['completedJobs'] as int,
        isDemo: true,
      );
    });
    final companies = data.companies.take(10).map((row) {
      final summary = ReviewSummary(
        data.reviews
            .where((r) => r['providerId'] == row['id'])
            .map((r) => (r['rating'] as num).toInt()),
      );
      return CustomerProfessional(
        id: row['id'] as String,
        name: row['name'] as String,
        accountType: ProfessionalAccountType.serviceProviderCompany,
        verified: true,
        rating: summary.average,
        reviewCount: summary.total,
        experienceYears: 5 + (row['branches'] as int),
        teamSize: 4 + int.parse((row['id'] as String).split('-').last) % 5,
        branchDistances: {
          row['city'] as String: 2.0 + (row['branches'] as int),
          if (row['id'] == 'company-3') 'Pune': 4.0,
        },
        services: <String>[
          (row['description'] as String)
              .replaceFirst('Fictional ', '')
              .replaceFirst(' provider for demo browsing.', ''),
        ],
        location: row['city'] as String,
        distanceKm: 2.0 + (row['branches'] as int),
        completedJobs: 220 + (row['branches'] as int) * 60,
        isDemo: true,
      );
    });
    return <CustomerProfessional>[...technicians, ...companies];
  }

  @override
  Future<List<WorkShowcaseItem>> loadWorkShowcase() async {
    return [
      for (final p in await loadRecommendedProfessionals())
        for (final w
            in const DemoPublicProfessionalRepository()
                .buildProfile(p)
                .projects)
          if (w.images.isNotEmpty)
            WorkShowcaseItem(
              id: w.id,
              title: w.title.en,
              titleHi: w.title.hi,
              category: w.category.en,
              description: w.description.en,
              professionalName: p.name,
              providerId: p.id,
              professionalType: p.accountType,
              imageUrl: w.images.first,
              completedOn: w.completedOn,
              isDemo: true,
            ),
    ]..sort((a, b) => b.completedOn!.compareTo(a.completedOn!));
  }

  @override
  void close() {}
}

const _portraits = <String, String>{
  'technician-1': 'assets/images/demo_portrait_220453.jpg',
  'technician-2': 'assets/images/demo_portrait_774909.jpg',
  'technician-3': 'assets/images/demo_portrait_2379004.jpg',
  'technician-4': 'assets/images/demo_portrait_1239291.jpg',
  'technician-5': 'assets/images/demo_portrait_614810.jpg',
  'technician-6': 'assets/images/demo_portrait_415829.jpg',
};
