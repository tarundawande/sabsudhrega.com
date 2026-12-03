import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_enterprise_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_enterprise_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_enterprise_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'seeds organization branches, assets, requests, approvals and finance',
    () async {
      final repository = CorporateEnterpriseRepository(organizationId: 'org-a');
      final snapshot = await repository.load();

      expect(snapshot.records, isNotEmpty);
      expect(
        snapshot.records.any(
          (record) => record.kind == CorporateRecordKind.branch,
        ),
        isTrue,
      );
      expect(
        snapshot.records.any(
          (record) => record.kind == CorporateRecordKind.asset,
        ),
        isTrue,
      );
      expect(
        snapshot.records.any(
          (record) => record.kind == CorporateRecordKind.approval,
        ),
        isTrue,
      );
      expect(
        snapshot.records.every((record) => record.organizationId == 'org-a'),
        isTrue,
      );
    },
  );

  test(
    'approval and request lifecycle persist distinct state transitions',
    () async {
      final repository = CorporateEnterpriseRepository(organizationId: 'org-a');
      final initial = await repository.load();
      final approval = initial.records.firstWhere(
        (record) => record.kind == CorporateRecordKind.approval,
      );
      final request = initial.records.firstWhere(
        (record) => record.kind == CorporateRecordKind.request,
      );

      await repository.approve(
        approval.id,
        'organizationAdmin',
        reason: 'Within local threshold',
      );
      await repository.transition(request.id, 'Approved');
      await repository.transition(request.id, 'Finding providers');
      final reloaded = await CorporateEnterpriseRepository(
        organizationId: 'org-a',
      ).load();

      expect(
        reloaded.records
            .firstWhere((record) => record.id == approval.id)
            .status,
        'Approved',
      );
      final savedRequest = reloaded.records.firstWhere(
        (record) => record.id == request.id,
      );
      expect(savedRequest.status, 'Finding providers');
      expect(savedRequest.history, contains('Approved'));
      expect(savedRequest.history, contains('Finding providers'));
    },
  );

  test('permission restrictions, review immutability and organization isolation hold', () async {
    final first = CorporateEnterpriseRepository(organizationId: 'org-a');
    final second = CorporateEnterpriseRepository(organizationId: 'org-b');
    final request = (await first.load()).records.firstWhere(
      (record) => record.kind == CorporateRecordKind.request,
    );

    expect(first.can('organizationAdmin', 'approve'), isTrue);
    expect(first.can('requester', 'approve'), isFalse);
    await expectLater(first.approve(request.id, 'requester'), throwsStateError);
    await first.transition(request.id, 'Completed');
    final review = await first.submitReview(
      request.id,
      'organizationAdmin',
      'Completed and acknowledged.',
    );
    expect(review.status, 'Submitted');
    await expectLater(
      first.submitReview(request.id, 'organizationAdmin', 'Duplicate review'),
      throwsStateError,
    );

    final secondRecord = (await second.load()).records.firstWhere(
      (record) => record.id == request.id,
    );
    expect(secondRecord.status, isNot('Completed'));
    expect(secondRecord.organizationId, 'org-b');
  });

  test(
    'invoice demo payment state persists in two explicit local steps',
    () async {
      final repository = CorporateEnterpriseRepository(organizationId: 'org-a');
      final invoice = (await repository.load()).records.firstWhere(
        (record) => record.kind == CorporateRecordKind.invoice,
      );

      final initiated = await repository.recordDemoPayment(
        invoice.id,
        'organizationAdmin',
      );
      expect(initiated.status, 'Payment initiated');
      final settled = await repository.recordDemoPayment(
        invoice.id,
        'organizationAdmin',
      );
      expect(settled.status, 'Paid');
      expect(settled.detail, contains('no gateway transaction'));
      expect(settled.history, contains('Paid:organizationAdmin'));
      expect(
        (await CorporateEnterpriseRepository(organizationId: 'org-b').load())
            .records
            .firstWhere((record) => record.id == invoice.id)
            .status,
        'Outstanding',
      );
    },
  );

  testWidgets(
    'overview add asset quick action saves into the organization workspace',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CorporateEnterpriseScreen(organizationId: 'org-a'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pump();
      await tester.tap(find.text('Add asset'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Server room sensor');
      await tester.enterText(fields.at(1), 'Temperature sensor - Plant 1');
      await tester.tap(find.text('Save locally'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Facilities'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await tester.pump();
      expect(find.text('Server room sensor'), findsOneWidget);
    },
  );
}
