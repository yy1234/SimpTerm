import 'dart:async';

import 'package:isar/isar.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

abstract class HostRepository {
  Stream<List<Host>> watchAll();
  Future<List<Host>> getAll();
  Future<void> upsert(Host host);
  Future<void> delete(int id);
}

class IsarHostRepository implements HostRepository {
  final IsarService _isarService;

  const IsarHostRepository(this._isarService);

  Future<Isar> _isar() => _isarService.open();

  @override
  Stream<List<Host>> watchAll() async* {
    final isar = await _isar();
    yield* isar.hosts.where().watch(fireImmediately: true);
  }

  @override
  Future<List<Host>> getAll() async {
    final isar = await _isar();
    return isar.hosts.where().findAll();
  }

  @override
  Future<void> upsert(Host host) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      final existing = await isar.hosts
          .filter()
          .hostnameEqualTo(host.hostname)
          .and()
          .usernameEqualTo(host.username)
          .and()
          .portEqualTo(host.port)
          .findFirst();
      if (existing != null) {
        existing.alias = host.alias;
        existing.authType = host.authType;
        existing.lastUsedAt = host.lastUsedAt;
        await isar.hosts.put(existing);
        return;
      }
      await isar.hosts.put(host);
    });
  }

  @override
  Future<void> delete(int id) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      await isar.hosts.delete(id);
    });
  }

}

class InMemoryHostRepository implements HostRepository {
  final List<Host> _hosts = [];
  final StreamController<List<Host>> _controller =
      StreamController<List<Host>>.broadcast();

  InMemoryHostRepository() {
    _controller.add(const []);
  }

  @override
  Stream<List<Host>> watchAll() async* {
    yield List<Host>.from(_hosts);
    yield* _controller.stream;
  }

  @override
  Future<List<Host>> getAll() async => List<Host>.from(_hosts);

  @override
  Future<void> upsert(Host host) async {
    final index = _hosts.indexWhere((item) {
      return item.hostname == host.hostname &&
          item.username == host.username &&
          item.port == host.port;
    });
    if (index >= 0) {
      _hosts[index] = host;
    } else {
      _hosts.add(host);
    }
    _controller.add(List<Host>.from(_hosts));
  }

  @override
  Future<void> delete(int id) async {
    _hosts.removeWhere((item) => item.id == id);
    _controller.add(List<Host>.from(_hosts));
  }
}
