import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/app_shell.dart';

void main() {
  testWidgets('bottom nav has Hosts/Terminal/Settings', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: AppShell())));
    expect(find.text('Hosts'), findsWidgets);
    expect(find.text('Terminal'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
  });
}
