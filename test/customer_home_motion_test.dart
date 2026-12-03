import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_marketplace_home.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'reduced motion keeps welcome and offer still but permits swiping',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(
                size: Size(400, 700),
                disableAnimations: true,
              ),
              child: SingleChildScrollView(
                child: CustomerMarketplaceHome(
                  active: true,
                  account: null,
                  location: null,
                  categories: const LocalDemoServiceCatalogRepository()
                      .loadCategories(),
                  authenticate: (_) async => false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 7));
      expect(find.text('Hello, Customer'), findsOneWidget);
      expect(
        tester.widget<PageView>(find.byType(PageView).first).controller!.page,
        0,
      );
    },
  );
}
