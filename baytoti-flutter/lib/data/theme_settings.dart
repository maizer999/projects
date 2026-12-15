import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted user preferences for theming. Preset (legacy swatch picker)
/// stays for backwards compatibility with the existing settings screen;
/// [modeKey] is the new light/dark/system toggle added with the redesign.
class ThemeSettings {
  static const _presetKey = 'bayti_theme_preset';
  static const _defaultPreset = 'teal';

  static const _modeKey = 'bayti_theme_mode';
  static const _defaultMode = 'system';

  static Future<String> get() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_presetKey) ?? _defaultPreset;
  }

  static Future<void> set(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presetKey, id);
  }

  static Future<ThemeMode> getMode() async {
    final prefs = await SharedPreferences.getInstance();
    return _decodeMode(prefs.getString(_modeKey) ?? _defaultMode);
  }

  static Future<void> setMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, _encodeMode(mode));
  }

  static ThemeMode _decodeMode(String raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _encodeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
