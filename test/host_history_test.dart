import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/security/credential_vault.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

class _FakeSshManager implements TerminalSessionManager {
  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    return SshSessionHandle.connected();
  }
}

void main() {
  test('connect saves host when saveHost enabled', () async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    final container = ProviderContainer(
      overrides: [
        hostRepositoryProvider.overrideWithValue(repo),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        credentialVaultProvider.overrideWithValue(vault),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(quickConnectControllerProvider.notifier);
    controller.updateHost('192.168.0.10');
    controller.updateUsername('root');
    controller.updatePassword('secret');
    controller.toggleSaveHost(true);

    final ok = await controller.connect();

    expect(ok, isTrue);
    final all = await repo.getAll();
    expect(all.length, 1);
    expect(all.first.hostname, '192.168.0.10');
  });
}
