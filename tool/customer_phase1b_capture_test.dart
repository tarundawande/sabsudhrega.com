import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';
import 'package:sabsudhrega_frontend/features/customer/data/public_professional_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_service_screens.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_portfolio_screens.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/professional_reviews_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in ['Inter', 'NotoSansDevanagari', 'MaterialIcons']) {
      await (FontLoader(font)..addFont(
            rootBundle.load(
              font == 'MaterialIcons'
                  ? 'fonts/MaterialIcons-Regular.otf'
                  : 'assets/fonts/$font.ttf',
            ),
          ))
          .load();
    }
  });
  const phase = String.fromEnvironment('PHASE', defaultValue: 'after');
  for (final language in ['en', 'hi']) {
    testWidgets('Phase 1B $phase $language captures', (t) async {
      // Explicit recording harness, not application preference initialization.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final work =
          (await const DemoCustomerDiscoveryRepository().loadWorkShowcase())
              .firstWhere((w) => w.providerId == 'technician-2');
      final cases = <String, Widget>{
        'technician': const TechnicianProfileScreen(
          technicianId: 'technician-2',
          location: 'Kothrud, Pune',
        ),
        'company': const TechnicianProfileScreen(
          technicianId: 'company-1',
          location: 'Kothrud, Pune',
        ),
        'work': WorkDetailScreen(item: work),
      };
      if (phase == 'after') {
        final company = (await const DemoPublicProfessionalRepository().find(
          'company-1',
        ))!;
        cases.addAll({
          'service': ProfessionalServiceDetailScreen(
            providerId: company.identity.id,
            serviceId: company.services.first.id,
          ),
          'portfolio': ProfessionalPortfolioScreen(
            providerId: company.identity.id,
          ),
          'reviews': const ProfessionalReviewsScreen(
            providerId: 'technician-2',
          ),
          'viewer': PublicImageViewer(
            images: company.projects.first.images,
            title: company.projects.first.title.text(language),
            initialIndex: 1,
          ),
        });
      }
      for (final entry in cases.entries) {
        await t.pumpWidget(
          MaterialApp(
            key: ValueKey('${entry.key}-$language'),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: entry.value,
          ),
        );
        await t.pumpAndSettle();
        await t.runAsync(() async {
          for (final image in t.widgetList<Image>(find.byType(Image))) {
            await precacheImage(
              image.image,
              t.element(find.byType(MaterialApp)),
            );
          }
        });
        await t.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../docs/customer_phase_1b/$phase/widget/${entry.key}_$language.png',
          ),
        );
      }
    });
  }
}
