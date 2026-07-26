import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('ar', '');
  final SharedPreferences? prefs;

  LocaleProvider({this.prefs}) {
    _loadLocale();
  }

  Locale get locale => _locale;

  bool get isArabic => _locale.languageCode == 'ar';

  void setLocale(Locale locale) {
    _locale = locale;
    _saveLocale();
    notifyListeners();
  }

  void toggleLanguage() {
    if (_locale.languageCode == 'ar') {
      _locale = const Locale('en', '');
    } else {
      _locale = const Locale('ar', '');
    }
    _saveLocale();
    notifyListeners();
  }

  void _loadLocale() {
    final localeString = prefs?.getString(AppConstants.keyLocale);
    if (localeString != null) {
      _locale = Locale(localeString);
    }
  }

  void _saveLocale() {
    prefs?.setString(AppConstants.keyLocale, _locale.languageCode);
  }
}
