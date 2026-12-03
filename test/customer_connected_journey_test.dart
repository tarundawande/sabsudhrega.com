import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/marketplace_tracking.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/booking_workspace.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'New local buyer returns after logout and can review the matched quote in compact English and Hindi layouts',
    (t) async {
      const data = CustomerRegistrationData(
        fullName: 'Demo Buyer',
        verifiedEmail: 'buyer@example.invalid',
        savedAddresses: [
          CustomerAddress(
            label: 'Home',
            state: 'MH',
            city: 'Pune',
            area: 'Baner',
            pincode: '411045',
            street: 'Demo Road',
            house: '5',
          ),
        ],
      );
      final a = await DemoSessionStore.registerBuyer(data);
      await DemoSessionStore.clear();
      expect(await DemoSessionStore.load(), isNull);
      final returning = await DemoSessionStore.lookup(
        const VerifiedIdentity(
          type: AuthIdentityType.email,
          value: 'BUYER@example.invalid',
        ),
      );
      expect(returning!.id, a.id);
      await DemoSessionStore.save(returning);
      final store = (await MarketplaceStore.current())!;
      var r = await store.submit(
        RequirementInput(
          title: 'Fan service',
          description: 'The fan rattles during use.',
          category: 'Electrical',
          subcategory: 'Repair',
          area: 'Pune',
          address: '5 Demo Road',
          when: DateTime.now().add(const Duration(days: 1)),
          type: ProviderChoice.individual,
          channels: {Channel.message},
          consent: true,
        ),
      );
      r = await store.respond(r.id, r.offered!, r.deadline!, LeadAction.accept);
      r = await store.perform(r, JobAction.issueQuote);
      t.view.physicalSize = const Size(320, 740);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final lang in ['hi', 'en']) {
        await t.pumpWidget(
          MaterialApp(
            key: ValueKey(lang),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MarketTracking(r.id),
          ),
        );
        await t.pumpAndSettle();
        expect(find.byType(BookingPanel), findsOneWidget);
        expect(
          find.textContaining(lang == 'hi' ? 'कोटेशन #1' : 'Quotation #1'),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      }
      await t.ensureVisible(find.text('Accept quotation'));
      await t.pumpAndSettle();
      await t.tap(find.text('Accept quotation'));
      await t.pumpAndSettle();
      expect(find.text('Confirm booking'), findsOneWidget);
      expect((await store.list()).single.state, MarketState.quotation);
      await t.ensureVisible(find.text('Confirm booking'));
      await t.pumpAndSettle();
      await t.tap(find.text('Confirm booking'));
      await t.pumpAndSettle();
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      expect((await store.list()).single.state, MarketState.confirmed);
      expect(t.takeException(), isNull);
    },
  );
}
