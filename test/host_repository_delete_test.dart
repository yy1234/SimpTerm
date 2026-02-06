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
