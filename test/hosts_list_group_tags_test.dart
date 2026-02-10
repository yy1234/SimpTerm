import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/di/group_providers.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/tag_providers.dart';
import 'package:simptem/features/groups/data/group_repository.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';
import 'package:simptem/features/tags/data/models/tag.dart';
import 'package:simptem/features/tags/data/tag_repository.dart';

import 'test_app.dart';

void main() {
  testWidgets('hosts list shows group and tag labels', (tester) async {
    final hostRepo = InMemoryHostRepository();
    final groupRepo = InMemoryGroupRepository();
    final tagRepo = InMemoryTagRepository();

    final group = Group()
      ..id = 10
      ..name = 'Office';
    final tagA = Tag()
      ..id = 100
      ..name = 'Prod';
    final tagB = Tag()
      ..id = 200
      ..name = 'DB';
    final host = Host()
      ..id = 1
      ..alias = 'Mac Mini'
      ..hostname = '192.168.0.10'
      ..username = 'root'
      ..port = 22
      ..groupId = 10
      ..tagIds = [100, 200];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(hostRepo),
          groupRepositoryProvider.overrideWithValue(groupRepo),
          tagRepositoryProvider.overrideWithValue(tagRepo),
        ],
        child: buildTestApp(const HostsListPage()),
      ),
    );

    await tester.runAsync(() async {
      await groupRepo.upsert(group);
      await tagRepo.upsert(tagA);
      await tagRepo.upsert(tagB);
      await hostRepo.upsert(host);
    });
    await tester.pumpAndSettle();

    expect(find.text('Office'), findsWidgets);
    expect(find.text('Prod'), findsOneWidget);
    expect(find.text('DB'), findsOneWidget);
  });

  testWidgets('hosts list shows terminal appearance chip when overridden', (
    tester,
  ) async {
    final hostRepo = InMemoryHostRepository();
    final groupRepo = InMemoryGroupRepository();
    final tagRepo = InMemoryTagRepository();

    final host = Host()
      ..id = 2
      ..alias = 'Ubuntu VM'
      ..hostname = '10.0.0.9'
      ..username = 'dev'
      ..port = 22
      ..terminalThemeIdOverride = 'nord';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(hostRepo),
          groupRepositoryProvider.overrideWithValue(groupRepo),
          tagRepositoryProvider.overrideWithValue(tagRepo),
        ],
        child: buildTestApp(const HostsListPage()),
      ),
    );

    await tester.runAsync(() async {
      await hostRepo.upsert(host);
    });
    await tester.pumpAndSettle();

    expect(find.text('Nord'), findsOneWidget);
  });
}
