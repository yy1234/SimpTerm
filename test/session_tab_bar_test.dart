import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';
import 'package:simptem/features/terminal/presentation/session_tab_bar.dart';

import 'test_app.dart';

void main() {
  testWidgets('session tab shows palette icon for themed connection', (
    tester,
  ) async {
    final connections = [
      TerminalConnection(
        id: '1',
        hostLabel: 'dev@10.0.0.9',
        host: '10.0.0.9',
        port: 22,
        username: 'dev',
        terminalThemeIdOverride: 'nord',
      ),
      TerminalConnection(
        id: '2',
        hostLabel: 'root@10.0.0.8',
        host: '10.0.0.8',
        port: 22,
        username: 'root',
      ),
    ];

    await tester.pumpWidget(
      buildTestApp(
        Scaffold(
          body: SessionTabBar(
            connections: connections,
            activeIndex: 0,
            onSelect: (_) {},
            onClose: (_) {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
  });
}
