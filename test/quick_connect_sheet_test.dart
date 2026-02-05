import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';

void main() {
  testWidgets('quick connect sheet has fields', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: QuickConnectSheet())));
    expect(find.text('Host / IP'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsWidgets);
    expect(find.text('Connect'), findsOneWidget);
  });
}
