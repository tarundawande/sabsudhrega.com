import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/workforce/data/workforce_repository.dart';
import 'package:sabsudhrega_frontend/features/workforce/domain/workforce_models.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('seeds a connected company workforce and persists it locally', () async {
    final repository = WorkforceRepository();

    final initial = await repository.load();
    expect(initial.employees, hasLength(3));
    expect(initial.jobs, hasLength(2));
    expect(
      initial.jobs.first.assignedTechnicianIds,
      contains('employee-rahul'),
    );

    await repository.assignJob(
      jobId: 'wf-job-1002',
      technicianId: 'employee-rahul',
      actorRole: 'serviceManager',
    );
    final reloaded = await WorkforceRepository().load();
    expect(reloaded.jobs.last.status, WorkforceJobStatus.assigned);
    expect(
      reloaded.jobs.last.assignedTechnicianIds,
      contains('employee-rahul'),
    );
    expect(
      reloaded.employees
          .firstWhere((employee) => employee.id == 'employee-rahul')
          .pendingJobs,
      3,
    );
  });

  test('technician report moves an assigned job to company approval', () async {
    final repository = WorkforceRepository();

    await repository.updateJobStatus(
      jobId: 'wf-job-1001',
      status: WorkforceJobStatus.workStarted,
      actorRole: 'technician',
    );
    final report = await repository.submitReport(
      jobId: 'wf-job-1001',
      notes: 'Filter cleaned and electrical connections tightened.',
      findings: 'No refrigerant leak found.',
      parts: const ['Demo filter'],
      laborMinutes: 90,
      laborCharges: 750,
      customerAcknowledged: true,
    );

    expect(report.status, WorkforceJobStatus.awaitingApproval);
    expect(report.customerAcknowledged, isTrue);
    expect(report.partsUsed, contains('Demo filter'));
    expect(repository.can('technician', 'updateWork'), isTrue);
    expect(repository.can('technician', 'assignWork'), isFalse);

    final closed = await repository.approveJob('wf-job-1001');
    expect(closed.status, WorkforceJobStatus.closed);
    final snapshot = await repository.load();
    final rahul = snapshot.employees.firstWhere(
      (employee) => employee.id == 'employee-rahul',
    );
    expect(rahul.completedJobs, 43);
    expect(rahul.pendingJobs, 1);
  });

  test(
    'rejection records a reason, updates workload, and supports reassignment',
    () async {
      final repository = WorkforceRepository();

      final rejected = await repository.updateJobStatus(
        jobId: 'wf-job-1001',
        status: WorkforceJobStatus.cancelled,
        actorRole: 'technician',
        reason: 'Required certification unavailable.',
      );
      expect(rejected.status, WorkforceJobStatus.cancelled);
      expect(
        rejected.cancellationReason,
        'Required certification unavailable.',
      );
      expect(rejected.statusHistory, contains('cancelled'));

      final persisted = await WorkforceRepository().load();
      expect(persisted.jobs.first.status, WorkforceJobStatus.cancelled);
      expect(
        persisted.jobs.first.cancellationReason,
        'Required certification unavailable.',
      );
      expect(persisted.employees.first.pendingJobs, 1);

      final reassigned = await repository.assignJob(
        jobId: 'wf-job-1001',
        technicianId: 'employee-imran',
        actorRole: 'companyAdmin',
      );
      expect(reassigned.status, WorkforceJobStatus.assigned);
      expect(reassigned.assignedTechnicianIds, ['employee-imran']);
      final afterReassignment = await repository.load();
      expect(afterReassignment.employees.first.pendingJobs, 1);
      expect(afterReassignment.employees.last.pendingJobs, 1);
    },
  );

  test(
    'progress details persist and are visible to the company snapshot',
    () async {
      final repository = WorkforceRepository();

      await repository.updateJobStatus(
        jobId: 'wf-job-1001',
        status: WorkforceJobStatus.workStarted,
        actorRole: 'technician',
      );
      final updated = await repository.updateProgress(
        jobId: 'wf-job-1001',
        notes: 'Filters cleaned and electrical inspection is halfway complete.',
      );

      expect(updated.status, WorkforceJobStatus.inProgress);
      expect(updated.progressNotes, contains('halfway'));
      final reloaded = await WorkforceRepository().load();
      final companyJob = reloaded.jobs.firstWhere(
        (job) => job.id == 'wf-job-1001',
      );
      expect(companyJob.status, WorkforceJobStatus.inProgress);
      expect(companyJob.progressNotes, updated.progressNotes);
      expect(companyJob.statusHistory, contains('inProgress'));
    },
  );

  test('company workforce data is isolated by company id', () async {
    final firstCompany = WorkforceRepository(companyId: 'company-a');
    final secondCompany = WorkforceRepository(companyId: 'company-b');

    final first = await firstCompany.load();
    await firstCompany.setEmployeeActive(first.employees.first.id, false);

    final second = await secondCompany.load();
    expect(second.employees.first.active, isTrue);
    expect(
      second.employees.every((employee) => employee.companyId == 'company-b'),
      isTrue,
    );
    expect(second.jobs.every((job) => job.companyId == 'company-b'), isTrue);
  });
}
