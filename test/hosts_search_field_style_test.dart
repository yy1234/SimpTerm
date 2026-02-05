import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/theme/app_theme.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

void main() {
  testWidgets('hosts search field uses readable text color', (tester) async {
    final theme = AppTheme.dark();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: theme, home: const HostsListPage()),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField).first);
    expect(textField.style?.color, theme.colorScheme.onSurface);
  });
}
