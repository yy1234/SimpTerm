import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

import 'test_app.dart';

void main() {
  testWidgets('hosts page shows search and FAB', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: buildTestApp(const HostsListPage())),
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
