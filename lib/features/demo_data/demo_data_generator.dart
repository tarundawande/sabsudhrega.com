import 'demo_data_models.dart';

class DemoDataGenerator {
  const DemoDataGenerator._();

  static const version = 1;

  static DemoDataSnapshot generate() {
    const names = <String>[
      'Aarav Mehta',
      'Ananya Iyer',
      'Vikram Deshmukh',
      'Kavya Nair',
      'Rohan Kulkarni',
      'Meera Joshi',
      'Arjun Bhat',
      'Ishita Shah',
      'Sanjay Pillai',
      'Pooja Menon',
    ];
    const cities = <String>[
      'Mumbai',
      'Pune',
      'Bengaluru',
      'Hyderabad',
      'Chennai',
      'Delhi',
      'Noida',
      'Ahmedabad',
      'Jaipur',
      'Kochi',
    ];
    const categories = <String>[
      'AC Repair',
      'Electrical',
      'Plumbing',
      'RO Purifier',
      'Refrigerator',
      'Washing Machine',
      'CCTV Installation',
      'Painting',
      'Carpentry',
      'Home Cleaning',
      'Pest Control',
      'Solar Installation',
      'Lift Maintenance',
      'Fire Safety',
      'Commercial HVAC',
      'Facility Management',
      'Industrial Maintenance',
      'Generator Service',
      'Waterproofing',
      'False Ceiling',
      'Interior Design',
      'Glass Work',
      'Security Systems',
      'Networking',
      'Office Relocation',
      'Gardening',
      'Kitchen Repair',
      'Bathroom Renovation',
      'Duct Cleaning',
      'Elevator Inspection',
      'Emergency Electrical',
      'Fabrication',
      'Welding',
      'Pump Repair',
      'Boiler Service',
      'Air Quality Testing',
      'Building Automation',
      'Energy Audit',
      'Water Tank Cleaning',
      'Deep Cleaning',
    ];

    final categoryRows = List.generate(
      categories.length,
      (index) => {
        'id': 'category-${index + 1}',
        'name': categories[index],
        'isDemo': true,
        'imageAsset': _imageFor(categories[index]),
      },
      growable: false,
    );
    final companyRows = List.generate(
      60,
      (index) => {
        'id': 'company-${index + 1}',
        'name':
            '${names[index % names.length].split(' ').first} ${['Care', 'Works', 'Services', 'Solutions', 'Facility Co.'][index % 5]} India',
        'city': cities[index % cities.length],
        'description':
            'Fictional ${categories[index % categories.length]} provider for demo browsing.',
        'rating': 4.1 + (index % 9) / 10,
        'branches': 1 + index % 5,
        'isDemo': true,
      },
      growable: false,
    );
    final customerRows = List.generate(
      100,
      (index) => _person('customer', index, names, cities),
      growable: false,
    );
    final technicianRows = List.generate(
      150,
      (index) => {
        ..._person('technician', index, names, cities),
        'companyId': index % 3 == 0 ? null : 'company-${index % 60 + 1}',
        'experienceYears': 2 + index % 18,
        'skills': [
          categories[index % categories.length],
          categories[(index + 3) % categories.length],
        ],
        'rating': 4.0 + (index % 10) / 10,
        'completedJobs': 24 + index * 3,
        'workingHours': '09:00 AM - 06:00 PM',
        'availability': index % 8 == 0 ? 'Busy today' : 'Available',
        'certifications': ['Demo Skill Certificate ${index % 7 + 1}'],
        'portfolioImage': _imageFor(categories[index % categories.length]),
      },
      growable: false,
    );
    final corporateRows = List.generate(
      30,
      (index) => {
        'id': 'corporate-${index + 1}',
        'name':
            '${['Northstar', 'BluePeak', 'Crescent', 'Vertex', 'Aster'][index % 5]} ${['Manufacturing', 'Retail', 'Logistics', 'Healthcare', 'Technology'][index % 5]} ${index + 1}',
        'city': cities[index % cities.length],
        'branches': 2 + index % 7,
        'assets': 12 + index * 2,
        'isDemo': true,
      },
      growable: false,
    );
    final serviceRows = List.generate(
      300,
      (index) => {
        'id': 'service-${index + 1}',
        'categoryId': 'category-${index % categories.length + 1}',
        'providerId': index % 3 == 0
            ? 'company-${index % 60 + 1}'
            : 'technician-${index % 150 + 1}',
        'title':
            '${categories[index % categories.length]} ${['Inspection', 'Repair', 'Installation', 'Annual Service'][index % 4]}',
        'description': 'Fictional demo service with clear scope, trained staff and transparent pricing.',
        'priceInr': 499 + (index % 18) * 250,
        'durationMinutes': 60 + (index % 5) * 30,
        'imageAsset': _imageFor(categories[index % categories.length]),
        'isDemo': true,
      },
      growable: false,
    );
    final workRows = List.generate(
      500,
      (index) => {
        'id': 'work-${index + 1}',
        'customerId': 'customer-${index % 100 + 1}',
        'providerId': index % 3 == 0
            ? 'company-${index % 60 + 1}'
            : 'technician-${index % 150 + 1}',
        'serviceId': 'service-${index % 300 + 1}',
        'city': cities[index % cities.length],
        'completedOn':
            '2026-${(index % 9 + 1).toString().padLeft(2, '0')}-${(index % 27 + 1).toString().padLeft(2, '0')}',
        'amountInr': 899 + (index % 20) * 400,
        'isDemo': true,
      },
      growable: false,
    );
    final requestRows = List.generate(
      250,
      (index) => {
        'id': 'request-${index + 1}',
        'customerId': 'customer-${index % 100 + 1}',
        'serviceId': 'service-${index % 300 + 1}',
        'providerId': index % 2 == 0
            ? 'company-${index % 60 + 1}'
            : 'technician-${index % 150 + 1}',
        'status': ['New', 'Assigned', 'In Progress', 'Completed'][index % 4],
        'city': cities[index % cities.length],
        'demoNote': 'Simulated request. No provider has been contacted.',
      },
      growable: false,
    );
    final amcRows = List.generate(
      100,
      (index) => {
        'id': 'amc-${index + 1}',
        'corporateId': 'corporate-${index % 30 + 1}',
        'providerId': 'company-${index % 60 + 1}',
        'categoryId': 'category-${index % categories.length + 1}',
        'status': index % 5 == 0 ? 'Renewal due' : 'Active',
        'annualAmountInr': 24000 + (index % 12) * 5000,
        'demoNote': 'Simulated contract; no payment has been processed.',
      },
      growable: false,
    );
    final reviewRows = List.generate(
      600,
      (index) => {
        'id': 'review-${index + 1}',
        'customerId': 'customer-${index % 100 + 1}',
        'providerId': index % 3 == 0
            ? 'company-${index % 60 + 1}'
            : 'technician-${index % 150 + 1}',
        'workId': 'work-${index % 500 + 1}',
        'rating': 4 + index % 2,
        'text': [
          'Prompt arrival and clear updates.',
          'Neat work and a useful explanation.',
          'Professional demo service experience.',
        ][index % 3],
        'isDemo': true,
      },
      growable: false,
    );
    final chatRows = List.generate(
      100,
      (index) => {
        'id': 'chat-${index + 1}',
        'customerId': 'customer-${index % 100 + 1}',
        'providerId': index % 3 == 0
            ? 'company-${index % 60 + 1}'
            : 'technician-${index % 150 + 1}',
        'lastMessage': 'This is a simulated demo conversation.',
        'unread': index % 4,
        'isDemo': true,
      },
      growable: false,
    );
    final invoiceRows = List.generate(
      150,
      (index) => {
        'id': 'invoice-${index + 1}',
        'customerId': 'customer-${index % 100 + 1}',
        'corporateId': index % 4 == 0 ? 'corporate-${index % 30 + 1}' : null,
        'providerId': 'company-${index % 60 + 1}',
        'workId': 'work-${index % 500 + 1}',
        'amountInr': 1499 + (index % 30) * 650,
        'status': index % 6 == 0
            ? 'Pending demo payment'
            : 'Paid in demo ledger',
        'demoNote': 'Simulated invoice. No payment was processed.',
      },
      growable: false,
    );

    return DemoDataSnapshot(
      version: version,
      customers: customerRows,
      technicians: technicianRows,
      companies: companyRows,
      corporates: corporateRows,
      categories: categoryRows,
      services: serviceRows,
      work: workRows,
      requests: requestRows,
      amcContracts: amcRows,
      reviews: reviewRows,
      chats: chatRows,
      invoices: invoiceRows,
    );
  }

  static Map<String, dynamic> _person(
    String type,
    int index,
    List<String> names,
    List<String> cities,
  ) {
    final name = names[index % names.length];
    return {
      'id': '$type-${index + 1}',
      'name': '$name ${index ~/ names.length + 1}',
      'city': cities[index % cities.length],
      'address':
          'Demo ${index + 1}, Service Road, ${cities[index % cities.length]}',
      'email': '${type}_${index + 1}@demo.sabsudhrega.example',
      'isDemo': true,
    };
  }

  static String _imageFor(String category) {
    final value = category.toLowerCase();
    if (value.contains('ac') ||
        value.contains('hvac') ||
        value.contains('air')) {
      return 'assets/images/categories/ac.jpg';
    }
    if (value.contains('electric') ||
        value.contains('solar') ||
        value.contains('fire')) {
      return 'assets/images/categories/electrical.jpg';
    }
    if (value.contains('plumb') ||
        value.contains('water') ||
        value.contains('pump')) {
      return 'assets/images/categories/plumbing.jpg';
    }
    if (value.contains('appliance') ||
        value.contains('refrigerator') ||
        value.contains('washing') ||
        value.contains('ro')) {
      return 'assets/images/categories/appliance.jpg';
    }
    if (value.contains('network') ||
        value.contains('cctv') ||
        value.contains('security') ||
        value.contains('automation')) {
      return 'assets/images/categories/it.jpg';
    }
    return 'assets/images/categories/civil.jpg';
  }
}
