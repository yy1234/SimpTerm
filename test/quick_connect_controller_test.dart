import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/analytics/app_analytics.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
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
  test('connect returns false when form is invalid', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(quickConnectControllerProvider.notifier);
    final ok = await controller.connect();

    expect(ok, isFalse);
    final state = container.read(quickConnectControllerProvider);
    expect(state.error, isNotNull);
  });

  test('connect adds session to connections manager', () async {
    final container = ProviderContainer(
      overrides: [
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(quickConnectControllerProvider.notifier);
    controller.updateHost('192.168.0.10');
    controller.updateUsername('root');
    controller.updatePassword('secret');
    controller.toggleSaveHost(false);

    final ok = await controller.connect();
    final connections = container.read(connectionsManagerProvider);

    expect(ok, isTrue);
    expect(connections.count, 1);
  });

  test('connect emits activation analytics event for first success', () async {
    final analytics = InMemoryAppAnalytics();
    final metrics = ActivationMetrics(analytics: analytics);
    final container = ProviderContainer(
      overrides: [
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        hostRepositoryProvider.overrideWithValue(InMemoryHostRepository()),
        credentialVaultProvider.overrideWithValue(InMemoryCredentialVault()),
        appAnalyticsProvider.overrideWithValue(analytics),
        activationMetricsProvider.overrideWithValue(metrics),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(quickConnectControllerProvider.notifier);
    controller.updateHost('192.168.0.11');
    controller.updateUsername('root');
    controller.updatePassword('secret');

    final ok = await controller.connect();

    expect(ok, isTrue);
    expect(
      analytics.events.any(
        (e) => e.name == AnalyticsEventType.m1Activation.value,
      ),
      isTrue,
    );
  });
}
