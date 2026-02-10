import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

void main() {
  test('in-memory upsert updates group and tags on existing host', () async {
    final repo = InMemoryHostRepository();

    final initial = Host()
      ..alias = 'Old'
      ..hostname = '192.168.0.10'
      ..port = 22
      ..username = 'root'
      ..authType = 'password'
      ..groupId = 1
      ..tagIds = [1, 2]
      ..terminalThemeIdOverride = 'dracula'
      ..terminalFontSizeOverride = 16
      ..terminalCursorStyleOverride = 'bar'
      ..lastUsedAt = DateTime(2025, 1, 1);
    await repo.upsert(initial);

    final updated = Host()
      ..alias = 'New'
      ..hostname = '192.168.0.10'
      ..port = 22
      ..username = 'root'
      ..authType = 'key'
      ..groupId = 2
      ..tagIds = [3]
      ..terminalThemeIdOverride = 'nord'
      ..terminalFontSizeOverride = 19
      ..terminalCursorStyleOverride = 'underline'
      ..lastUsedAt = DateTime(2026, 1, 1);
    await repo.upsert(updated);

    final all = await repo.getAll();
    expect(all, hasLength(1));
    expect(all.first.alias, 'New');
    expect(all.first.authType, 'key');
    expect(all.first.groupId, 2);
    expect(all.first.tagIds, [3]);
    expect(all.first.terminalThemeIdOverride, 'nord');
    expect(all.first.terminalFontSizeOverride, 19);
    expect(all.first.terminalCursorStyleOverride, 'underline');
    expect(all.first.lastUsedAt, DateTime(2026, 1, 1));
  });
}
