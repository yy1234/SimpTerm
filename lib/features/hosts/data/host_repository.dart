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
      // 以 hostname + username + port 作为“逻辑唯一键”，
      // 避免同一主机重复创建多条记录。
      final existing = await isar.hosts
          .filter()
          .hostnameEqualTo(host.hostname)
          .and()
          .usernameEqualTo(host.username)
          .and()
          .portEqualTo(host.port)
          .findFirst();
      if (existing != null) {
        // 更新时必须保留业务字段，避免编辑或连接后丢失分组/标签等信息。
        existing.alias = host.alias;
        existing.authType = host.authType;
        existing.groupId = host.groupId;
        existing.tagIds = List<int>.from(host.tagIds);
        existing.osType = host.osType;
        existing.lastUsedAt = host.lastUsedAt;
        existing.terminalThemeIdOverride = host.terminalThemeIdOverride;
        existing.terminalFontSizeOverride = host.terminalFontSizeOverride;
        existing.terminalCursorStyleOverride = host.terminalCursorStyleOverride;
        await isar.hosts.put(existing);
        return;
      }
      // 首次写入。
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
