import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/security/credential_vault.dart';
import 'package:simptem/features/hosts/application/host_form_controller.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';

void main() {
  test('host form saves when valid', () async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    final container = ProviderContainer(
      overrides: [
        hostRepositoryProvider.overrideWithValue(repo),
        credentialVaultProvider.overrideWithValue(vault),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(hostFormControllerProvider().notifier);
    controller.updateHost('192.168.0.10');
    controller.updateUsername('root');
    controller.updatePassword('secret');

    final ok = await controller.save();
    expect(ok, true);
    expect((await repo.getAll()).length, 1);

    // Credential should also be saved.
    final cred = await vault.read('192.168.0.10|22|root|password');
    expect(cred, isNotNull);
  });

  test('host form rejects save without password', () async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    final container = ProviderContainer(
      overrides: [
        hostRepositoryProvider.overrideWithValue(repo),
        credentialVaultProvider.overrideWithValue(vault),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(hostFormControllerProvider().notifier);
    controller.updateHost('192.168.0.10');
    controller.updateUsername('root');
    // No password set.

    final ok = await controller.save();
    expect(ok, false);
    expect((await repo.getAll()).length, 0);
  });

  test('host form saves terminal appearance overrides', () async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    final container = ProviderContainer(
      overrides: [
        hostRepositoryProvider.overrideWithValue(repo),
        credentialVaultProvider.overrideWithValue(vault),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(hostFormControllerProvider().notifier);
    controller.updateHost('192.168.0.11');
    controller.updateUsername('dev');
    controller.updatePassword('secret');
    controller.updateTerminalThemeIdOverride('nord');
    controller.updateTerminalFontSizeOverride(18);
    controller.updateTerminalCursorStyleOverride('underline');

    final ok = await controller.save();
    expect(ok, true);

    final all = await repo.getAll();
    expect(all, hasLength(1));
    expect(all.first.terminalThemeIdOverride, 'nord');
    expect(all.first.terminalFontSizeOverride, 18);
    expect(all.first.terminalCursorStyleOverride, 'underline');
  });
}
