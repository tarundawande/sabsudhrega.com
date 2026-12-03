import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_marketplace_models.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/technician_account_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DemoSessionStore.save(
      DemoAccountRepository.accounts.firstWhere(
        (account) => account.id == 'demo_technician',
      ),
    );
  });

  Widget app(Widget home) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  test('availability validation rejects malformed or unsafe values', () {
    expect(
      isValidTechnicianAvailability(
        start: '09:00 AM',
        end: '06:00 PM',
        timezone: 'Asia/Kolkata',
        dailyCapacity: 4,
      ),
      isTrue,
    );
    expect(
      isValidTechnicianAvailability(
        start: '9 AM',
        end: '06:00 PM',
        timezone: 'Asia/Kolkata',
        dailyCapacity: 4,
      ),
      isFalse,
    );
    expect(
      isValidTechnicianAvailability(
        start: '09:00 AM',
        end: '06:00 PM',
        timezone: '',
        dailyCapacity: 0,
      ),
      isFalse,
    );
  });

  testWidgets('availability edits persist under the active account', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'technician_demo_availability:demo_technician:timezone',
      'UTC',
    );
    await preferences.setInt(
      'technician_demo_availability:demo_technician:capacity',
      8,
    );
    await tester.pumpWidget(app(const TechnicianAvailabilityScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Timezone: UTC'), findsOneWidget);
    expect(find.text('Capacity: 8 jobs per day'), findsOneWidget);
  });

  testWidgets('legacy ratings surface uses published data and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        TechnicianRatingsScreen(
          identity: TechnicianIdentity.forAccount('availability-technician'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No published verified reviews yet.'), findsOneWidget);
    expect(find.textContaining('4.8 average rating'), findsNothing);
    expect(find.textContaining('36 completed demo jobs'), findsNothing);
  });
}
