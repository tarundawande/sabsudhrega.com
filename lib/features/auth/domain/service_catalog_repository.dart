import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';

/// Loads the service catalogue (categories and sub-categories) a technician
/// can choose from.
///
/// Kept behind an interface so this local demo implementation can be replaced
/// by the Sabsudhrega backend catalogue API without touching any screen.
abstract class ServiceCatalogRepository {
  Future<List<ServiceCategory>> loadCategories();

  void close() {}
}

/// Stable local-demo service catalogue shared by registration and discovery.
///
/// The records are intentionally fixture data until a backend catalogue is
/// connected. Consumers depend on [ServiceCatalogRepository] and the typed
/// models, so that replacement remains a repository concern.
class LocalDemoServiceCatalogRepository implements ServiceCatalogRepository {
  const LocalDemoServiceCatalogRepository();

  static const List<ServiceCategory> _categories = <ServiceCategory>[
    ServiceCategory(
      id: 'plumbing',
      name: 'Plumbing & Sanitary',
      nameHi: 'प्लंबिंग और सैनिटरी',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'plumbing-leak-repair',
          name: 'Tap & leak repair',
          nameHi: 'नल और लीक मरम्मत',
        ),
        ServiceSubcategory(
          id: 'plumbing-drain',
          name: 'Blocked drain cleaning',
          nameHi: 'रुका हुआ नाला साफ़ करना',
        ),
        ServiceSubcategory(
          id: 'plumbing-fitting',
          name: 'Tap / shower installation',
          nameHi: 'नल / शावर इंस्टॉलेशन',
        ),
        ServiceSubcategory(
          id: 'plumbing-toilet',
          name: 'Toilet & flush repair',
          nameHi: 'शौचालय और फ्लश मरम्मत',
        ),
      ],
    ),
    ServiceCategory(
      id: 'electrical',
      name: 'Electrical & Wiring',
      nameHi: 'इलेक्ट्रिकल और वायरिंग',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'electrical-fan',
          name: 'Fan repair & installation',
          nameHi: 'पंखा मरम्मत और इंस्टॉलेशन',
        ),
        ServiceSubcategory(
          id: 'electrical-light',
          name: 'Light & chandelier fitting',
          nameHi: 'लाइट और झूमर फिटिंग',
        ),
        ServiceSubcategory(
          id: 'electrical-switch',
          name: 'Switch, socket & MCB',
          nameHi: 'स्विच, सॉकेट और MCB',
        ),
        ServiceSubcategory(
          id: 'electrical-inverter',
          name: 'Inverter & wiring work',
          nameHi: 'इन्वर्टर और वायरिंग काम',
        ),
      ],
    ),
    ServiceCategory(
      id: 'appliance-repair',
      name: 'Appliance Repair',
      nameHi: 'उपकरण मरम्मत',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'appliance-washing-machine',
          name: 'Washing machine',
          nameHi: 'वॉशिंग मशीन',
        ),
        ServiceSubcategory(
          id: 'appliance-refrigerator',
          name: 'Refrigerator',
          nameHi: 'फ्रिज',
        ),
        ServiceSubcategory(
          id: 'appliance-microwave',
          name: 'Microwave & oven',
          nameHi: 'माइक्रोवेव और ओवन',
        ),
        ServiceSubcategory(
          id: 'appliance-tv',
          name: 'Television',
          nameHi: 'टेलीविज़न',
        ),
      ],
    ),
    ServiceCategory(
      id: 'carpentry',
      name: 'Carpentry & Furniture',
      nameHi: 'बढ़ई और फर्नीचर',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'carpentry-door',
          name: 'Door & lock repair',
          nameHi: 'दरवाज़ा और ताला मरम्मत',
        ),
        ServiceSubcategory(
          id: 'carpentry-assembly',
          name: 'Furniture assembly',
          nameHi: 'फर्नीचर असेंबली',
        ),
        ServiceSubcategory(
          id: 'carpentry-wardrobe',
          name: 'Wardrobe & shelf fitting',
          nameHi: 'वार्डरोब और शेल्फ फिटिंग',
        ),
        ServiceSubcategory(
          id: 'carpentry-polish',
          name: 'Polish & finishing',
          nameHi: 'पॉलिश और फिनिशिंग',
        ),
      ],
    ),
    ServiceCategory(
      id: 'ac-cooling',
      name: 'AC & Cooling',
      nameHi: 'AC और कूलिंग',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'ac-service',
          name: 'AC service & cleaning',
          nameHi: 'AC सर्विस और सफाई',
        ),
        ServiceSubcategory(
          id: 'ac-installation',
          name: 'AC installation & removal',
          nameHi: 'AC इंस्टॉलेशन और हटाना',
        ),
        ServiceSubcategory(
          id: 'ac-gas',
          name: 'Gas refill & cooling issue',
          nameHi: 'गैस रीफिल और कूलिंग समस्या',
        ),
        ServiceSubcategory(
          id: 'ac-cooler',
          name: 'Air cooler repair',
          nameHi: 'एयर कूलर मरम्मत',
        ),
      ],
    ),
    ServiceCategory(
      id: 'painting',
      name: 'Painting & Wall Care',
      nameHi: 'पेंटिंग और दीवार देखभाल',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'painting-interior',
          name: 'Interior painting',
          nameHi: 'इंटीरियर पेंटिंग',
        ),
        ServiceSubcategory(
          id: 'painting-exterior',
          name: 'Exterior painting',
          nameHi: 'एक्सटीरियर पेंटिंग',
        ),
        ServiceSubcategory(
          id: 'painting-waterproofing',
          name: 'Waterproofing',
          nameHi: 'वाटरप्रूफिंग',
        ),
        ServiceSubcategory(
          id: 'painting-putty',
          name: 'Wall putty & crack fill',
          nameHi: 'वॉल पुट्टी और दरार भरना',
        ),
      ],
    ),
    ServiceCategory(
      id: 'civil-construction',
      name: 'Civil & Construction',
      nameHi: 'सिविल और निर्माण',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'civil-masonry',
          name: 'Masonry & brickwork',
          nameHi: 'राजमिस्त्री और ईंट का काम',
        ),
        ServiceSubcategory(
          id: 'civil-tiles',
          name: 'Tiles & flooring',
          nameHi: 'टाइल्स और फ़्लोरिंग',
        ),
      ],
    ),
    ServiceCategory(
      id: 'it-networking',
      name: 'IT & Networking',
      nameHi: 'IT और नेटवर्किंग',
      subcategories: <ServiceSubcategory>[
        ServiceSubcategory(
          id: 'it-wifi',
          name: 'Wi-Fi & router setup',
          nameHi: 'Wi-Fi और राउटर सेटअप',
        ),
        ServiceSubcategory(
          id: 'it-cctv',
          name: 'CCTV installation',
          nameHi: 'CCTV इंस्टॉलेशन',
        ),
      ],
    ),
  ];

  @override
  Future<List<ServiceCategory>> loadCategories() async {
    return _categories;
  }

  @override
  void close() {}
}

/// Compatibility alias for callers that still use the original public name.
///
/// Use [LocalDemoServiceCatalogRepository] for new code.
@Deprecated('Use LocalDemoServiceCatalogRepository instead.')
typedef PlaceholderServiceCatalogRepository = LocalDemoServiceCatalogRepository;
