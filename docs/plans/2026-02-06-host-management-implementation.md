# Host Management Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 实现主机管理 A 段：新增/编辑页、列表滑动操作、分组单选 + 标签多选。

**Architecture:** 继续 Feature-first + Clean Architecture；表单状态由 Riverpod codegen 管理，数据持久化由 Isar 负责，列表依赖 StreamProvider 自动刷新。

**Tech Stack:** Flutter, Riverpod (codegen), Isar, flutter_slidable

---

### Task 1: 新增 Group 模型与 Tag/Group 仓库

**Files:**
- Create: `lib/features/groups/data/models/group.dart`
- Create: `lib/features/groups/data/group_repository.dart`
- Create: `lib/features/tags/data/tag_repository.dart`
- Create: `lib/core/di/group_providers.dart`
- Create: `lib/core/di/tag_providers.dart`
- Modify: `lib/core/data/isar_service.dart`
- Modify: `lib/core/di/providers.dart`
- Test: `test/group_tag_repository_test.dart`

**Step 1: Write the failing test**

```dart
// test/group_tag_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/groups/data/group_repository.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/tag_repository.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

void main() {
  test('in memory group/tag repo upsert and list', () async {
    final groupRepo = InMemoryGroupRepository();
    final tagRepo = InMemoryTagRepository();

    final group = Group()..name = 'Servers';
    final tag = Tag()..name = 'Prod';

    await groupRepo.upsert(group);
    await tagRepo.upsert(tag);

    final groups = await groupRepo.getAll();
    final tags = await tagRepo.getAll();

    expect(groups.length, 1);
    expect(groups.first.name, 'Servers');
    expect(tags.length, 1);
    expect(tags.first.name, 'Prod');
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/group_tag_repository_test.dart -v`

Expected: FAIL (missing classes)

**Step 3: Write minimal implementation**

```dart
// lib/features/groups/data/models/group.dart
import 'package:isar/isar.dart';

part 'group.g.dart';

@collection
class Group {
  Id id = Isar.autoIncrement;
  late String name;
  int sortOrder = 0;
}
```

```dart
// lib/features/groups/data/group_repository.dart
import 'dart:async';

import 'package:isar/isar.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/groups/data/models/group.dart';

abstract class GroupRepository {
  Stream<List<Group>> watchAll();
  Future<List<Group>> getAll();
  Future<void> upsert(Group group);
  Future<void> delete(int id);
}

class IsarGroupRepository implements GroupRepository {
  final IsarService _isarService;
  const IsarGroupRepository(this._isarService);

  Future<Isar> _isar() => _isarService.open();

  @override
  Stream<List<Group>> watchAll() async* {
    final isar = await _isar();
    yield* isar.groups.where().watch(fireImmediately: true);
  }

  @override
  Future<List<Group>> getAll() async {
    final isar = await _isar();
    return isar.groups.where().findAll();
  }

  @override
  Future<void> upsert(Group group) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      await isar.groups.put(group);
    });
  }

  @override
  Future<void> delete(int id) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      await isar.groups.delete(id);
    });
  }
}

class InMemoryGroupRepository implements GroupRepository {
  final List<Group> _items = [];
  final StreamController<List<Group>> _controller =
      StreamController<List<Group>>.broadcast();

  InMemoryGroupRepository() {
    _controller.add(const []);
  }

  @override
  Stream<List<Group>> watchAll() async* {
    yield List<Group>.from(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<Group>> getAll() async => List<Group>.from(_items);

  @override
  Future<void> upsert(Group group) async {
    final index = _items.indexWhere((item) => item.id == group.id && item.id != 0);
    if (index >= 0) {
      _items[index] = group;
    } else {
      _items.add(group);
    }
    _controller.add(List<Group>.from(_items));
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((item) => item.id == id);
    _controller.add(List<Group>.from(_items));
  }
}
```

```dart
// lib/features/tags/data/tag_repository.dart
import 'dart:async';

import 'package:isar/isar.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

abstract class TagRepository {
  Stream<List<Tag>> watchAll();
  Future<List<Tag>> getAll();
  Future<void> upsert(Tag tag);
  Future<void> delete(int id);
}

class IsarTagRepository implements TagRepository {
  final IsarService _isarService;
  const IsarTagRepository(this._isarService);

  Future<Isar> _isar() => _isarService.open();

  @override
  Stream<List<Tag>> watchAll() async* {
    final isar = await _isar();
    yield* isar.tags.where().watch(fireImmediately: true);
  }

  @override
  Future<List<Tag>> getAll() async {
    final isar = await _isar();
    return isar.tags.where().findAll();
  }

  @override
  Future<void> upsert(Tag tag) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      await isar.tags.put(tag);
    });
  }

  @override
  Future<void> delete(int id) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      await isar.tags.delete(id);
    });
  }
}

class InMemoryTagRepository implements TagRepository {
  final List<Tag> _items = [];
  final StreamController<List<Tag>> _controller =
      StreamController<List<Tag>>.broadcast();

  InMemoryTagRepository() {
    _controller.add(const []);
  }

  @override
  Stream<List<Tag>> watchAll() async* {
    yield List<Tag>.from(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<Tag>> getAll() async => List<Tag>.from(_items);

  @override
  Future<void> upsert(Tag tag) async {
    final index = _items.indexWhere((item) => item.id == tag.id && item.id != 0);
    if (index >= 0) {
      _items[index] = tag;
    } else {
      _items.add(tag);
    }
    _controller.add(List<Tag>.from(_items));
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((item) => item.id == id);
    _controller.add(List<Tag>.from(_items));
  }
}
```

```dart
// lib/core/di/group_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/groups/data/group_repository.dart';
import 'package:simptem/features/groups/data/models/group.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  final service = ref.read(isarServiceProvider);
  return IsarGroupRepository(service);
});

final groupsStreamProvider = StreamProvider<List<Group>>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.watchAll();
});
```

```dart
// lib/core/di/tag_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/tags/data/tag_repository.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final service = ref.read(isarServiceProvider);
  return IsarTagRepository(service);
});

final tagsStreamProvider = StreamProvider<List<Tag>>((ref) {
  final repo = ref.watch(tagRepositoryProvider);
  return repo.watchAll();
});
```

```dart
// lib/core/data/isar_service.dart (修改)
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

// Isar.open([...]) 加入 TagSchema 与 GroupSchema
```

```dart
// lib/core/di/providers.dart (修改)
export 'package:simptem/core/di/group_providers.dart';
export 'package:simptem/core/di/tag_providers.dart';
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/group_tag_repository_test.dart -v`

Expected: PASS

**Step 5: Commit**

```bash
git add lib/core/data/isar_service.dart lib/core/di/providers.dart lib/core/di/group_providers.dart lib/core/di/tag_providers.dart lib/features/groups lib/features/tags test/group_tag_repository_test.dart
git commit -m "feat: add group and tag repositories"
```

---

### Task 2: HostRepository 增加 delete 能力

**Files:**
- Modify: `lib/features/hosts/data/host_repository.dart`
- Test: `test/host_repository_delete_test.dart`

**Step 1: Write the failing test**

```dart
// test/host_repository_delete_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

void main() {
  test('in memory repo deletes host', () async {
    final repo = InMemoryHostRepository();
    final host = Host()
      ..alias = 'My Mac'
      ..hostname = '192.168.0.2'
      ..username = 'root';
    await repo.upsert(host);
    expect((await repo.getAll()).length, 1);

    await repo.delete(host.id);
    expect((await repo.getAll()).length, 0);
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/host_repository_delete_test.dart -v`

Expected: FAIL (delete not defined)

**Step 3: Write minimal implementation**

```dart
// lib/features/hosts/data/host_repository.dart
abstract class HostRepository {
  Stream<List<Host>> watchAll();
  Future<List<Host>> getAll();
  Future<void> upsert(Host host);
  Future<void> delete(int id);
}

// IsarHostRepository.delete
@override
Future<void> delete(int id) async {
  final isar = await _isar();
  await isar.writeTxn(() async {
    await isar.hosts.delete(id);
  });
}

// InMemoryHostRepository.delete
@override
Future<void> delete(int id) async {
  _hosts.removeWhere((item) => item.id == id);
  _controller.add(List<Host>.from(_hosts));
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/host_repository_delete_test.dart -v`

Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/data/host_repository.dart test/host_repository_delete_test.dart
git commit -m "feat: add host delete support"
```

---

### Task 3: HostFormController（Riverpod）

**Files:**
- Modify: `lib/features/hosts/application/host_form_controller.dart`
- Test: `test/host_form_controller_test.dart`

**Step 1: Write the failing test**

```dart
// test/host_form_controller_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/application/host_form_controller.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';

void main() {
  test('host form saves when valid', () async {
    final repo = InMemoryHostRepository();
    final container = ProviderContainer(
      overrides: [hostRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final controller = container.read(hostFormControllerProvider.notifier);
    controller.updateHost('192.168.0.10');
    controller.updateUsername('root');

    final ok = await controller.save();
    expect(ok, true);
    expect((await repo.getAll()).length, 1);
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/host_form_controller_test.dart -v`

Expected: FAIL (controller not implemented)

**Step 3: Write minimal implementation**

```dart
// lib/features/hosts/application/host_form_controller.dart
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

part 'host_form_controller.g.dart';

@immutable
class HostFormState {
  final String alias;
  final String hostname;
  final String username;
  final int port;
  final String authType;
  final int? groupId;
  final List<int> tagIds;
  final bool isLoading;
  final String? error;

  const HostFormState({
    required this.alias,
    required this.hostname,
    required this.username,
    required this.port,
    required this.authType,
    required this.groupId,
    required this.tagIds,
    this.isLoading = false,
    this.error,
  });

  bool get isValid => hostname.trim().isNotEmpty && username.trim().isNotEmpty;

  HostFormState copyWith({
    String? alias,
    String? hostname,
    String? username,
    int? port,
    String? authType,
    int? groupId,
    List<int>? tagIds,
    bool? isLoading,
    String? error,
  }) {
    return HostFormState(
      alias: alias ?? this.alias,
      hostname: hostname ?? this.hostname,
      username: username ?? this.username,
      port: port ?? this.port,
      authType: authType ?? this.authType,
      groupId: groupId ?? this.groupId,
      tagIds: tagIds ?? this.tagIds,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  factory HostFormState.fromHost(Host? host) {
    return HostFormState(
      alias: host?.alias ?? '',
      hostname: host?.hostname ?? '',
      username: host?.username ?? '',
      port: host?.port ?? 22,
      authType: host?.authType ?? 'password',
      groupId: host?.groupId,
      tagIds: List<int>.from(host?.tagIds ?? const []),
    );
  }
}

@riverpod
class HostFormController extends _$HostFormController {
  @override
  HostFormState build({Host? initial}) {
    return HostFormState.fromHost(initial);
  }

  void updateHost(String value) => state = state.copyWith(hostname: value, error: null);
  void updateUsername(String value) => state = state.copyWith(username: value, error: null);
  void updateAlias(String value) => state = state.copyWith(alias: value, error: null);
  void updatePort(int value) => state = state.copyWith(port: value, error: null);
  void updateAuthType(String value) => state = state.copyWith(authType: value, error: null);
  void updateGroup(int? value) => state = state.copyWith(groupId: value, error: null);
  void updateTags(List<int> value) => state = state.copyWith(tagIds: value, error: null);

  Future<bool> save() async {
    if (!state.isValid) {
      state = state.copyWith(error: '请填写 Host 与 Username');
      return false;
    }
    state = state.copyWith(isLoading: true, error: null);

    final repo = ref.read(hostRepositoryProvider);
    final host = Host()
      ..alias = state.alias.trim().isEmpty ? state.hostname.trim() : state.alias.trim()
      ..hostname = state.hostname.trim()
      ..username = state.username.trim()
      ..port = state.port
      ..authType = state.authType
      ..groupId = state.groupId
      ..tagIds = List<int>.from(state.tagIds)
      ..lastUsedAt = DateTime.now();

    await repo.upsert(host);

    state = state.copyWith(isLoading: false, error: null);
    return true;
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/host_form_controller_test.dart -v`

Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/application/host_form_controller.dart test/host_form_controller_test.dart
git commit -m "feat: add host form controller"
```

---

### Task 4: HostFormPage 基础 UI

**Files:**
- Modify: `lib/features/hosts/presentation/host_form_page.dart`
- Test: `test/host_form_page_test.dart`

**Step 1: Write the failing test**

```dart
// test/host_form_page_test.dart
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
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/host_form_page_test.dart -v`

Expected: FAIL (page not implemented)

**Step 3: Write minimal implementation**

```dart
// lib/features/hosts/presentation/host_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/hosts/application/host_form_controller.dart';

class HostFormPage extends ConsumerStatefulWidget {
  final HostFormState? initial;
  const HostFormPage({super.key, this.initial});

  @override
  ConsumerState<HostFormPage> createState() => _HostFormPageState();
}

class _HostFormPageState extends ConsumerState<HostFormPage> {
  final _hostController = TextEditingController();
  final _usernameController = TextEditingController();
  final _aliasController = TextEditingController();
  final _portController = TextEditingController(text: '22');

  @override
  void dispose() {
    _hostController.dispose();
    _usernameController.dispose();
    _aliasController.dispose();
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(hostFormControllerProvider.notifier);
    final state = ref.watch(hostFormControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('新增主机'),
        actions: [
          TextButton(
            onPressed: state.isValid && !state.isLoading
                ? () async {
                    final ok = await controller.save();
                    if (!mounted || !ok) return;
                    Navigator.of(context).pop();
                  }
                : null,
            child: const Text('保存'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Host / IP'),
            TextField(controller: _hostController, onChanged: controller.updateHost),
            const SizedBox(height: 12),
            const Text('Username'),
            TextField(controller: _usernameController, onChanged: controller.updateUsername),
            const SizedBox(height: 12),
            const Text('Alias'),
            TextField(controller: _aliasController, onChanged: controller.updateAlias),
            const SizedBox(height: 12),
            const Text('Port'),
            TextField(controller: _portController, onChanged: (value) {
              final parsed = int.tryParse(value);
              if (parsed != null) controller.updatePort(parsed);
            }),
            if (state.error != null) ...[
              const SizedBox(height: 8),
              Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
            ],
          ],
        ),
      ),
    );
  }
}
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/host_form_page_test.dart -v`

Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/presentation/host_form_page.dart test/host_form_page_test.dart
git commit -m "feat: add host form page"
```

---

### Task 5: Hosts 列表滑动操作（Slidable）

**Files:**
- Modify: `pubspec.yaml`
- Modify: `lib/features/hosts/presentation/hosts_list_page.dart`
- Modify: `lib/features/hosts/presentation/widgets/host_card.dart`
- Test: `test/hosts_slidable_actions_test.dart`

**Step 1: Write the failing test**

```dart
// test/hosts_slidable_actions_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

void main() {
  testWidgets('hosts list shows slidable actions', (tester) async {
    final repo = InMemoryHostRepository();
    final host = Host()
      ..alias = 'My Mac'
      ..hostname = '192.168.0.2'
      ..username = 'root';
    await repo.upsert(host);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: HostsListPage()),
      ),
    );
    await tester.pump();

    expect(find.text('Connect', skipOffstage: false), findsWidgets);
    expect(find.text('Edit', skipOffstage: false), findsWidgets);
    expect(find.text('Delete', skipOffstage: false), findsWidgets);
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/hosts_slidable_actions_test.dart -v`

Expected: FAIL (actions not present)

**Step 3: Write minimal implementation**

```yaml
# pubspec.yaml
flutter_slidable: ^3.1.0
```

```dart
// lib/features/hosts/presentation/hosts_list_page.dart
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:simptem/features/hosts/presentation/host_form_page.dart';

// itemBuilder 中：
return Slidable(
  key: ValueKey('host-${host.id}'),
  endActionPane: ActionPane(
    motion: const DrawerMotion(),
    children: [
      SlidableAction(
        onPressed: (_) => _connectFromHistory(context, ref, host),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        icon: Icons.bolt,
        label: 'Connect',
      ),
      SlidableAction(
        onPressed: (_) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const HostFormPage()),
          );
        },
        backgroundColor: const Color(0xFF334155),
        foregroundColor: Colors.white,
        icon: Icons.edit,
        label: 'Edit',
      ),
      SlidableAction(
        onPressed: (_) async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('删除主机？'),
              content: const Text('该操作不可撤销'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('删除')),
              ],
            ),
          );
          if (ok == true) {
            final repo = ref.read(hostRepositoryProvider);
            await repo.delete(host.id);
          }
        },
        backgroundColor: const Color(0xFFEF4444),
        foregroundColor: Colors.white,
        icon: Icons.delete,
        label: 'Delete',
      ),
    ],
  ),
  child: HostCard(
    alias: host.alias,
    host: host.hostname,
    username: host.username,
    icon: Icons.lan_outlined,
  ),
);
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/hosts_slidable_actions_test.dart -v`

Expected: PASS

**Step 5: Commit**

```bash
git add pubspec.yaml lib/features/hosts/presentation/hosts_list_page.dart test/hosts_slidable_actions_test.dart
git commit -m "feat: add slidable actions for hosts"
```

---

### Task 6: 分组/标签选择 + 列表展示

**Files:**
- Modify: `lib/features/hosts/presentation/host_form_page.dart`
- Modify: `lib/features/hosts/application/host_form_controller.dart`
- Modify: `lib/features/hosts/presentation/widgets/host_card.dart`
- Modify: `lib/features/hosts/presentation/hosts_list_page.dart`
- Test: `test/host_card_tags_test.dart`

**Step 1: Write the failing test**

```dart
// test/host_card_tags_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/widgets/host_card.dart';

void main() {
  testWidgets('host card shows group and tags', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HostCard(
            alias: 'My Mac',
            host: '192.168.0.2',
            username: 'root',
            icon: Icons.lan,
            groupLabel: 'Servers',
            tagLabels: ['Prod', 'EU'],
          ),
        ),
      ),
    );

    expect(find.text('Servers'), findsOneWidget);
    expect(find.text('Prod'), findsOneWidget);
    expect(find.text('EU'), findsOneWidget);
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/host_card_tags_test.dart -v`

Expected: FAIL (HostCard API not supporting labels)

**Step 3: Write minimal implementation**

```dart
// lib/features/hosts/presentation/widgets/host_card.dart
class HostCard extends StatelessWidget {
  final String alias;
  final String host;
  final String username;
  final IconData icon;
  final Color statusColor;
  final String? groupLabel;
  final List<String> tagLabels;

  const HostCard({
    super.key,
    required this.alias,
    required this.host,
    required this.username,
    required this.icon,
    this.statusColor = const Color(0xFF22C55E),
    this.groupLabel,
    this.tagLabels = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alias, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '$username • $host',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          if (groupLabel != null || tagLabels.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (groupLabel != null)
                  Chip(label: Text(groupLabel!)),
                ...tagLabels.map((tag) => Chip(label: Text(tag))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
```

```dart
// lib/features/hosts/presentation/hosts_list_page.dart
// 读取 groupsStreamProvider / tagsStreamProvider 组装 id->label
```

```dart
// lib/features/hosts/presentation/host_form_page.dart
// 增加 Group 下拉 + Tags 多选 Chips；新增对话框创建 Tag/Group
```

**Step 4: Run test to verify it passes**

Run: `flutter test test/host_card_tags_test.dart -v`

Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/presentation/widgets/host_card.dart lib/features/hosts/presentation/hosts_list_page.dart lib/features/hosts/presentation/host_form_page.dart test/host_card_tags_test.dart
git commit -m "feat: show group and tags on host card"
```

---

### Task 7: 全量回归

**Step 1: Run full test**

Run: `flutter test`

Expected: PASS

**Step 2: Commit if needed**

```bash
git status -sb
```

---

## 执行提示
完成此计划后，进入下一段（B/C）前建议先做一次可视化联调。

