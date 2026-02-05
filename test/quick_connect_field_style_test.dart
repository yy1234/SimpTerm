import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/theme/app_theme.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';

void main() {
  testWidgets('quick connect fields use readable text color', (tester) async {
    final theme = AppTheme.dark();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: theme,
          home: const Scaffold(body: QuickConnectSheet()),
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField).first);
    expect(textField.style?.color, theme.colorScheme.onSurface);
  });
}
