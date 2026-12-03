class DemoDataSnapshot {
  const DemoDataSnapshot({
    required this.version,
    required this.customers,
    required this.technicians,
    required this.companies,
    required this.corporates,
    required this.categories,
    required this.services,
    required this.work,
    required this.requests,
    required this.amcContracts,
    required this.reviews,
    required this.chats,
    required this.invoices,
  });

  final int version;
  final List<Map<String, dynamic>> customers;
  final List<Map<String, dynamic>> technicians;
  final List<Map<String, dynamic>> companies;
  final List<Map<String, dynamic>> corporates;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> services;
  final List<Map<String, dynamic>> work;
  final List<Map<String, dynamic>> requests;
  final List<Map<String, dynamic>> amcContracts;
  final List<Map<String, dynamic>> reviews;
  final List<Map<String, dynamic>> chats;
  final List<Map<String, dynamic>> invoices;

  Map<String, dynamic> toJson() => {
    'version': version,
    'customers': customers,
    'technicians': technicians,
    'companies': companies,
    'corporates': corporates,
    'categories': categories,
    'services': services,
    'work': work,
    'requests': requests,
    'amcContracts': amcContracts,
    'reviews': reviews,
    'chats': chats,
    'invoices': invoices,
  };

  factory DemoDataSnapshot.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> read(String key) =>
        (json[key] as List<dynamic>? ?? const <dynamic>[])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(growable: false);
    return DemoDataSnapshot(
      version: json['version'] as int? ?? 1,
      customers: read('customers'),
      technicians: read('technicians'),
      companies: read('companies'),
      corporates: read('corporates'),
      categories: read('categories'),
      services: read('services'),
      work: read('work'),
      requests: read('requests'),
      amcContracts: read('amcContracts'),
      reviews: read('reviews'),
      chats: read('chats'),
      invoices: read('invoices'),
    );
  }

  Map<String, int> get counts => {
    'customers': customers.length,
    'technicians': technicians.length,
    'companies': companies.length,
    'corporates': corporates.length,
    'categories': categories.length,
    'services': services.length,
    'work': work.length,
    'requests': requests.length,
    'amcContracts': amcContracts.length,
    'reviews': reviews.length,
    'chats': chats.length,
    'invoices': invoices.length,
  };
}
