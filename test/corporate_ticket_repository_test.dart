import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test(
    'tickets persist as JSON and support status updates without delimiter loss',
    () async {
      final repository = DemoCorporateRepository(organizationId: 'org-a');
      const ticket = CorporateTicket(
        id: 'TKT-1',
        title: 'Cooling | intermittent',
        equipment: 'Split AC',
        provider: 'Pending | provider',
        createdDate: '23 Nov 2026',
        status: 'Open',
        description: 'Inspect pipe | filter and fan.',
      );

      await repository.saveTicket(ticket);
      final reloaded = (await DemoCorporateRepository(
        organizationId: 'org-a',
      ).loadTickets()).first;
      expect(reloaded.title, ticket.title);
      expect(reloaded.description, ticket.description);

      final updated = await repository.updateTicketStatus(
        ticket.id,
        'In progress',
      );
      expect(updated?.status, 'In progress');
      expect((await repository.loadTickets()).first.status, 'In progress');
      expect(
        await DemoCorporateRepository(organizationId: 'org-b').loadTickets(),
        isNotEmpty,
      );
      expect(
        (await DemoCorporateRepository(
          organizationId: 'org-b',
        ).loadTickets()).first.id,
        isNot(ticket.id),
      );
    },
  );

  test('legacy ticket values remain readable during JSON migration', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'corporate_demo_tickets:org-a': <String>[
        'TKT-legacy|Old issue|Pump|Provider|23 Nov 2026|Open|Legacy description',
      ],
    });

    final ticket = (await DemoCorporateRepository(
      organizationId: 'org-a',
    ).loadTickets()).single;
    expect(ticket.id, 'TKT-legacy');
    expect(ticket.description, 'Legacy description');
    expect(jsonEncode(ticket.toJson()), contains('TKT-legacy'));
  });

  test('legacy projections are empty for non-demo organizations', () async {
    const repository = DemoCorporateRepository(organizationId: 'org-new');
    expect(await repository.loadContracts(), isEmpty);
    expect(await repository.loadEquipment(), isEmpty);
    expect(await repository.loadInvoices(), isEmpty);
    expect(await repository.loadProviders(), isEmpty);
    expect(await repository.loadBranches(), isEmpty);
  });
}
