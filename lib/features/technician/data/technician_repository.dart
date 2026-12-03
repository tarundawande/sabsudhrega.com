import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_models.dart';

import '../../auth/data/demo_session_store.dart';

abstract class TechnicianRepository {
  Future<List<TechnicianRequirement>> loadRequirements();
  Future<List<TechnicianServiceRequest>> loadServiceRequests();
  Future<List<TechnicianJob>> loadJobs();
  Future<List<TechnicianService>> loadServices();
  Future<List<TechnicianLocation>> loadLocations();
  Future<List<TechnicianPortfolioItem>> loadPortfolio();
  Future<void> updateJobStatus(String id, String status);
  Future<void> updateRequirementStatus(String id, String status);
  Future<void> saveService(TechnicianService service);
  Future<void> deleteService(String id);
  Future<void> saveLocation(TechnicianLocation location);
  Future<void> deleteLocation(String id);
  Future<void> savePortfolio(TechnicianPortfolioItem item);
  Future<void> deletePortfolio(String id);
  void close() {}
}

class DemoTechnicianRepository implements TechnicianRepository {
  const DemoTechnicianRepository();

  @override
  Future<List<TechnicianRequirement>> loadRequirements() async {
    return const <TechnicianRequirement>[
      TechnicianRequirement(
        id: 'TR-1',
        service: 'AC Service & Cleaning',
        summary: 'Split AC not cooling properly.',
        location: 'Kothrud, Pune',
        postedDate: '12 Nov 2026',
        urgency: 'Urgent',
      ),
      TechnicianRequirement(
        id: 'TR-2',
        service: 'Electrical Wiring',
        summary: 'New kitchen wiring needed.',
        location: 'Baner, Pune',
        postedDate: '10 Nov 2026',
      ),
    ];
  }

  @override
  Future<List<TechnicianServiceRequest>> loadServiceRequests() async {
    return const <TechnicianServiceRequest>[
      TechnicianServiceRequest(
        id: 'TSR-1',
        customerName: 'Rahul Customer',
        service: 'AC Repair',
        location: 'Kothrud, Pune',
        requestedDate: '14 Nov 2026',
        status: 'Pending',
      ),
    ];
  }

  @override
  Future<List<TechnicianJob>> loadJobs() async {
    final saved = await _read('technician_jobs');
    if (saved != null) {
      return saved.map(_jobFromJson).toList();
    }
    return const <TechnicianJob>[
      TechnicianJob(
        id: 'TJ-1',
        customerName: 'Amit Customer',
        service: 'Fan Repair',
        schedule: '15 Nov 2026, 2 PM',
        location: 'Warje, Pune',
        status: 'Upcoming',
      ),
      TechnicianJob(
        id: 'TJ-2',
        customerName: 'Sneha Customer',
        service: 'AC Service',
        schedule: '16 Nov 2026, 11 AM',
        location: 'Baner, Pune',
        status: 'In Progress',
      ),
    ];
  }

  @override
  Future<List<TechnicianService>> loadServices() async {
    final saved = await _read('technician_services');
    if (saved != null) {
      return saved
          .map(
            (json) => TechnicianService(
              id: json['id'] as String? ?? '',
              category: json['category'] as String? ?? '',
              subcategory: json['subcategory'] as String? ?? '',
              experience: json['experience'] as int? ?? 0,
              description: json['description'] as String? ?? '',
              active: json['active'] as bool? ?? true,
            ),
          )
          .toList();
    }
    return <TechnicianService>[
      TechnicianService(
        id: 'TS-1',
        category: 'AC & Cooling',
        subcategory: 'AC Service & Cleaning',
        experience: 6,
        description: 'Split and window AC service.',
        active: true,
      ),
      TechnicianService(
        id: 'TS-2',
        category: 'Electrical',
        subcategory: 'Fan Repair & Installation',
        experience: 4,
        description: 'Ceiling and exhaust fan work.',
        active: true,
      ),
    ];
  }

  @override
  Future<List<TechnicianLocation>> loadLocations() async {
    final saved = await _read('technician_locations');
    if (saved != null) {
      return saved
          .map(
            (json) => TechnicianLocation(
              id: json['id'] as String? ?? '',
              label: json['label'] as String? ?? '',
              state: json['state'] as String? ?? '',
              city: json['city'] as String? ?? '',
              area: json['area'] as String? ?? '',
              pincode: json['pincode'] as String? ?? '',
              isPrimary: json['isPrimary'] as bool? ?? false,
              serviceRadiusKm:
                  (json['serviceRadiusKm'] as num?)?.toDouble() ?? 10,
            ),
          )
          .toList();
    }
    return <TechnicianLocation>[
      TechnicianLocation(
        id: 'TL-1',
        label: 'Home',
        state: 'Maharashtra',
        city: 'Pune',
        area: 'Kothrud',
        pincode: '411038',
        isPrimary: true,
        serviceRadiusKm: 10,
      ),
      TechnicianLocation(
        id: 'TL-2',
        label: 'Workshop',
        state: 'Maharashtra',
        city: 'Pune',
        area: 'Baner',
        pincode: '411045',
        serviceRadiusKm: 8,
      ),
    ];
  }

  @override
  Future<List<TechnicianPortfolioItem>> loadPortfolio() async {
    final saved = await _read('technician_portfolio');
    if (saved != null) {
      return saved
          .map(
            (json) => TechnicianPortfolioItem(
              id: json['id'] as String? ?? '',
              title: json['title'] as String? ?? '',
              category: json['category'] as String? ?? '',
              description: json['description'] as String? ?? '',
              date: json['date'] as String?,
              mediaRefs: [
                for (final value in (json['mediaRefs'] as List? ?? const []))
                  value.toString(),
              ],
              beforeAfter: json['beforeAfter'] as bool? ?? false,
            ),
          )
          .toList();
    }
    return <TechnicianPortfolioItem>[
      TechnicianPortfolioItem(
        id: 'TP-1',
        title: 'Split AC Deep Cleaning',
        category: 'AC & Cooling',
        description: 'Complete indoor and outdoor unit cleaning.',
        date: 'Oct 2026',
      ),
      TechnicianPortfolioItem(
        id: 'TP-2',
        title: 'Kitchen Wiring Upgrade',
        category: 'Electrical',
        description: 'Concealed wiring for modular kitchen.',
        date: 'Sep 2026',
      ),
    ];
  }

  Future<List<Map<String, dynamic>>?> _read(String key) async {
    final preferences = await SharedPreferences.getInstance().timeout(
      const Duration(milliseconds: 250),
      onTimeout: () => throw StateError('Local preferences unavailable'),
    );
    final raw = preferences.getString(await _scopedKey(key));
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      if (value is! List) return null;
      return value.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, List<Map<String, dynamic>> values) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(await _scopedKey(key), jsonEncode(values));
  }

  Future<String> _scopedKey(String key) async =>
      '$key:${(await DemoSessionStore.load())?.id ?? 'demo_technician'}';

  Map<String, dynamic> _jobJson(TechnicianJob job) => <String, dynamic>{
    'id': job.id,
    'customerName': job.customerName,
    'service': job.service,
    'schedule': job.schedule,
    'location': job.location,
    'status': job.status,
  };

  TechnicianJob _jobFromJson(Map<String, dynamic> json) => TechnicianJob(
    id: json['id'] as String? ?? '',
    customerName: json['customerName'] as String? ?? '',
    service: json['service'] as String? ?? '',
    schedule: json['schedule'] as String? ?? '',
    location: json['location'] as String? ?? '',
    status: json['status'] as String? ?? 'Upcoming',
  );

  @override
  Future<void> updateJobStatus(String id, String status) async {
    final jobs = (await loadJobs()).map((job) {
      return job.id == id ? job.copyWith(status: status) : job;
    }).toList();
    await _write('technician_jobs', jobs.map(_jobJson).toList());
  }

  @override
  Future<void> updateRequirementStatus(String id, String status) async {
    final preferences = await SharedPreferences.getInstance();
    final key = await _scopedKey('technician_requirement_status');
    final current = preferences.getStringList(key) ?? <String>[];
    current.removeWhere((entry) => entry.startsWith('$id:'));
    current.add('$id:$status');
    await preferences.setStringList(key, current);
  }

  @override
  Future<void> saveService(TechnicianService service) async {
    final services = await loadServices();
    final index = services.indexWhere((item) => item.id == service.id);
    if (index < 0) {
      services.add(service);
    } else {
      services[index] = service;
    }
    await _write(
      'technician_services',
      services
          .map(
            (item) => <String, dynamic>{
              'id': item.id,
              'category': item.category,
              'subcategory': item.subcategory,
              'experience': item.experience,
              'description': item.description,
              'active': item.active,
            },
          )
          .toList(),
    );
  }

  @override
  Future<void> deleteService(String id) async {
    final services = await loadServices();
    services.removeWhere((item) => item.id == id);
    await _write(
      'technician_services',
      services
          .map(
            (item) => <String, dynamic>{
              'id': item.id,
              'category': item.category,
              'subcategory': item.subcategory,
              'experience': item.experience,
              'description': item.description,
              'active': item.active,
            },
          )
          .toList(),
    );
  }

  @override
  Future<void> saveLocation(TechnicianLocation location) async {
    final locations = (await loadLocations()).map((item) {
      return location.isPrimary
          ? item.copyWith(isPrimary: item.id == location.id)
          : item;
    }).toList();
    final index = locations.indexWhere((item) => item.id == location.id);
    if (index < 0) {
      locations.add(location);
    } else {
      locations[index] = location;
    }
    await _write(
      'technician_locations',
      locations
          .map(
            (item) => <String, dynamic>{
              'id': item.id,
              'label': item.label,
              'state': item.state,
              'city': item.city,
              'area': item.area,
              'pincode': item.pincode,
              'isPrimary': item.isPrimary,
              'serviceRadiusKm': item.serviceRadiusKm,
            },
          )
          .toList(),
    );
  }

  @override
  Future<void> deleteLocation(String id) async {
    final locations = await loadLocations();
    locations.removeWhere((item) => item.id == id);
    if (locations.isNotEmpty && !locations.any((item) => item.isPrimary)) {
      locations[0] = locations[0].copyWith(isPrimary: true);
    }
    await _write(
      'technician_locations',
      locations
          .map(
            (item) => <String, dynamic>{
              'id': item.id,
              'label': item.label,
              'state': item.state,
              'city': item.city,
              'area': item.area,
              'pincode': item.pincode,
              'isPrimary': item.isPrimary,
              'serviceRadiusKm': item.serviceRadiusKm,
            },
          )
          .toList(),
    );
  }

  @override
  Future<void> savePortfolio(TechnicianPortfolioItem item) async {
    final portfolio = await loadPortfolio();
    final index = portfolio.indexWhere((entry) => entry.id == item.id);
    if (index < 0) {
      portfolio.add(item);
    } else {
      portfolio[index] = item;
    }
    await _write(
      'technician_portfolio',
      portfolio
          .map(
            (entry) => <String, dynamic>{
              'id': entry.id,
              'title': entry.title,
              'category': entry.category,
              'description': entry.description,
              'date': entry.date,
              'mediaRefs': entry.mediaRefs,
              'beforeAfter': entry.beforeAfter,
            },
          )
          .toList(),
    );
  }

  @override
  Future<void> deletePortfolio(String id) async {
    final portfolio = await loadPortfolio();
    portfolio.removeWhere((entry) => entry.id == id);
    await _write(
      'technician_portfolio',
      portfolio
          .map(
            (entry) => <String, dynamic>{
              'id': entry.id,
              'title': entry.title,
              'category': entry.category,
              'description': entry.description,
              'date': entry.date,
              'mediaRefs': entry.mediaRefs,
              'beforeAfter': entry.beforeAfter,
            },
          )
          .toList(),
    );
  }

  @override
  void close() {}
}
