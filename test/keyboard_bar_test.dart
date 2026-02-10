import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/presentation/keyboard_bar.dart';
import 'package:xterm/xterm.dart';

import 'test_app.dart';

void main() {
  testWidgets('keyboard bar shows common control keys', (tester) async {
    await tester.pumpWidget(buildTestApp(const Scaffold(body: KeyboardBar())));
    expect(find.text('Esc'), findsOneWidget);
    expect(find.text('Tab'), findsOneWidget);
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Ctrl'), findsOneWidget);
    expect(find.text('Alt'), findsOneWidget);
    expect(find.text('Shift'), findsOneWidget);
  });

  testWidgets('enter button dispatches TerminalKey.enter', (tester) async {
    TerminalKey? captured;

    await tester.pumpWidget(
      buildTestApp(
        Scaffold(
          body: KeyboardBar(
            onKey: (key, {ctrl = false, alt = false, shift = false}) {
              captured = key;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Send'));
    await tester.pump();

    expect(captured, TerminalKey.enter);
  });
}
