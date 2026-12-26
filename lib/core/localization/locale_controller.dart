import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../../data/services/storage_service.dart';
import '../constants/app_constants.dart';

class LocaleController extends ChangeNotifier {
  LocaleController(this._storageService);

  final StorageService _storageService;
  Locale _locale = const Locale(AppConstants.defaultLocaleCode);

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == AppConstants.arabicLocaleCode;

  Future<void> init() async {
    final String? savedCode = _storageService.getLanguageCode();
    if (savedCode == AppConstants.arabicLocaleCode ||
        savedCode == AppConstants.englishLocaleCode) {
      _locale = Locale(savedCode!);
    } else {
      final String deviceCode = PlatformDispatcher.instance.locale.languageCode;
      _locale = Locale(
        deviceCode == AppConstants.arabicLocaleCode
            ? AppConstants.arabicLocaleCode
            : AppConstants.englishLocaleCode,
      );
      await _storageService.setLanguageCode(_locale.languageCode);
    }
    notifyListeners();
  }

  Future<void> setLocale(String languageCode) async {
    if (languageCode != AppConstants.arabicLocaleCode &&
        languageCode != AppConstants.englishLocaleCode) {
      return;
    }
    if (_locale.languageCode == languageCode) return;
    _locale = Locale(languageCode);
    await _storageService.setLanguageCode(languageCode);
    notifyListeners();
  }

  Future<void> toggleLocale() async {
    final String next = isArabic
        ? AppConstants.englishLocaleCode
        : AppConstants.arabicLocaleCode;
    await setLocale(next);
  }
}
