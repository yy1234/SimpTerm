import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'settings.theme_mode';
const _localeKey = 'settings.locale';

class AppSettings {
  final ThemeMode themeMode;
  final Locale locale;

  const AppSettings({required this.themeMode, required this.locale});

  static const AppSettings defaults = AppSettings(
    themeMode: ThemeMode.system,
    locale: Locale('en'),
  );

  AppSettings copyWith({ThemeMode? themeMode, Locale? locale}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }
}

class AppSettingsController extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;

  AppSettingsController(this._prefs) : super(AppSettings.defaults) {
    state = _readSettings();
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setString(_themeKey, mode.name);
  }

  void setLocale(Locale locale) {
    state = state.copyWith(locale: locale);
    _prefs.setString(_localeKey, locale.languageCode);
  }

  AppSettings _readSettings() {
    final rawTheme = _prefs.getString(_themeKey);
    final rawLocale = _prefs.getString(_localeKey);

    return AppSettings(
      themeMode: _parseThemeMode(rawTheme) ?? ThemeMode.system,
      locale: _parseLocale(rawLocale) ?? const Locale('en'),
    );
  }

  ThemeMode? _parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
  }

  Locale? _parseLocale(String? value) {
    return switch (value) {
      'en' => const Locale('en'),
      'zh' => const Locale('zh'),
      _ => null,
    };
  }
}
