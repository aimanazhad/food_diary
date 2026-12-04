
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'food_diary_theme';

  final SharedPreferencesAsync _preferences =
      SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  // ==========================================
  // LOAD SAVED THEME
  // ==========================================

  Future<void> loadTheme() async {
    try {
      final savedTheme =
          await _preferences.getString(_themeKey);

      switch (savedTheme) {
        case 'light':
          _themeMode = ThemeMode.light;
          break;

        case 'dark':
          _themeMode = ThemeMode.dark;
          break;

        case 'system':
          _themeMode = ThemeMode.system;
          break;

        default:
          _themeMode = ThemeMode.light;
      }
    } catch (e) {
      // Use Light Mode if saved settings cannot be loaded.
      _themeMode = ThemeMode.light;

      debugPrint('Unable to load theme: $e');
    }

    notifyListeners();
  }

  // ==========================================
  // CHANGE AND SAVE THEME
  // ==========================================

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_isSaving || _themeMode == mode) return;

    _isSaving = true;
    notifyListeners();

    try {
      await _preferences.setString(
        _themeKey,
        mode.name,
      );

      _themeMode = mode;

    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // ==========================================
  // LIGHT MODE
  // ==========================================

  Future<void> setLightMode() async {
    await setThemeMode(ThemeMode.light);
  }

  // ==========================================
  // DARK MODE
  // ==========================================

  Future<void> setDarkMode() async {
    await setThemeMode(ThemeMode.dark);
  }

  // ==========================================
  // SYSTEM DEFAULT MODE
  // ==========================================

  Future<void> setSystemMode() async {
    await setThemeMode(ThemeMode.system);
  }

  // ==========================================
  // CURRENT THEME NAME
  // ==========================================

  String get themeName {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light Mode';

      case ThemeMode.dark:
        return 'Dark Mode';

      case ThemeMode.system:
        return 'System Default';
    }
  }
}

// Global theme service
final ThemeService themeService = ThemeService();
