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
