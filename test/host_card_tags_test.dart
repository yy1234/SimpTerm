import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/widgets/host_card.dart';

void main() {
  testWidgets('host card renders group and tags', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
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
}
