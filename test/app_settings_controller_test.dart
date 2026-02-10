import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/settings/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to system theme and english locale', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    expect(controller.state.themeMode, ThemeMode.system);
    expect(controller.state.locale, const Locale('en'));
    expect(
      controller.state.terminalThemeId,
      AppSettings.defaultTerminalThemeId,
    );
    expect(
      controller.state.terminalFontSize,
      AppSettings.defaultTerminalFontSize,
    );
    expect(
      controller.state.terminalCursorStyle,
      AppSettings.defaultTerminalCursorStyle,
    );
    expect(
      controller.state.terminalReconnectMaxAttempts,
      AppSettings.defaultTerminalReconnectMaxAttempts,
    );
    expect(
      controller.state.terminalReconnectBaseDelaySeconds,
      AppSettings.defaultTerminalReconnectBaseDelaySeconds,
    );
    expect(controller.state.terminalRecentThemeIds, isEmpty);
  });

  test('persists updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    controller.setThemeMode(ThemeMode.dark);
    controller.setLocale(const Locale('zh'));
    controller.setTerminalThemeId('dracula');
    controller.setTerminalFontSize(18);
    controller.setTerminalCursorStyle('bar');
    controller.setTerminalReconnectMaxAttempts(6);
    controller.setTerminalReconnectBaseDelaySeconds(4);

    expect(prefs.getString('settings.theme_mode'), 'dark');
    expect(prefs.getString('settings.locale'), 'zh');
    expect(prefs.getString('settings.terminal_theme_id'), 'dracula');
    expect(prefs.getDouble('settings.terminal_font_size'), 18);
    expect(prefs.getString('settings.terminal_cursor_style'), 'bar');
    expect(prefs.getInt('settings.terminal_reconnect_max_attempts'), 6);
    expect(prefs.getInt('settings.terminal_reconnect_base_delay_seconds'), 4);
  });

  test('records recent terminal themes in MRU order', () async {
    SharedPreferences.setMockInitialValues({
      'settings.terminal_recent_theme_ids': ['nord'],
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    controller.recordTerminalThemeUsage('dracula');
    controller.recordTerminalThemeUsage('one_dark');
    controller.recordTerminalThemeUsage('dracula');

    expect(controller.state.terminalRecentThemeIds, [
      'dracula',
      'one_dark',
      'nord',
    ]);
    expect(prefs.getStringList('settings.terminal_recent_theme_ids'), [
      'dracula',
      'one_dark',
      'nord',
    ]);
  });

  test('normalizes reconnect settings into safe range', () async {
    SharedPreferences.setMockInitialValues({
      'settings.terminal_reconnect_max_attempts': 99,
      'settings.terminal_reconnect_base_delay_seconds': -2,
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    expect(controller.state.terminalReconnectMaxAttempts, 10);
    expect(controller.state.terminalReconnectBaseDelaySeconds, 1);

    controller.setTerminalReconnectMaxAttempts(-1);
    controller.setTerminalReconnectBaseDelaySeconds(99);

    expect(controller.state.terminalReconnectMaxAttempts, 0);
    expect(controller.state.terminalReconnectBaseDelaySeconds, 10);
  });
}
