import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.category,
    this.isRtl = false,
    this.isAvailable = false,
    this.isPopular = false,
  });

  final String code;
  final String englishName;
  final String nativeName;
  final LanguageCategory category;
  final bool isRtl;
  final bool isAvailable;
  final bool isPopular;
}

enum LanguageCategory { popular, indian, international }

class LocaleController extends ValueNotifier<Locale> {
  LocaleController() : super(const Locale('en'));

  static const String _storageKey = 'selected_locale_code';

  static const List<String> _availableCodes = <String>['en', 'hi'];

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedCode = preferences.getString(_storageKey);

    if (savedCode != null &&
        supportedLanguages.any(
          (language) => language.code == savedCode && language.isAvailable,
        )) {
      value = Locale(savedCode);
      return;
    }

    final deviceCode = ui.PlatformDispatcher.instance.locale.languageCode;
    if (_availableCodes.contains(deviceCode)) {
      value = Locale(deviceCode);
    } else {
      value = const Locale('en');
    }
  }

  Future<void> setLocale(Locale locale) async {
    value = locale;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, locale.languageCode);
  }

  bool isAvailable(String code) => _availableCodes.contains(code);
}

final LocaleController localeController = LocaleController();

const List<SupportedLanguage> supportedLanguages = <SupportedLanguage>[
  SupportedLanguage(
    code: 'en',
    englishName: 'English',
    nativeName: 'English',
    category: LanguageCategory.popular,
    isAvailable: true,
    isPopular: true,
  ),
  SupportedLanguage(
    code: 'hi',
    englishName: 'Hindi',
    nativeName: 'हिन्दी',
    category: LanguageCategory.indian,
    isAvailable: true,
    isPopular: true,
  ),
  SupportedLanguage(
    code: 'es',
    englishName: 'Spanish',
    nativeName: 'Español',
    category: LanguageCategory.international,
    isPopular: true,
  ),
  SupportedLanguage(
    code: 'fr',
    englishName: 'French',
    nativeName: 'Français',
    category: LanguageCategory.international,
    isPopular: true,
  ),
  SupportedLanguage(
    code: 'ar',
    englishName: 'Arabic',
    nativeName: 'العربية',
    category: LanguageCategory.international,
    isRtl: true,
    isPopular: true,
  ),
  SupportedLanguage(
    code: 'pt',
    englishName: 'Portuguese',
    nativeName: 'Português',
    category: LanguageCategory.international,
    isPopular: true,
  ),
  SupportedLanguage(
    code: 'as',
    englishName: 'Assamese',
    nativeName: 'অসমীয়া',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'bn',
    englishName: 'Bengali',
    nativeName: 'বাংলা',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'brx',
    englishName: 'Bodo',
    nativeName: 'बड़ो',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'doi',
    englishName: 'Dogri',
    nativeName: 'डोगरी',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'gu',
    englishName: 'Gujarati',
    nativeName: 'ગુજરાતી',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'kn',
    englishName: 'Kannada',
    nativeName: 'ಕನ್ನಡ',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'ks',
    englishName: 'Kashmiri',
    nativeName: 'کٲشُر',
    category: LanguageCategory.indian,
    isRtl: true,
  ),
  SupportedLanguage(
    code: 'kok',
    englishName: 'Konkani',
    nativeName: 'कोंकणी',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'mai',
    englishName: 'Maithili',
    nativeName: 'मैथिली',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'ml',
    englishName: 'Malayalam',
    nativeName: 'മലയാളം',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'mni',
    englishName: 'Manipuri',
    nativeName: 'মৈতৈলোন',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'mr',
    englishName: 'Marathi',
    nativeName: 'मराठी',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'ne',
    englishName: 'Nepali',
    nativeName: 'नेपाली',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'or',
    englishName: 'Odia',
    nativeName: 'ଓଡ଼ିଆ',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'pa',
    englishName: 'Punjabi',
    nativeName: 'ਪੰਜਾਬੀ',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'sa',
    englishName: 'Sanskrit',
    nativeName: 'संस्कृतम्',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'sat',
    englishName: 'Santali',
    nativeName: 'ᱥᱟᱱᱛᱟᱲᱤ',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'sd',
    englishName: 'Sindhi',
    nativeName: 'سنڌي',
    category: LanguageCategory.indian,
    isRtl: true,
  ),
  SupportedLanguage(
    code: 'ta',
    englishName: 'Tamil',
    nativeName: 'தமிழ்',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'te',
    englishName: 'Telugu',
    nativeName: 'తెలుగు',
    category: LanguageCategory.indian,
  ),
  SupportedLanguage(
    code: 'ur',
    englishName: 'Urdu',
    nativeName: 'اردو',
    category: LanguageCategory.indian,
    isRtl: true,
  ),
  SupportedLanguage(
    code: 'de',
    englishName: 'German',
    nativeName: 'Deutsch',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'ru',
    englishName: 'Russian',
    nativeName: 'Русский',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'zh',
    englishName: 'Chinese',
    nativeName: '中文',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'ja',
    englishName: 'Japanese',
    nativeName: '日本語',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'ko',
    englishName: 'Korean',
    nativeName: '한국어',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'tr',
    englishName: 'Turkish',
    nativeName: 'Türkçe',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'it',
    englishName: 'Italian',
    nativeName: 'Italiano',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'nl',
    englishName: 'Dutch',
    nativeName: 'Nederlands',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'vi',
    englishName: 'Vietnamese',
    nativeName: 'Tiếng Việt',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'id',
    englishName: 'Indonesian',
    nativeName: 'Bahasa Indonesia',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'th',
    englishName: 'Thai',
    nativeName: 'ไทย',
    category: LanguageCategory.international,
  ),
  SupportedLanguage(
    code: 'fa',
    englishName: 'Persian',
    nativeName: 'فارسی',
    category: LanguageCategory.international,
    isRtl: true,
  ),
];
