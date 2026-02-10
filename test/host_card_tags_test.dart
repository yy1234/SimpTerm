import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/widgets/host_card.dart';

import 'test_app.dart';

void main() {
  testWidgets('host card renders group and tags', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        Scaffold(
          body: HostCard(
            alias: 'Mac Pro',
            host: '192.168.0.10',
            username: 'root',
            icon: Icons.lan_outlined,
            groupLabel: 'Office',
            tagLabels: const ['Prod', 'DB'],
          ),
        ),
      ),
    );

    expect(find.text('Office'), findsOneWidget);
    expect(find.text('Prod'), findsOneWidget);
    expect(find.text('DB'), findsOneWidget);
  });

  testWidgets('host card renders terminal override chip', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        Scaffold(
          body: HostCard(
            alias: 'Mac Pro',
            host: '192.168.0.10',
            username: 'root',
            icon: Icons.lan_outlined,
            terminalAppearanceLabel: 'Nord',
          ),
        ),
      ),
    );

    expect(find.text('Nord'), findsOneWidget);
    expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
  });
}
