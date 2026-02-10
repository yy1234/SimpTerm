import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'settings.theme_mode';
const _localeKey = 'settings.locale';
const _terminalThemeIdKey = 'settings.terminal_theme_id';
const _terminalFontSizeKey = 'settings.terminal_font_size';
const _terminalCursorStyleKey = 'settings.terminal_cursor_style';
const _terminalRecentThemeIdsKey = 'settings.terminal_recent_theme_ids';
const _terminalReconnectMaxAttemptsKey =
    'settings.terminal_reconnect_max_attempts';
const _terminalReconnectBaseDelaySecondsKey =
    'settings.terminal_reconnect_base_delay_seconds';

class AppSettings {
  static const String defaultTerminalThemeId = 'system';
  static const double defaultTerminalFontSize = 14;
  static const String defaultTerminalCursorStyle = 'block';
  static const int defaultTerminalReconnectMaxAttempts = 3;
  static const int defaultTerminalReconnectBaseDelaySeconds = 1;

  final ThemeMode themeMode;
  final Locale locale;
  final String terminalThemeId;
  final double terminalFontSize;
  final String terminalCursorStyle;
  final List<String> terminalRecentThemeIds;
  final int terminalReconnectMaxAttempts;
  final int terminalReconnectBaseDelaySeconds;

  const AppSettings({
    required this.themeMode,
    required this.locale,
    required this.terminalThemeId,
    required this.terminalFontSize,
    required this.terminalCursorStyle,
    required this.terminalRecentThemeIds,
    required this.terminalReconnectMaxAttempts,
    required this.terminalReconnectBaseDelaySeconds,
  });

  static const AppSettings defaults = AppSettings(
    themeMode: ThemeMode.system,
    locale: Locale('en'),
    terminalThemeId: defaultTerminalThemeId,
    terminalFontSize: defaultTerminalFontSize,
    terminalCursorStyle: defaultTerminalCursorStyle,
    terminalRecentThemeIds: <String>[],
    terminalReconnectMaxAttempts: defaultTerminalReconnectMaxAttempts,
    terminalReconnectBaseDelaySeconds: defaultTerminalReconnectBaseDelaySeconds,
  );

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    String? terminalThemeId,
    double? terminalFontSize,
    String? terminalCursorStyle,
    List<String>? terminalRecentThemeIds,
    int? terminalReconnectMaxAttempts,
    int? terminalReconnectBaseDelaySeconds,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      terminalThemeId: terminalThemeId ?? this.terminalThemeId,
      terminalFontSize: terminalFontSize ?? this.terminalFontSize,
      terminalCursorStyle: terminalCursorStyle ?? this.terminalCursorStyle,
      terminalRecentThemeIds: List.unmodifiable(
        terminalRecentThemeIds ?? this.terminalRecentThemeIds,
      ),
      terminalReconnectMaxAttempts:
          terminalReconnectMaxAttempts ?? this.terminalReconnectMaxAttempts,
      terminalReconnectBaseDelaySeconds:
          terminalReconnectBaseDelaySeconds ??
          this.terminalReconnectBaseDelaySeconds,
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

  void setTerminalThemeId(String id) {
    state = state.copyWith(terminalThemeId: id);
    _prefs.setString(_terminalThemeIdKey, id);
    recordTerminalThemeUsage(id);
  }

  void setTerminalFontSize(double size) {
    final normalized = _normalizeTerminalFontSize(size);
    state = state.copyWith(terminalFontSize: normalized);
    _prefs.setDouble(_terminalFontSizeKey, normalized);
  }

  void setTerminalCursorStyle(String style) {
    final normalized = _normalizeCursorStyle(style);
    state = state.copyWith(terminalCursorStyle: normalized);
    _prefs.setString(_terminalCursorStyleKey, normalized);
  }

  void setTerminalReconnectMaxAttempts(int attempts) {
    final normalized = _normalizeTerminalReconnectMaxAttempts(attempts);
    state = state.copyWith(terminalReconnectMaxAttempts: normalized);
    _prefs.setInt(_terminalReconnectMaxAttemptsKey, normalized);
  }

  void setTerminalReconnectBaseDelaySeconds(int seconds) {
    final normalized = _normalizeTerminalReconnectBaseDelaySeconds(seconds);
    state = state.copyWith(terminalReconnectBaseDelaySeconds: normalized);
    _prefs.setInt(_terminalReconnectBaseDelaySecondsKey, normalized);
  }

  void recordTerminalThemeUsage(String themeId) {
    final normalizedThemeId = themeId.trim();
    if (normalizedThemeId.isEmpty || normalizedThemeId == 'system') return;

    final next = _normalizeRecentThemeIds([
      normalizedThemeId,
      ...state.terminalRecentThemeIds,
    ]);

    state = state.copyWith(terminalRecentThemeIds: next);
    _prefs.setStringList(_terminalRecentThemeIdsKey, next);
  }

  AppSettings _readSettings() {
    final rawTheme = _prefs.getString(_themeKey);
    final rawLocale = _prefs.getString(_localeKey);
    final rawTerminalThemeId = _prefs.getString(_terminalThemeIdKey);
    final rawTerminalFontSize = _prefs.getDouble(_terminalFontSizeKey);
    final rawTerminalCursorStyle = _prefs.getString(_terminalCursorStyleKey);
    final rawTerminalRecentThemeIds = _prefs.getStringList(
      _terminalRecentThemeIdsKey,
    );
    final rawTerminalReconnectMaxAttempts = _prefs.getInt(
      _terminalReconnectMaxAttemptsKey,
    );
    final rawTerminalReconnectBaseDelaySeconds = _prefs.getInt(
      _terminalReconnectBaseDelaySecondsKey,
    );

    return AppSettings(
      themeMode: _parseThemeMode(rawTheme) ?? ThemeMode.system,
      locale: _parseLocale(rawLocale) ?? const Locale('en'),
      terminalThemeId: rawTerminalThemeId ?? AppSettings.defaultTerminalThemeId,
      terminalFontSize: _normalizeTerminalFontSize(rawTerminalFontSize),
      terminalCursorStyle: _normalizeCursorStyle(rawTerminalCursorStyle),
      terminalRecentThemeIds: _normalizeRecentThemeIds(
        rawTerminalRecentThemeIds,
      ),
      terminalReconnectMaxAttempts: _normalizeTerminalReconnectMaxAttempts(
        rawTerminalReconnectMaxAttempts,
      ),
      terminalReconnectBaseDelaySeconds:
          _normalizeTerminalReconnectBaseDelaySeconds(
            rawTerminalReconnectBaseDelaySeconds,
          ),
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

  double _normalizeTerminalFontSize(double? value) {
    final safe = value ?? AppSettings.defaultTerminalFontSize;
    return safe.clamp(10.0, 24.0).toDouble();
  }

  String _normalizeCursorStyle(String? value) {
    return switch (value) {
      'block' => 'block',
      'underline' => 'underline',
      'bar' => 'bar',
      _ => AppSettings.defaultTerminalCursorStyle,
    };
  }

  int _normalizeTerminalReconnectMaxAttempts(int? value) {
    final safe = value ?? AppSettings.defaultTerminalReconnectMaxAttempts;
    return safe.clamp(0, 10);
  }

  int _normalizeTerminalReconnectBaseDelaySeconds(int? value) {
    final safe = value ?? AppSettings.defaultTerminalReconnectBaseDelaySeconds;
    return safe.clamp(1, 10);
  }

  List<String> _normalizeRecentThemeIds(List<String>? value) {
    const maxCount = 5;
    final ids = value ?? const <String>[];
    final normalized = <String>[];

    for (final raw in ids) {
      final id = raw.trim();
      if (id.isEmpty || id == 'system') continue;
      if (normalized.contains(id)) continue;
      normalized.add(id);
      if (normalized.length == maxCount) break;
    }

    return List.unmodifiable(normalized);
  }
}
