import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/theme/app_theme.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';

import 'test_app.dart';

void main() {
  testWidgets('quick connect fields use readable text color', (tester) async {
    final theme = AppTheme.dark();
    await tester.pumpWidget(
      ProviderScope(
        child: buildTestApp(
          const Scaffold(body: QuickConnectSheet()),
          theme: theme,
          themeMode: ThemeMode.light,
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField).first);
    expect(textField.style?.color, theme.colorScheme.onSurface);
  });
}
