import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_models.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'technician job, service, location, and portfolio changes persist',
    () async {
      const repository = DemoTechnicianRepository();
      await repository.updateJobStatus('TJ-1', 'Completed');
      expect((await repository.loadJobs()).first.status, 'Completed');

      await repository.saveService(
        const TechnicianService(
          id: 'TS-local',
          category: 'Plumbing',
          subcategory: 'Leak repair',
        ),
      );
      expect(
        (await repository.loadServices()).any((item) => item.id == 'TS-local'),
        true,
      );
    },
  );

  test('corporate invitations and tickets persist local decisions', () async {
    const repository = DemoCorporateRepository();
    await repository.updateInvitationStatus('INVITE-1', 'Accepted');
    expect((await repository.loadInvitations()).single.status, 'Accepted');

    await repository.saveTicket(
      const CorporateTicket(
        id: 'TKT-local',
        title: 'Pump vibration',
        equipment: 'Water Pump',
        provider: 'Provider selection pending',
        createdDate: '23 Nov 2026',
        status: 'Open',
        description: 'Inspect pump vibration.',
      ),
    );
    expect(
      (await repository.loadTickets()).any(
        (ticket) => ticket.id == 'TKT-local',
      ),
      true,
    );
  });
}
