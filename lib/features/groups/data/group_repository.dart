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
