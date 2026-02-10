import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';

import 'test_app.dart';

void main() {
  testWidgets('quick connect fields render with theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: buildTestApp(
          const Scaffold(body: QuickConnectSheet()),
          themeMode: ThemeMode.dark,
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField).first);
    // Fields should have themed InputDecoration with hint text.
    expect(textField.decoration?.hintText, isNotNull);
  });
}
