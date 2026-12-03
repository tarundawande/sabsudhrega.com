import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/data/corporate_service_request_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_service_request.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_inner_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('invitations screen uses the organization partition', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CorporateInvitationsScreen(organizationId: 'org-42'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(
      (await DemoCorporateRepository(
        organizationId: 'org-42',
      ).loadInvitations()).single.status,
      'Accepted',
    );
  });

  testWidgets('service history filters and opens request detail', (
    tester,
  ) async {
    const organizationId = 'org-history';
    await const CorporateServiceRequestRepository(
      organizationId: organizationId,
    ).submit(
      CorporateServiceRequest(
        id: 'REQ-42',
        providerId: 'CP-1',
        providerName: 'CoolCare Services Pvt. Ltd.',
        service: 'AC repair',
        branch: 'Plant 1',
        requirements: 'Restore cooling',
        preferredDate: '10 Dec 2026',
        preferredTime: '10:00',
        attachments: const <String>[],
        status: CorporateServiceRequestStatus.completed,
        createdAt: DateTime(2026, 12, 2),
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CorporateServiceHistoryScreen(organizationId: organizationId),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('completed'));
    await tester.pump();
    expect(find.text('AC repair'), findsOneWidget);
    await tester.tap(find.text('AC repair'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Restore cooling'), findsOneWidget);
    expect(find.textContaining('REQ-42'), findsOneWidget);
  });

  test('invitations retain organization-scoped status', () async {
    const orgA = 'org-a';
    const orgB = 'org-b';
    final repoA = DemoCorporateRepository(organizationId: orgA);
    final repoB = DemoCorporateRepository(organizationId: orgB);
    await repoA.updateInvitationStatus('INVITE-1', 'Accepted');

    expect((await repoA.loadInvitations()).single.status, 'Accepted');
    expect((await repoB.loadInvitations()).single.status, 'Pending');
  });
}
