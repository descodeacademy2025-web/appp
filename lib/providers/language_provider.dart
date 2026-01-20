import 'package:flutter/material.dart';
import '../services/json_storage_service.dart';

/// Provider for managing app language/locale
class LanguageProvider with ChangeNotifier {
  static const String _languageKey = 'app_language';
  Locale _locale = const Locale('en');

  // Getters
  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isEnglish => _locale.languageCode == 'en';

  /// Initialize language from storage
  Future<void> initialize() async {
    try {
      final savedLanguage =
          await JsonStorageService.readJson(key: _languageKey);
      if (savedLanguage != null) {
        final languageCode = savedLanguage as String;
        _locale = Locale(languageCode);
        print('Language loaded: $languageCode');
      } else {
        _locale = const Locale('en');
      }
      notifyListeners();
    } catch (e) {
      print('Error loading language: $e');
      _locale = const Locale('en');
    }
  }

  /// Change language
  Future<void> changeLanguage(String languageCode) async {
    try {
      _locale = Locale(languageCode);
      await JsonStorageService.writeJson(
        key: _languageKey,
        data: languageCode,
      );
      print('Language changed to: $languageCode');
      notifyListeners();
    } catch (e) {
      print('Error changing language: $e');
    }
  }

  /// Toggle between Arabic and English
  Future<void> toggleLanguage() async {
    final newLanguage = isArabic ? 'en' : 'ar';
    await changeLanguage(newLanguage);
  }

  /// Get direction (LTR for English, RTL for Arabic)
  TextDirection get textDirection => isArabic ? TextDirection.rtl : TextDirection.ltr;

  /// Get text alignment
  TextAlign get textAlign => isArabic ? TextAlign.right : TextAlign.left;

  /// Get main axis alignment
  MainAxisAlignment get mainAxisAlignment =>
      isArabic ? MainAxisAlignment.end : MainAxisAlignment.start;
}
