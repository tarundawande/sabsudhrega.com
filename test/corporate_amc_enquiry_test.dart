import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_amc_enquiry_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_amc_enquiry.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_inner_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'AMC enquiry repository persists drafts, submissions, and status',
    () async {
      const repository = CorporateAmcEnquiryRepository();
      final now = DateTime(2026, 11, 23);
      final draft = CorporateAmcEnquiry(
        id: 'AMC-1',
        providerId: 'CP-1',
        providerName: 'CoolCare Services Pvt. Ltd.',
        equipment: 'Plant 1 split AC',
        branch: 'Plant 1',
        frequency: 'Quarterly',
        notes: 'Include filter cleaning',
        status: CorporateAmcEnquiryStatus.draft,
        createdAt: now,
        updatedAt: now,
      );

      await repository.saveDraft(draft);
      expect(
        (await repository.loadDraft('CP-1'))?.equipment,
        'Plant 1 split AC',
      );

      final submitted = await repository.submit(draft);
      expect(submitted.status, CorporateAmcEnquiryStatus.submitted);
      expect((await repository.loadEnquiries()).single.providerId, 'CP-1');
      expect(await repository.loadDraft('CP-1'), isNull);

      final updated = await repository.updateStatus(
        submitted.id,
        CorporateAmcEnquiryStatus.quoted,
      );
      expect(updated?.status, CorporateAmcEnquiryStatus.quoted);
      expect(
        (await repository.loadEnquiries()).single.status,
        CorporateAmcEnquiryStatus.quoted,
      );
    },
  );

  testWidgets(
    'my enquiries lists provider-linked enquiry and advances status',
    (tester) async {
      const repository = CorporateAmcEnquiryRepository();
      final now = DateTime(2026, 11, 23);
      await repository.submit(
        CorporateAmcEnquiry(
          id: 'AMC-2',
          providerId: 'CP-1',
          providerName: 'CoolCare Services Pvt. Ltd.',
          equipment: 'Electrical panel',
          branch: 'Plant 2',
          frequency: 'Monthly',
          notes: '',
          status: CorporateAmcEnquiryStatus.draft,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CorporateMyAmcEnquiriesScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('CoolCare Services Pvt. Ltd.'), findsOneWidget);
      await tester.tap(find.text('CoolCare Services Pvt. Ltd.'));
      await tester.pumpAndSettle();
      expect(find.text('Submitted'), findsWidgets);
      await tester.dragFrom(const Offset(400, 520), const Offset(0, -240));
      await tester.pump();
      await tester.tap(find.text('Simulate next status'));
      await tester.pumpAndSettle();
      expect(find.text('Under review'), findsWidgets);
    },
  );
}
