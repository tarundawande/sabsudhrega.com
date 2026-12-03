import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_profile_editor.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  final account = DemoAccountRepository.accounts.first;

  setUp(() {
    DemoProfileStore.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'profile store keeps identity fields and normalizes editable fields',
    () {
      final updated = DemoProfileStore.save(
        account,
        displayName: '  New Customer  ',
        email: '  NEW@EXAMPLE.COM ',
      );

      expect(updated.displayName, 'New Customer');
      expect(updated.email, 'new@example.com');
      expect(updated.mobileNumber, account.mobileNumber);
      expect(DemoProfileStore.current(account).displayName, 'New Customer');
    },
  );

  test('profile store keeps role-specific details', () {
    DemoProfileStore.save(
      account,
      displayName: account.displayName,
      email: account.email,
      details: const DemoProfileDetails(
        address: '12 Demo Street',
        city: 'Pune',
      ),
    );

    expect(DemoProfileStore.details(account).address, '12 Demo Street');
    expect(DemoProfileStore.details(account).city, 'Pune');
  });

  test(
    'profile store restores saved details after memory is cleared',
    () async {
      final saved = await DemoProfileStore.savePersisted(
        account,
        displayName: 'Persistent Customer',
        email: 'persistent@example.com',
        details: const DemoProfileDetails(
          addresses: ['12 Demo Street'],
          notificationsEnabled: false,
        ),
      );
      DemoProfileStore.clear();
      final restored = await DemoProfileStore.load(saved);

      expect(restored.displayName, 'Persistent Customer');
      expect(DemoProfileStore.details(saved).addresses, ['12 Demo Street']);
      expect(DemoProfileStore.details(saved).notificationsEnabled, isFalse);
    },
  );

  testWidgets('editor validates and saves a local profile', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: DemoProfileEditor(account: account),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('profile-name-field')), '');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(
      find.text('Enter a name and a valid email address.'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('profile-name-field')),
      'Updated Customer',
    );
    await tester.enterText(
      find.byKey(const Key('profile-email-field')),
      'updated@example.com',
    );
    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.byType(DemoProfileEditor), findsNothing);
    expect(DemoProfileStore.current(account).displayName, 'Updated Customer');
  });

  testWidgets('customer editor exposes detailed address fields', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DemoProfileEditor(account: account),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-address-field')), findsOneWidget);
    expect(find.byKey(const Key('profile-city-field')), findsOneWidget);
  });
}
