import 'package:shared_preferences/shared_preferences.dart';

import '../../demo_data/demo_data_store.dart';
import '../../auth/data/demo_session_store.dart';
import '../../auth/data/technician_registration_repository.dart';
import '../domain/customer_discovery_models.dart';
import '../domain/public_profile_models.dart';
import 'customer_discovery_repository.dart';
import '../../technician/data/technician_repository.dart';
import '../../technician/domain/technician_models.dart';
import '../../company/data/company_local_repository.dart';
import '../../company/domain/company_local_models.dart';
import '../../auth/data/company_registration_repository.dart';

abstract class PublicProfessionalRepository {
  Future<PublicProfessionalProfile?> find(String providerId);
}

/// Customer-only public projection. No private profile, workforce, GST number,
/// bank, identity document or contact fields are read from any role repository.
class DemoPublicProfessionalRepository implements PublicProfessionalRepository {
  const DemoPublicProfessionalRepository();
  @override
  Future<PublicProfessionalProfile?> find(String providerId) async {
    final people = await const DemoCustomerDiscoveryRepository()
        .loadRecommendedProfessionals();
    var person = [
      ...people,
      ...localLeadProfessionals,
    ].where((p) => p.id == providerId).firstOrNull;
    var portfolio = const <TechnicianPortfolioItem>[];
    var technicianServices = const <TechnicianService>[];
    var companyProjects = const <CompanyPortfolioProject>[];
    final session = await DemoSessionStore.load();
    if (person == null && providerId.startsWith('local-company-')) {
      final registration = await const CompanyRegistrationRepository()
          .byAccount(providerId);
      if (registration != null) {
        final data = registration.data;
        final branch =
            data.branches.where((item) => item.isPrimary).firstOrNull ??
            data.branches.firstOrNull;
        person = CustomerProfessional(
          id: providerId,
          name: data.company.displayName.isNotEmpty
              ? data.company.displayName
              : data.company.registeredName,
          accountType: ProfessionalAccountType.serviceProviderCompany,
          services: data.selectedCategoryIds,
          location: branch?.address?.city,
          radiusKm: 25,
          isDemo: true,
        );
      }
    }
    final scopedProvider = await _scopedTechnicianProvider(session?.id);
    if (person == null && scopedProvider == providerId) {
      final locations = await const DemoTechnicianRepository().loadLocations();
      final primary = locations
          .where((location) => location.isPrimary)
          .firstOrNull;
      person = CustomerProfessional(
        id: providerId,
        name: session?.displayName ?? 'Technician',
        accountType: ProfessionalAccountType.individualTechnician,
        services: const [],
        location: primary?.city,
        radiusKm: primary?.serviceRadiusKm ?? 10,
        isDemo: true,
      );
    }
    if (person == null) return null;
    if (person.accountType == ProfessionalAccountType.individualTechnician &&
        scopedProvider == providerId) {
      final repository = const DemoTechnicianRepository();
      portfolio = await repository.loadPortfolio();
      technicianServices = await repository.loadServices();
    }
    if (person.accountType == ProfessionalAccountType.serviceProviderCompany &&
        providerId.startsWith('local-company-')) {
      companyProjects =
          (await CompanyLocalRepository(companyId: providerId).loadPortfolio())
              .where(
                (project) => project.status == CompanyPortfolioStatus.published,
              )
              .toList();
    }
    return buildProfile(
      person,
      portfolio: portfolio,
      technicianServices: technicianServices,
      companyProjects: companyProjects,
    );
  }

  Future<String?> _scopedTechnicianProvider(String? accountId) async {
    if (accountId == null || accountId == 'demo_technician') {
      return 'technician-2';
    }
    final record = await const TechnicianRegistrationRepository().byAccount(
      accountId,
    );
    return record?.providerId;
  }

  PublicProfessionalProfile buildProfile(
    CustomerProfessional person, {
    List<TechnicianPortfolioItem> portfolio = const [],
    List<TechnicianService> technicianServices = const [],
    List<CompanyPortfolioProject> companyProjects = const [],
  }) {
    final providerId = person.id;
    final n = int.tryParse(providerId.split('-').last) ?? 1;
    final company =
        person.accountType == ProfessionalAccountType.serviceProviderCompany;
    final activeTechnicianServices = technicianServices
        .where((service) => service.active)
        .toList();
    final trades = activeTechnicianServices.isNotEmpty
        ? activeTechnicianServices
              .map((service) => service.subcategory)
              .toList()
        : person.services.isEmpty
        ? ['General service']
        : person.services;
    final services = <PublicService>[];
    for (final trade in trades) {
      final copy = publicTrade(trade);
      final subjectEn = trade == 'AC Repair' ? 'AC' : copy.en;
      final subjectHi = trade == 'AC Repair' ? 'AC' : copy.hi;
      final slug = trade.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
      for (var i = 0; i < 4; i++) {
        final kind = PublicPriceBasis.values[[2, 1, 3, 0][i]];
        final suffix = [
          const PublicCopy('inspection', 'जाँच'),
          const PublicCopy('preventive care', 'निवारक देखभाल'),
          const PublicCopy('installation assessment', 'इंस्टॉलेशन आकलन'),
          const PublicCopy('safety check', 'सुरक्षा जाँच'),
        ][i];
        final amc = [
          'AC Repair',
          'Electrical',
          'Plumbing',
          'Commercial HVAC',
          'Generator Service',
          'Facility Management',
        ].contains(trade);
        services.add(
          PublicService(
            id: '$providerId:service:$slug:$i',
            providerId: providerId,
            title: PublicCopy(
              '$subjectEn ${suffix.en}',
              '$subjectHi ${suffix.hi}',
            ),
            description: PublicCopy(
              'A scoped ${suffix.en} visit for $subjectEn equipment, with findings explained before any extra work.',
              '${copy.hi} के लिए ${suffix.hi} विज़िट। अतिरिक्त काम से पहले जाँच के नतीजे और खर्च बताए जाएँगे।',
            ),
            scope: PublicCopy(
              'Inspect the $subjectEn system, record the issue and agree on the next step.',
              '${copy.hi} प्रणाली की जाँच, समस्या का रिकॉर्ड और अगले कदम पर सहमति।',
            ),
            inclusions: [
              const PublicCopy(
                'Condition check and clear findings',
                'स्थिति की जाँच और स्पष्ट निष्कर्ष',
              ),
              PublicCopy(
                i == 1
                    ? 'Routine cleaning and function test'
                    : 'Function and safety test',
                i == 1
                    ? 'नियमित सफ़ाई और कार्य परीक्षण'
                    : 'कार्य और सुरक्षा परीक्षण',
              ),
              const PublicCopy(
                'Work-area cleanup and care advice',
                'काम की जगह की सफ़ाई और देखभाल की सलाह',
              ),
            ],
            exclusions: const [
              PublicCopy(
                'Replacement parts, major repairs and additional units',
                'बदले जाने वाले पुर्ज़े, बड़ी मरम्मत और अतिरिक्त इकाइयाँ',
              ),
              PublicCopy(
                'Any extra work requires a separate agreed quote',
                'अतिरिक्त काम के लिए अलग स्वीकृत कोटेशन आवश्यक',
              ),
            ],
            priceBasis: kind,
            amountInr: kind == PublicPriceBasis.quotation
                ? null
                : (i == 0
                          ? 299
                          : i == 1
                          ? 699
                          : 499) +
                      (n % 3) * 50,
            minutes: i == 2
                ? null
                : i == 1
                ? 90
                : 45,
            visitFeeInr: i == 0
                ? 0
                : i == 2
                ? 199
                : null,
            warranty: i == 0
                ? const PublicCopy(
                    'Inspection only; no repair warranty.',
                    'केवल जाँच; मरम्मत वारंटी नहीं।',
                  )
                : const PublicCopy(
                    'Sample: 30-day workmanship cover on the agreed scope; parts follow supplier terms. Confirm in the quote.',
                    'नमूना: तय काम पर 30 दिन की कार्य वारंटी; पुर्ज़ों पर आपूर्तिकर्ता की शर्तें। कोटेशन में पुष्टि करें।',
                  ),
            applicability: company
                ? const PublicCopy(
                    'Residential and commercial; confirm site suitability',
                    'आवासीय और व्यावसायिक; स्थल की उपयुक्तता की पुष्टि करें',
                  )
                : const PublicCopy(
                    'Residential and small offices',
                    'घर और छोटे ऑफ़िस',
                  ),
            amcEligible: amc,
          ),
        );
      }
    }
    final data = DemoDataStore.snapshot;
    final owned = data.work
        .where((w) => w['providerId'] == providerId)
        .toList();
    final photos = _media(trades.first);
    final projects = <PublicProject>[];
    for (final project in companyProjects) {
      final before = project.media.where((media) => media.before).firstOrNull;
      final after = project.media.where((media) => media.after).firstOrNull;
      projects.add(
        PublicProject(
          id: project.id,
          providerId: providerId,
          serviceId: '$providerId:company-project:${project.id}',
          title: PublicCopy(project.title, project.title),
          description: PublicCopy(
            '${project.description} This is a local illustrative publication.',
            '${project.description} यह स्थानीय सांकेतिक प्रकाशन है।',
          ),
          category: PublicCopy(project.category, project.category),
          images: [for (final media in project.media) media.name],
          beforeImage: before?.name,
          afterImage: after?.name,
          completedOn: DateTime.now(),
          locality: project.location,
          duration: const PublicCopy(
            'Company project record',
            'कंपनी प्रोजेक्ट रिकॉर्ड',
          ),
          equipment: const PublicCopy(
            'See project details',
            'प्रोजेक्ट विवरण देखें',
          ),
          highlights: const [
            PublicCopy(
              'Published local demo record',
              'प्रकाशित स्थानीय डेमो रिकॉर्ड',
            ),
          ],
        ),
      );
    }
    // Two curated, explicitly fictional projects; existing owner IDs are reused
    // where available. Never fill with a different provider's record.
    for (var i = projects.length; i < 2; i++) {
      final row = i < owned.length ? owned[i] : null;
      final service = services[i == 0 ? 1 : 3];
      final trade = publicTrade(trades.first);
      projects.add(
        PublicProject(
          id: row?['id'] as String? ?? '$providerId:project:$i',
          providerId: providerId,
          serviceId: service.id,
          title: PublicCopy(
            trades.first == 'AC Repair' || trades.first == 'Commercial HVAC'
                ? (i == 0
                      ? 'Home cooling tune-up'
                      : 'Office cooling maintenance')
                : '${i == 0 ? 'Home' : 'Office'} ${trade.en.toLowerCase()} care',
            '${i == 0 ? 'घर' : 'ऑफ़िस'} की ${trade.hi} देखभाल',
          ),
          description: PublicCopy(
            '${person.name} inspected the system, completed the agreed sample care tasks and explained the final checks. This is a fictional project with illustrative stock photography.',
            '${person.name} ने प्रणाली की जाँच की, तय नमूना काम पूरा किया और अंतिम परीक्षण समझाया। यह सांकेतिक स्टॉक फ़ोटो वाला काल्पनिक प्रोजेक्ट है।',
          ),
          category: trade,
          images: photos,
          completedOn:
              DateTime.tryParse(row?['completedOn'] as String? ?? '') ??
              DateTime(2026, 10, 12 + i),
          locality: person.location ?? 'Demo city',
          duration: PublicCopy(
            i == 0 ? '2 hours' : 'Half a day',
            i == 0 ? '2 घंटे' : 'आधा दिन',
          ),
          equipment: PublicCopy(
            _equipment(trades.first),
            '${trade.hi} के जाँच उपकरण, सुरक्षा किट और स्वीकृत पुर्ज़े',
          ),
          highlights: const [
            PublicCopy(
              'Issue documented before work began',
              'काम से पहले समस्या का रिकॉर्ड',
            ),
            PublicCopy(
              'Care steps and final checks explained',
              'देखभाल के कदम और अंतिम जाँच समझाई गई',
            ),
            PublicCopy(
              'Clean handover and maintenance advice',
              'साफ़ हैंडओवर और रखरखाव की सलाह',
            ),
          ],
        ),
      );
    }
    if (portfolio.isNotEmpty) {
      projects
        ..clear()
        ..addAll([
          for (final (i, item) in portfolio.indexed)
            PublicProject(
              id: item.id,
              providerId: providerId,
              serviceId: services[i % services.length].id,
              title: PublicCopy(item.title, item.title),
              description: PublicCopy(
                '${item.description} Demo portfolio entry; media is illustrative until reviewed.',
                '${item.description} डेमो पोर्टफोलियो प्रविष्टि; मीडिया समीक्षा तक सांकेतिक है।',
              ),
              category: publicTrade(item.category),
              images: _media(item.category),
              completedOn:
                  DateTime.tryParse(item.date ?? '') ??
                  DateTime(2026, 10, 1).add(Duration(days: i)),
              locality: person.location ?? 'Demo city',
              duration: const PublicCopy('As agreed', 'सहमति के अनुसार'),
              equipment: PublicCopy(
                _equipment(item.category),
                'सुरक्षा किट और स्वीकृत उपकरण',
              ),
              highlights: const [
                PublicCopy(
                  'Work scope recorded by the technician',
                  'तकनीशियन द्वारा काम का दायरा दर्ज',
                ),
                PublicCopy(
                  'Illustrative demo portfolio entry',
                  'सांकेतिक डेमो पोर्टफोलियो प्रविष्टि',
                ),
              ],
            ),
        ]);
    }
    final reviews = <PublicReview>[];
    for (final row in data.reviews.where(
      (r) => r['providerId'] == providerId,
    )) {
      final id = row['id'] as String;
      final index = int.tryParse(id.split('-').last) ?? 1;
      final project = projects.where((p) => p.id == row['workId']).firstOrNull;
      final service = project == null
          ? services.first
          : services.firstWhere((s) => s.id == project.serviceId);
      reviews.add(
        PublicReview(
          id: id,
          providerId: providerId,
          serviceId: service.id,
          author:
              'Demo customer ${(row['customerId'] as String).split('-').last}',
          stars: (row['rating'] as num).toInt(),
          date: DateTime(2026, 9, 1).add(Duration(days: index % 70)),
          comment: PublicCopy(
            '${row['text']} ${_reviewDetail(index).en} Service: ${publicTrade(trades.first).en}.',
            '${_reviewDetail(index).hi} सेवा: ${publicTrade(trades.first).hi}।',
          ),
          response: index % 3 == 0
              ? const PublicCopy(
                  'Thank you for the sample feedback. Please keep the care notes for your next visit.',
                  'नमूना प्रतिक्रिया के लिए धन्यवाद। अगली विज़िट के लिए देखभाल के नोट सुरक्षित रखें।',
                )
              : null,
          projectId: project?.id,
          photos: (index % 2 == 0 || company) && project != null
              ? project.images.take(1).toList()
              : const [],
        ),
      );
    }
    return PublicProfessionalProfile(
      identity: person,
      about: company
          ? PublicCopy(
              '${person.name} is a fictional ${publicTrade(trades.first).en.toLowerCase()} team serving ${person.location}. A coordinator scopes each visit, assigns the appropriate trade and shares work notes for homes and small businesses.',
              '${person.name}, ${person.location} की एक काल्पनिक ${publicTrade(trades.first).hi} टीम है। समन्वयक विज़िट का दायरा तय करता है, उचित विशेषज्ञ चुनता है और घरों व छोटे व्यवसायों के लिए काम के नोट साझा करता है।',
            )
          : PublicCopy(
              '${person.name} focuses on ${trades.map((t) => publicTrade(t).en.toLowerCase()).join(' and ')} in ${person.location}. The sample approach is to diagnose first, explain options and leave clear care notes.',
              '${person.name}, ${person.location} में ${trades.map((t) => publicTrade(t).hi).join(' और ')} पर काम करते हैं। नमूना तरीका है: पहले जाँच, फिर विकल्प समझाना और देखभाल के स्पष्ट नोट देना।',
            ),
      availability: const PublicCopy(
        'Demo hours 9 am–6 pm · Request a slot; availability is not live',
        'डेमो समय सुबह 9–शाम 6 · स्लॉट का अनुरोध करें; लाइव उपलब्धता नहीं',
      ),
      languages: const [
        PublicCopy('Hindi', 'हिन्दी'),
        PublicCopy('English', 'अंग्रेज़ी'),
      ],
      credentials: [
        PublicCredential(
          company
              ? const PublicCopy(
                  'Sample public business capability statement',
                  'नमूना सार्वजनिक व्यवसाय क्षमता विवरण',
                )
              : PublicCopy(
                  '${publicTrade(trades.first).en} skills training',
                  '${publicTrade(trades.first).hi} कौशल प्रशिक्षण',
                ),
          const PublicCopy(
            'Fictional training record • not verified',
            'काल्पनिक प्रशिक्षण रिकॉर्ड • सत्यापित नहीं',
          ),
          2022,
        ),
      ],
      services: services,
      projects: projects,
      reviews: reviews,
      teamRoles: company
          ? [
              PublicTeamRole(
                const PublicCopy('Service specialists', 'सेवा विशेषज्ञ'),
                3 + n % 5,
              ),
              const PublicTeamRole(
                PublicCopy('Customer coordinator', 'ग्राहक समन्वयक'),
                1,
              ),
            ]
          : const [],
      branches: company
          ? [
              for (final city in person.branchDistances.keys.where(
                (c) => c != person.location,
              ))
                PublicCopy('$city · Service branch', '$city · सेवा शाखा'),
              for (
                var i = 0;
                i <
                    (data.companies.firstWhere(
                          (row) => row['id'] == providerId,
                        )['branches']
                        as int);
                i++
              )
                PublicCopy(
                  '${person.location} · Service zone ${i + 1}',
                  '${person.location} · सेवा ज़ोन ${i + 1}',
                ),
            ]
          : const [],
      coverImage: company ? photos.firstOrNull : null,
    );
  }
}

List<String> _media(String trade) {
  if (trade == 'AC Repair' || trade == 'Commercial HVAC') {
    return [
      'assets/images/phase1b_work_5463584.jpg',
      'assets/images/categories/ac.jpg',
    ];
  }
  if (trade == 'Electrical' || trade == 'Solar Installation') {
    return ['assets/images/categories/electrical.jpg'];
  }
  if (trade == 'Plumbing' || trade == 'RO Purifier') {
    return ['assets/images/categories/plumbing.jpg'];
  }
  if (trade == 'CCTV Installation' ||
      trade == 'Networking' ||
      trade == 'Security Systems') {
    return ['assets/images/categories/it.jpg'];
  }
  return []; // No unrelated photography to fill unsupported trade portfolios.
}

String _equipment(String trade) => switch (trade) {
  'AC Repair' ||
  'Commercial HVAC' => 'Airflow meter, pressure gauge, cleaning kit',
  'Electrical' ||
  'Solar Installation' => 'Multimeter, insulation tester, safety kit',
  'Plumbing' ||
  'RO Purifier' => 'Pressure tester, pipe tools, approved fittings',
  _ => 'Trade-specific test equipment and safety kit',
};

PublicCopy _reviewDetail(int index) => const [
  PublicCopy(
    'The scope and exclusions were explained before work. I knew which parts would need a separate quote.',
    'काम से पहले दायरा और अपवाद समझाए गए। कौन से पुर्ज़ों का अलग कोटेशन चाहिए, यह स्पष्ट था।',
  ),
  PublicCopy(
    'The work area was protected and left tidy. The final function test was demonstrated before handover.',
    'काम की जगह सुरक्षित रखी गई और साफ़ छोड़ी गई। हैंडओवर से पहले अंतिम कार्य परीक्षण करके दिखाया गया।',
  ),
  PublicCopy(
    'The agreed visit window and progress updates were clear. The diagnosis was explained without pressure to add extra work.',
    'तय विज़िट समय और काम की प्रगति की जानकारी स्पष्ट थी। अतिरिक्त काम का दबाव डाले बिना जाँच समझाई गई।',
  ),
  PublicCopy(
    'I received useful care notes and a clear explanation of what to watch for before the next maintenance visit.',
    'देखभाल के उपयोगी नोट मिले और अगली रखरखाव विज़िट से पहले किन बातों पर ध्यान देना है, यह समझाया गया।',
  ),
][(index ~/ 60) % 4];

class PublicProfileDraftStore {
  const PublicProfileDraftStore();
  String _key(String providerId) =>
      'customer_public_profile_report_$providerId';
  Future<String?> load(String providerId) async =>
      (await SharedPreferences.getInstance()).getString(_key(providerId));
  Future<void> save(String providerId, String text) async {
    await (await SharedPreferences.getInstance()).setString(
      _key(providerId),
      text,
    );
  }
}
