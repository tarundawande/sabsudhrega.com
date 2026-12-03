import 'dart:convert';

import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class CorporateRepository {
  Future<List<AmcContract>> loadContracts();
  Future<List<CorporateEquipment>> loadEquipment();
  Future<List<CorporateTicket>> loadTickets();
  Future<void> saveTicket(CorporateTicket ticket);
  Future<CorporateTicket?> updateTicketStatus(String id, String status);
  Future<List<CorporateInvoice>> loadInvoices();
  Future<List<CorporateProvider>> loadProviders();
  Future<List<CorporateBranch>> loadBranches();
  Future<List<CorporateInvitation>> loadInvitations();
  Future<void> updateInvitationStatus(String id, String status);
  void close() {}
}

class DemoCorporateRepository implements CorporateRepository {
  const DemoCorporateRepository({this.organizationId = 'demo_corporate'});

  final String organizationId;

  String get _ticketsKey => 'corporate_demo_tickets:$organizationId';
  String get _invitationKey => 'corporate_invitation_status:$organizationId';

  @override
  Future<List<AmcContract>> loadContracts() async {
    if (organizationId != 'demo_corporate') return const [];
    return const <AmcContract>[
      AmcContract(
        id: 'AMC-2026-001',
        provider: 'CoolCare Services Pvt. Ltd.',
        type: 'Comprehensive AMC',
        startDate: '01 Jan 2026',
        endDate: '31 Dec 2026',
        status: 'Active',
        coveredServices: <String>['AC Service', 'Electrical', 'Plumbing'],
      ),
    ];
  }

  @override
  Future<List<CorporateEquipment>> loadEquipment() async {
    if (organizationId != 'demo_corporate') return const [];
    return const <CorporateEquipment>[
      CorporateEquipment(
        id: 'EQ-1',
        name: 'Split AC 1.5 Ton',
        brand: 'Daikin',
        model: 'FTKF50',
        assetId: 'AST-001',
        location: 'Plant 1',
        installationDate: '10 Jan 2025',
        coverage: 'Covered',
      ),
      CorporateEquipment(
        id: 'EQ-2',
        name: 'Electrical Panel',
        brand: 'Schneider',
        model: 'XPS',
        assetId: 'AST-002',
        location: 'Plant 2',
        installationDate: '15 Mar 2024',
        coverage: 'Covered',
      ),
      CorporateEquipment(
        id: 'EQ-3',
        name: 'Water Pump',
        brand: 'Kirloskar',
        model: 'KP-200',
        assetId: 'AST-003',
        location: 'Plant 1',
        installationDate: '20 Jun 2023',
        coverage: 'Not Covered',
      ),
    ];
  }

  @override
  Future<List<CorporateTicket>> loadTickets() async {
    final preferences = await SharedPreferences.getInstance().timeout(
      const Duration(milliseconds: 250),
      onTimeout: () => throw StateError('Local preferences unavailable'),
    );
    final raw = preferences.getStringList(_ticketsKey);
    if (raw != null) {
      return raw.map(_decodeTicket).toList();
    }
    return <CorporateTicket>[
      CorporateTicket(
        id: 'TKT-1001',
        title: 'AC not cooling',
        equipment: 'Split AC 1.5 Ton',
        provider: 'CoolCare Services Pvt. Ltd.',
        createdDate: '10 Nov 2026',
        status: 'Open',
        description: 'AC in Plant 1 not cooling.',
      ),
      CorporateTicket(
        id: 'TKT-1002',
        title: 'Panel tripping',
        equipment: 'Electrical Panel',
        provider: 'CoolCare Services Pvt. Ltd.',
        createdDate: '05 Nov 2026',
        status: 'Completed',
        description: 'Panel tripping under load.',
      ),
    ];
  }

  @override
  Future<void> saveTicket(CorporateTicket ticket) async {
    final tickets = await loadTickets();
    final index = tickets.indexWhere((item) => item.id == ticket.id);
    if (index < 0) {
      tickets.insert(0, ticket);
    } else {
      tickets[index] = ticket;
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _ticketsKey,
      tickets.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  @override
  Future<CorporateTicket?> updateTicketStatus(String id, String status) async {
    final tickets = await loadTickets();
    final index = tickets.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final current = tickets[index];
    final updated = CorporateTicket(
      id: current.id,
      title: current.title,
      equipment: current.equipment,
      provider: current.provider,
      createdDate: current.createdDate,
      status: status,
      description: current.description,
    );
    await saveTicket(updated);
    return updated;
  }

  CorporateTicket _decodeTicket(String value) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map) {
        return CorporateTicket.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Read the pre-JSON demo format so existing local tickets remain visible.
    }
    final fields = value.split('|');
    return CorporateTicket(
      id: fields.isNotEmpty ? fields[0] : '',
      title: fields.length > 1 ? fields[1] : '',
      equipment: fields.length > 2 ? fields[2] : '',
      provider: fields.length > 3 ? fields[3] : '',
      createdDate: fields.length > 4 ? fields[4] : '',
      status: fields.length > 5 ? fields[5] : 'Open',
      description: fields.length > 6 ? fields[6] : '',
    );
  }

  @override
  Future<List<CorporateInvoice>> loadInvoices() async {
    if (organizationId != 'demo_corporate') return const [];
    return const <CorporateInvoice>[
      CorporateInvoice(
        id: 'INV-2026-001',
        provider: 'CoolCare Services Pvt. Ltd.',
        date: '01 Nov 2026',
        amount: '₹ 25,000',
        status: 'Paid',
        related: 'AMC-2026-001',
      ),
    ];
  }

  @override
  Future<List<CorporateProvider>> loadProviders() async {
    if (organizationId != 'demo_corporate') return const [];
    return const <CorporateProvider>[
      CorporateProvider(
        id: 'CP-1',
        name: 'CoolCare Services Pvt. Ltd.',
        verified: true,
        contractSummary: 'Comprehensive AMC until Dec 2026',
        location: 'Pune, Maharashtra',
        services: <String>['AC repair', 'Electrical inspection', 'AMC'],
        availability: 'Mon-Sat, 9 AM-6 PM',
      ),
    ];
  }

  @override
  Future<List<CorporateBranch>> loadBranches() async {
    if (organizationId != 'demo_corporate') return const [];
    return const <CorporateBranch>[
      CorporateBranch(
        id: 'BR-1',
        name: 'Plant 1',
        address: 'Pune, Maharashtra',
        contactPerson: 'Facility Manager',
      ),
      CorporateBranch(
        id: 'BR-2',
        name: 'Plant 2',
        address: 'Pune, Maharashtra',
      ),
    ];
  }

  @override
  Future<List<CorporateInvitation>> loadInvitations() async {
    final preferences = await SharedPreferences.getInstance();
    final statuses =
        preferences.getStringList(_invitationKey) ?? const <String>[];
    final statusFor = <String, String>{
      for (final value in statuses)
        if (value.contains(':'))
          value.substring(0, value.indexOf(':')): value.substring(
            value.indexOf(':') + 1,
          ),
    };
    return <CorporateInvitation>[
      CorporateInvitation(
        id: 'INVITE-1',
        provider: 'CoolCare Services Pvt. Ltd.',
        status: statusFor['INVITE-1'] ?? 'Pending',
      ),
    ];
  }

  @override
  Future<void> updateInvitationStatus(String id, String status) async {
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList(_invitationKey) ?? <String>[];
    values.removeWhere((value) => value.startsWith('$id:'));
    values.add('$id:$status');
    await preferences.setStringList(_invitationKey, values);
  }

  @override
  void close() {}
}
