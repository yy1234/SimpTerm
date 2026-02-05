import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

void main() {
  testWidgets('hosts page shows search and FAB', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HostsListPage())));
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
