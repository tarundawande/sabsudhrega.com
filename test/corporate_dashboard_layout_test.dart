import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_enterprise_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpDashboard(
    WidgetTester tester, {
    required Size size,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('hi')],
          home: const CorporateEnterpriseScreen(
            organizationId: 'org-layout',
            organizationName: 'Layout Organization',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
  });

  testWidgets('compact, standard and large widths keep KPI cards compact', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 800),
      Size(390, 844),
      Size(840, 1000),
    ]) {
      await pumpDashboard(tester, size: size);
      final cards = find.byType(Card);
      expect(cards, findsNWidgets(9));
      for (final card in cards.evaluate()) {
        final height = tester.getSize(find.byWidget(card.widget)).height;
        expect(height, greaterThanOrEqualTo(88));
        expect(height, lessThan(150));
      }
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byTooltip('Back'), findsNothing);
    }
  });

  testWidgets('English Home is English-only and exposes module entry points', (
    tester,
  ) async {
    await pumpDashboard(tester, size: const Size(390, 844));

    expect(find.text('Operational overview'), findsOneWidget);
    expect(find.text('संगठन कार्यक्षेत्र'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();

    expect(find.text('Create service request'), findsOneWidget);
    expect(find.text('Service requests'), findsOneWidget);
    expect(find.text('Invoices & payments'), findsOneWidget);
    expect(find.text('Settings & support'), findsOneWidget);
  });

  testWidgets(
    'Hindi Home localizes dashboard headings and remains renderable',
    (tester) async {
      await pumpDashboard(
        tester,
        size: const Size(390, 844),
        locale: const Locale('hi'),
        textScale: 1.25,
      );

      expect(find.text('ऑपरेशनल सारांश'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();

      expect(find.text('सेवा अनुरोध बनाएँ'), findsOneWidget);
      expect(find.text('त्वरित पहुँच'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
