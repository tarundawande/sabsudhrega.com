import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/workforce/presentation/workforce_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  testWidgets('Company workforce uses generated Hindi copy on compact width', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(640, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('hi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CompanyWorkforceScreen(companyId: 'localized-company'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('कार्यबल प्रबंधन'), findsOneWidget);
    expect(find.text('अवलोकन'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
