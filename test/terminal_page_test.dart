import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

void main() {
  testWidgets('terminal page shows status', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: TerminalPage())));
    expect(find.textContaining('Disconnected'), findsOneWidget);
  });
}
