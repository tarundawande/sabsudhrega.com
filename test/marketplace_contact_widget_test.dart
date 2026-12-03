import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/marketplace_tracking.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'English and Hindi contact panels observe scoped grants and relock on cancellation',
    (t) async {
      for (final lang in ['en', 'hi']) {
        SharedPreferences.setMockInitialValues({});
        await DemoSessionStore.save(DemoAccountRepository.accounts.first);
        final store = (await MarketplaceStore.current())!;
        await t.pumpWidget(
          MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListView(
                children: [
                  for (final id in ['technician-2', 'company-2'])
                    ProtectedContact(provider: id, guest: false, onPost: () {}),
                  ProtectedContact(
                    provider: 'technician-2',
                    guest: true,
                    onPost: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final locked = find.text(
          lang == 'hi' ? 'संपर्क लॉक है' : 'Contact locked',
        );
        expect(locked, findsNWidgets(3));
        expect(find.textContaining('@'), findsNothing);
        final r = await store.submit(
          RequirementInput(
            title: 'Fan repair',
            description: 'The fan will not start.',
            category: 'Electrical',
            subcategory: 'Repair',
            area: 'Pune',
            address: 'Demo Avenue',
            when: DateTime.now().add(const Duration(days: 1)),
            type: ProviderChoice.individual,
            channels: {Channel.email},
            consent: true,
            directId: 'technician-2',
          ),
        );
        await t.pumpAndSettle();
        expect(locked, findsNWidgets(2));
        expect(find.text('technician-2@example.invalid'), findsOneWidget);
        expect(find.textContaining('555-01'), findsNothing);
        await store.cancel(r.id);
        await t.pumpAndSettle();
        expect(locked, findsNWidgets(3));
        expect(find.textContaining('@'), findsNothing);
        await t.pumpWidget(const SizedBox());
      }
    },
  );
}
