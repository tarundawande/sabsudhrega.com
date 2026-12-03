import 'customer_discovery_models.dart';

class PublicCopy {
  const PublicCopy(this.en, this.hi);
  final String en, hi;
  String text(String language) => language == 'hi' ? hi : en;
}

enum PublicPriceBasis { fixed, starting, inspection, quotation }

enum PublicReviewSort { newest, highest, lowest }

class PublicService {
  const PublicService({
    required this.id,
    required this.providerId,
    required this.title,
    required this.description,
    required this.scope,
    required this.inclusions,
    required this.exclusions,
    required this.priceBasis,
    this.amountInr,
    this.minutes,
    this.visitFeeInr,
    required this.warranty,
    required this.applicability,
    required this.amcEligible,
  });
  final String id, providerId;
  final PublicCopy title, description, scope, warranty, applicability;
  final List<PublicCopy> inclusions, exclusions;
  final PublicPriceBasis priceBasis;
  final int? amountInr, minutes, visitFeeInr;
  final bool amcEligible;
}

class PublicProject {
  const PublicProject({
    required this.id,
    required this.providerId,
    required this.serviceId,
    required this.title,
    required this.description,
    required this.category,
    required this.images,
    required this.completedOn,
    required this.locality,
    required this.duration,
    required this.equipment,
    required this.highlights,
    this.beforeImage,
    this.afterImage,
  });
  final String id, providerId, serviceId, locality;
  final PublicCopy title, description, category, duration, equipment;
  final List<String> images;
  final List<PublicCopy> highlights;
  final DateTime completedOn;
  final String? beforeImage, afterImage;
  bool get hasComparison => beforeImage != null && afterImage != null;
}

class PublicReview {
  const PublicReview({
    required this.id,
    required this.providerId,
    required this.serviceId,
    required this.author,
    required this.stars,
    required this.date,
    required this.comment,
    this.response,
    this.projectId,
    this.photos = const [],
  });
  final String id, providerId, serviceId, author;
  final String? projectId;
  final int stars;
  final DateTime date;
  final PublicCopy comment;
  final PublicCopy? response;
  final List<String> photos;
}

class PublicCredential {
  const PublicCredential(this.title, this.issuer, this.year);
  final PublicCopy title, issuer;
  final int year;
}

class PublicTeamRole {
  const PublicTeamRole(this.role, this.count);
  final PublicCopy role;
  final int count;
}

class ReviewSummary {
  ReviewSummary(Iterable<int> ratings) : counts = List<int>.filled(5, 0) {
    for (final rating in ratings) {
      if (rating >= 1 && rating <= 5) counts[rating - 1]++;
    }
  }
  final List<int> counts;
  int get total => counts.fold(0, (a, b) => a + b);
  double? get average => total == 0
      ? null
      : List.generate(5, (i) => (i + 1) * counts[i]).fold(0, (a, b) => a + b) /
            total;
}

class PublicProfessionalProfile {
  const PublicProfessionalProfile({
    required this.identity,
    required this.about,
    required this.availability,
    required this.languages,
    required this.credentials,
    required this.services,
    required this.projects,
    required this.reviews,
    required this.teamRoles,
    required this.branches,
    required this.coverImage,
  });
  final CustomerProfessional identity;
  final PublicCopy about, availability;
  final List<PublicCopy> languages;
  final List<PublicCredential> credentials;
  final List<PublicService> services;
  final List<PublicProject> projects;
  final List<PublicReview> reviews;
  final List<PublicTeamRole> teamRoles;
  final List<PublicCopy> branches;
  final String? coverImage;
  bool get isCompany =>
      identity.accountType == ProfessionalAccountType.serviceProviderCompany;
  int get teamSize => teamRoles.fold(0, (sum, r) => sum + r.count);
  ReviewSummary get reviewSummary => ReviewSummary(reviews.map((r) => r.stars));
  PublicService? service(String id) => services
      .where((s) => s.id == id && s.providerId == identity.id)
      .firstOrNull;
  PublicProject? project(String id) => projects
      .where(
        (p) =>
            p.id == id &&
            p.providerId == identity.id &&
            service(p.serviceId) != null,
      )
      .firstOrNull;
  List<PublicReview> filteredReviews({
    int? stars,
    PublicReviewSort sort = PublicReviewSort.newest,
  }) {
    final list = reviews
        .where(
          (r) =>
              (stars == null || r.stars == stars) &&
              r.providerId == identity.id,
        )
        .toList();
    list.sort((a, b) {
      if (sort != PublicReviewSort.newest) {
        final v = sort == PublicReviewSort.highest
            ? b.stars.compareTo(a.stars)
            : a.stars.compareTo(b.stars);
        if (v != 0) return v;
      }
      final date = b.date.compareTo(a.date);
      return date != 0 ? date : a.id.compareTo(b.id);
    });
    return list;
  }
}

PublicCopy publicTrade(String name) => PublicCopy(
  name,
  const {
        'AC Repair': 'AC मरम्मत',
        'Electrical': 'इलेक्ट्रिकल',
        'Plumbing': 'प्लंबिंग',
        'RO Purifier': 'RO प्यूरिफ़ायर',
        'Refrigerator': 'फ़्रिज',
        'Washing Machine': 'वॉशिंग मशीन',
        'CCTV Installation': 'CCTV इंस्टॉलेशन',
        'Painting': 'पेंटिंग',
        'Carpentry': 'बढ़ईगीरी',
        'Home Cleaning': 'घर की सफ़ाई',
        'Pest Control': 'कीट नियंत्रण',
        'Solar Installation': 'सोलर इंस्टॉलेशन',
        'Lift Maintenance': 'लिफ़्ट रखरखाव',
        'Fire Safety': 'अग्नि सुरक्षा',
        'Commercial HVAC': 'व्यावसायिक HVAC',
        'Facility Management': 'सुविधा प्रबंधन',
        'Industrial Maintenance': 'औद्योगिक रखरखाव',
        'Generator Service': 'जनरेटर सर्विस',
        'Waterproofing': 'वॉटरप्रूफ़िंग',
        'False Ceiling': 'फ़ॉल्स सीलिंग',
        'Interior Design': 'इंटीरियर डिज़ाइन',
        'Glass Work': 'काँच का काम',
        'Security Systems': 'सुरक्षा प्रणालियाँ',
        'Networking': 'नेटवर्किंग',
        'Office Relocation': 'ऑफ़िस स्थानांतरण',
        'Gardening': 'बागवानी',
        'Kitchen Repair': 'रसोई मरम्मत',
      }[name] ??
      name,
);
