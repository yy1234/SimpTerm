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
  });

  test('persists updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    controller.setThemeMode(ThemeMode.dark);
    controller.setLocale(const Locale('zh'));

    expect(prefs.getString('settings.theme_mode'), 'dark');
    expect(prefs.getString('settings.locale'), 'zh');
  });
}
