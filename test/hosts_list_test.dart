import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

void main() {
  testWidgets('hosts list shows empty state', (tester) async {
    final repo = InMemoryHostRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: HostsListPage()),
      ),
    );
    await tester.pump();
    expect(find.text('No hosts yet'), findsOneWidget);
  });
}
