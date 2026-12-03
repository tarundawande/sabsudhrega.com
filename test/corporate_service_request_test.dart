import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_service_request_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_service_request.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_service_request_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  const provider = CorporateProvider(
    id: 'CP-1',
    name: 'CoolCare Services Pvt. Ltd.',
    verified: true,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('service request repository persists and advances requests', () async {
    const repository = CorporateServiceRequestRepository();
    final request = CorporateServiceRequest(
      id: 'SR-1',
      providerId: provider.id,
      providerName: provider.name,
      service: 'AC repair',
      branch: 'Plant 1',
      requirements: 'AC is not cooling in the server room.',
      preferredDate: '25 Nov 2026',
      preferredTime: '10:00 AM - 12:00 PM',
      attachments: const ['ac-photo.jpg'],
      status: CorporateServiceRequestStatus.submitted,
      createdAt: DateTime(2026, 11, 23),
    );

    await repository.saveDraft(<String, dynamic>{
      'providerId': provider.id,
      'requirements': request.requirements,
    });
    expect((await repository.loadDraft())?['providerId'], provider.id);
    await repository.submit(request);
    expect((await repository.loadRequests()).single.providerId, provider.id);
    expect(
      (await repository.advanceStatus(request.id))?.status,
      CorporateServiceRequestStatus.assigned,
    );
  });

  testWidgets('one-time service form validates, reviews, and submits', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CorporateOneTimeServiceScreen(provider: provider),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(
      find.text('Describe the requirements in at least 10 characters.'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('service-request-requirements')),
      'Inspect the AC unit in the server room.',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(find.text('Review service request'), findsOneWidget);
    await tester.tap(find.text('Submit demo request'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Demo request submitted locally'),
      findsOneWidget,
    );
  });
}
