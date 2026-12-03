import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../auth/data/demo_session_store.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_request_models.dart';

abstract class CustomerRequestRepository {
  Future<List<ServiceRequest>> loadRequests();
  Future<ServiceRequest?> findById(String id);
  Future<ServiceRequest> submit(ServiceRequest request);
  Future<ServiceRequest?> updateStatus(String id, RequestStatus status);
  void close() {}
}

class DemoCustomerRequestRepository implements CustomerRequestRepository {
  static final changes = ValueNotifier(0);
  const DemoCustomerRequestRepository();

  @override
  Future<List<ServiceRequest>> loadRequests() async {
    final preferences = await SharedPreferences.getInstance().timeout(
      const Duration(milliseconds: 250),
      onTimeout: () => throw StateError('Local preferences unavailable'),
    );
    final key = await _key();
    final raw = preferences.getString(key);
    final stored = _decode(raw);
    if (stored.isNotEmpty) return stored;
    if (key.contains(':')) return [];
    return const <ServiceRequest>[
      ServiceRequest(
        id: 'REQ-1001',
        serviceName: 'AC Service & Cleaning',
        professionalName: 'Rahul Sharma',
        professionalType: 'Individual Technician',
        date: '12 Nov 2026',
        status: RequestStatus.pending,
        location: 'Kothrud, Pune',
        summary: 'Split AC not cooling properly.',
        scheduledDate: '14 Nov 2026, 10:00 AM',
        attachments: 1,
        timeline: <RequestTimelineStep>[
          RequestTimelineStep(
            title: 'Request Submitted',
            timestamp: '12 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(title: 'Professional Response'),
          RequestTimelineStep(title: 'Accepted'),
          RequestTimelineStep(title: 'Scheduled'),
          RequestTimelineStep(title: 'In Progress'),
          RequestTimelineStep(title: 'Completed'),
        ],
      ),
      ServiceRequest(
        id: 'REQ-1002',
        serviceName: 'Wiring & Fan Repair',
        professionalName: 'Amit Patil',
        professionalType: 'Individual Technician',
        date: '08 Nov 2026',
        status: RequestStatus.accepted,
        location: 'Warje, Pune',
        summary: 'Bedroom fan not working.',
        scheduledDate: '10 Nov 2026, 4:00 PM',
        timeline: <RequestTimelineStep>[
          RequestTimelineStep(
            title: 'Request Submitted',
            timestamp: '08 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'Professional Response',
            timestamp: '08 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'Accepted',
            timestamp: '09 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(title: 'Scheduled'),
          RequestTimelineStep(title: 'In Progress'),
          RequestTimelineStep(title: 'Completed'),
        ],
      ),
      ServiceRequest(
        id: 'REQ-1003',
        serviceName: 'Bathroom Leak Fix',
        professionalName: 'CoolCare Services Pvt Ltd',
        professionalType: 'Service Provider Company',
        date: '01 Nov 2026',
        status: RequestStatus.completed,
        location: 'Baner, Pune',
        summary: 'Pipe leakage under sink.',
        timeline: <RequestTimelineStep>[
          RequestTimelineStep(
            title: 'Request Submitted',
            timestamp: '01 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'Professional Response',
            timestamp: '01 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'Accepted',
            timestamp: '02 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'Scheduled',
            timestamp: '02 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'In Progress',
            timestamp: '03 Nov 2026',
            done: true,
          ),
          RequestTimelineStep(
            title: 'Completed',
            timestamp: '03 Nov 2026',
            done: true,
          ),
        ],
      ),
    ];
  }

  @override
  Future<ServiceRequest?> findById(String id) async {
    final list = await loadRequests();
    for (final r in list) {
      if (r.id == id) return r;
    }
    return null;
  }

  static Future<String> _key() async {
    final id = (await DemoSessionStore.load())?.id;
    return id == null || id == 'demo_customer'
        ? 'customer_demo_requests'
        : 'customer_demo_requests:$id';
  }

  List<ServiceRequest> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return <ServiceRequest>[];
    try {
      final value = jsonDecode(raw);
      if (value is! List) return <ServiceRequest>[];
      return value
          .whereType<Map<String, dynamic>>()
          .map(ServiceRequest.fromJson)
          .toList();
    } catch (_) {
      return <ServiceRequest>[];
    }
  }

  Future<void> _write(List<ServiceRequest> requests) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(
      await _key(),
      jsonEncode(requests.map((request) => request.toJson()).toList()),
    )) {
      throw StateError('Local write failed');
    }
    changes.value++;
  }

  @override
  Future<ServiceRequest> submit(ServiceRequest request) async {
    final current = await loadRequests();
    final submitted = request.copyWith(status: RequestStatus.pending);
    await _write(<ServiceRequest>[submitted, ...current]);
    return submitted;
  }

  @override
  Future<ServiceRequest?> updateStatus(String id, RequestStatus status) async {
    final current = (await loadRequests()).toList();
    final index = current.indexWhere((request) => request.id == id);
    if (index < 0) return null;
    final updated = current[index].copyWith(status: status);
    current[index] = updated;
    await _write(current);
    return updated;
  }

  @override
  void close() {}
}
