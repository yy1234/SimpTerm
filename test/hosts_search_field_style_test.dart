import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

import 'test_app.dart';

void main() {
  testWidgets('hosts search field renders with theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: buildTestApp(
          const HostsListPage(),
          themeMode: ThemeMode.dark,
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField).first);
    // Search field should exist and have an InputDecoration with hint.
    expect(textField.decoration?.hintText, isNotNull);
  });
}
