import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/host_form_page.dart';

void main() {
  testWidgets('host form renders required fields', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HostFormPage())),
    );
    expect(find.text('Host / IP'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('保存'), findsOneWidget);
  });
}
