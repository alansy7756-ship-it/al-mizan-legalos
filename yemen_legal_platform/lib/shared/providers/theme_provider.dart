import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  final SharedPreferences? prefs;

  ThemeProvider({this.prefs}) {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  ThemeData get themeData {
    return switch (_themeMode) {
      ThemeMode.light => AppTheme.lightTheme,
      ThemeMode.dark => AppTheme.darkTheme,
      ThemeMode.system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark
            ? AppTheme.darkTheme
            : AppTheme.lightTheme,
    };
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _saveTheme();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _saveTheme();
    notifyListeners();
  }

  void _loadTheme() {
    final themeString = prefs?.getString(AppConstants.keyTheme);
    if (themeString != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.toString() == themeString,
        orElse: () => ThemeMode.light,
      );
    }
  }

  void _saveTheme() {
    prefs?.setString(AppConstants.keyTheme, _themeMode.toString());
  }
}
