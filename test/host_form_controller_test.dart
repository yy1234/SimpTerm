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

    final controller = container.read(hostFormControllerProvider().notifier);
    controller.updateHost('192.168.0.10');
    controller.updateUsername('root');

    final ok = await controller.save();
    expect(ok, true);
    expect((await repo.getAll()).length, 1);
  });
}
