import 'package:sabsudhrega_frontend/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/localization/locale_controller.dart';
import 'package:sabsudhrega_frontend/features/splash/presentation/splash_screen.dart';
import 'package:sabsudhrega_frontend/features/demo_data/demo_data_store.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await localeController.load();
  await DemoDataStore.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: localeController,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'Sabsudhrega',
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          home: const SplashScreen(),
        );
      },
    );
  }
}
