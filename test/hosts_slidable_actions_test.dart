import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

import 'test_app.dart';

void main() {
  testWidgets('hosts list exposes slidable actions', (tester) async {
    final repo = InMemoryHostRepository();
    final host = Host()
      ..id = 1
      ..alias = 'Dev Mac'
      ..hostname = '192.168.0.10'
      ..username = 'root'
      ..port = 22;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostRepositoryProvider.overrideWithValue(repo)],
        child: buildTestApp(const HostsListPage()),
      ),
    );

    await tester.runAsync(() async {
      await repo.upsert(host);
    });
    await tester.pumpAndSettle();

    final slidable = find.byType(Slidable);
    expect(slidable, findsOneWidget);
    await tester.drag(slidable, const Offset(300, 0));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('host-action-connect-1')), findsOneWidget);
    expect(find.byKey(const Key('host-action-edit-1')), findsOneWidget);
    expect(find.byKey(const Key('host-action-delete-1')), findsOneWidget);
  });
}
