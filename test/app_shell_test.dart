import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/app_shell.dart';

import 'test_app.dart';

void main() {
  testWidgets('bottom nav shows localized labels', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: buildTestApp(
          const AppShell(),
          locale: const Locale('zh'),
        ),
      ),
    );
    expect(find.text('主机'), findsWidgets);
    expect(find.text('终端'), findsWidgets);
    expect(find.text('设置'), findsWidgets);
  });
}
