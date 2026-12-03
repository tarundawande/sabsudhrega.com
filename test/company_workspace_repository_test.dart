import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/company/data/company_workspace_repository.dart';
import 'package:sabsudhrega_frontend/features/company/domain/company_workspace_models.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('seeds company CRM, catalogue, finance and AMC records', () async {
    final repository = CompanyWorkspaceRepository(companyId: 'company-a');
    final snapshot = await repository.load();

    expect(snapshot.items, isNotEmpty);
    expect(
      snapshot.items.any((item) => item.kind == CompanyWorkspaceKind.lead),
      isTrue,
    );
    expect(
      snapshot.items.any((item) => item.kind == CompanyWorkspaceKind.invoice),
      isTrue,
    );
    expect(
      snapshot.items.any((item) => item.kind == CompanyWorkspaceKind.contract),
      isTrue,
    );
    expect(
      snapshot.items.every((item) => item.companyId == 'company-a'),
      isTrue,
    );
  });

  test(
    'company workspace records persist status transitions and new leads',
    () async {
      final repository = CompanyWorkspaceRepository(companyId: 'company-a');
      final initial = await repository.load();
      final lead = initial.items.firstWhere(
        (item) => item.kind == CompanyWorkspaceKind.lead,
      );

      await repository.updateStatus(
        lead.id,
        'Contacted',
        detail: 'Follow-up scheduled',
      );
      final created = await repository.add(
        kind: CompanyWorkspaceKind.lead,
        title: 'New local customer',
        subtitle: 'Electrical enquiry',
        detail: 'Consent: chat only',
      );
      final reloaded = await CompanyWorkspaceRepository(companyId: 'company-a')
          .load();

      expect(
        reloaded.items.firstWhere((item) => item.id == lead.id).status,
        'Contacted',
      );
      expect(reloaded.items.any((item) => item.id == created.id), isTrue);
    },
  );

  test('company workspace data and permissions are isolated', () async {
    final first = CompanyWorkspaceRepository(companyId: 'company-a');
    final second = CompanyWorkspaceRepository(companyId: 'company-b');
    final lead = (await first.load()).items.firstWhere(
      (item) => item.kind == CompanyWorkspaceKind.lead,
    );

    await first.updateStatus(lead.id, 'Completed');
    final secondSnapshot = await second.load();

    expect(
      secondSnapshot.items.firstWhere((item) => item.id == lead.id).status,
      isNot('Completed'),
    );
    expect(first.can('companyOwner', 'finance'), isTrue);
    expect(first.can('technician', 'finance'), isFalse);
    expect(first.can('technician', 'progress'), isTrue);
  });

  test('workspace add supports typed branch and finance records', () async {
    final repository = CompanyWorkspaceRepository(companyId: 'company-a');

    final branch = await repository.add(
      kind: CompanyWorkspaceKind.branch,
      title: 'Wakad Branch',
      subtitle: 'Service dispatch branch',
      detail: 'Coverage: Pune West',
    );
    final invoice = await repository.add(
      kind: CompanyWorkspaceKind.invoice,
      title: 'INV-1002',
      subtitle: 'Customer invoice',
      detail: 'GST calculated locally',
      amount: 24000,
    );

    expect(branch.kind, CompanyWorkspaceKind.branch);
    expect(invoice.kind, CompanyWorkspaceKind.invoice);
    expect((await repository.load()).items, contains(branch));
    expect((await repository.load()).items, contains(invoice));
  });

  test('branch mutations stay within the owning company workspace', () async {
    final first = CompanyWorkspaceRepository(companyId: 'company-a');
    final second = CompanyWorkspaceRepository(companyId: 'company-b');
    final branch = (await first.load()).items.firstWhere(
      (item) => item.kind == CompanyWorkspaceKind.branch,
    );

    await first.updateStatus(branch.id, 'Paused');
    await first.toggleActive(branch.id);

    final updated = (await first.load()).items.firstWhere(
      (item) => item.id == branch.id,
    );
    final isolated = (await second.load()).items.firstWhere(
      (item) => item.id == branch.id,
    );
    expect(updated.status, 'Paused');
    expect(updated.active, isFalse);
    expect(isolated.status, isNot('Paused'));
    expect(isolated.active, isTrue);
  });
}
