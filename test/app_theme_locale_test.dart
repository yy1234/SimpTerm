import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/app.dart';
import 'package:simptem/core/di/settings_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app uses settings locale and theme', (tester) async {
    SharedPreferences.setMockInitialValues({
      'settings.theme_mode': 'dark',
      'settings.locale': 'zh',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      SimpTermApp(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      ),
    );

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('zh'));
  });
}
