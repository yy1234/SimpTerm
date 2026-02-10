import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/app_shell.dart';
import 'package:simptem/core/di/settings_providers.dart';

import 'test_app.dart';

void main() {
  testWidgets('bottom nav shows localized labels', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: buildTestApp(const AppShell(), locale: const Locale('zh')),
      ),
    );
    expect(find.text('主机'), findsWidgets);
    expect(find.text('连接'), findsWidgets);
    expect(find.text('我的'), findsWidgets);
  });

  testWidgets('bottom nav is rendered as floating capsule', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: buildTestApp(const AppShell(), locale: const Locale('en')),
      ),
    );

    expect(find.byKey(const Key('shell-floating-nav')), findsOneWidget);
    expect(find.byKey(const Key('shell-floating-nav-blur')), findsOneWidget);
  });
}
