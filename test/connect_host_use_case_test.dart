import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
import 'package:simptem/core/analytics/app_analytics.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/terminal/application/connect_host_use_case.dart';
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

class _FailingSshManager implements TerminalSessionManager {
  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    throw Exception('boom');
  }
}

void main() {
  test('execute connects and emits analytics on success', () async {
    final analytics = InMemoryAppAnalytics();
    final metrics = ActivationMetrics(analytics: analytics);

    final container = ProviderContainer(
      overrides: [
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        appAnalyticsProvider.overrideWithValue(analytics),
        activationMetricsProvider.overrideWithValue(metrics),
      ],
    );
    addTearDown(container.dispose);

    final useCase = container.read(connectHostUseCaseProvider);
    final result = await useCase.execute(
      request: const ConnectHostRequest(
        host: '10.0.0.1',
        port: 22,
        username: 'root',
        auth: SshAuth.password('secret'),
        label: 'root@10.0.0.1',
        analyticsSource: ConnectSource.quickConnect,
        analyticsAuthType: ConnectAuthType.password,
      ),
    );

    expect(result.ok, isTrue);
    expect(container.read(connectionsManagerProvider).count, 1);
    expect(
      analytics.events.any(
        (e) => e.name == AnalyticsEventType.sshConnectSuccess.value,
      ),
      isTrue,
    );
  });

  test(
    'execute returns error and does not emit analytics on failure',
    () async {
      final analytics = InMemoryAppAnalytics();
      final metrics = ActivationMetrics(analytics: analytics);

      final container = ProviderContainer(
        overrides: [
          sshSessionManagerProvider.overrideWithValue(_FailingSshManager()),
          appAnalyticsProvider.overrideWithValue(analytics),
          activationMetricsProvider.overrideWithValue(metrics),
        ],
      );
      addTearDown(container.dispose);

      final useCase = container.read(connectHostUseCaseProvider);
      final result = await useCase.execute(
        request: const ConnectHostRequest(
          host: '10.0.0.99',
          port: 22,
          username: 'root',
          auth: SshAuth.password('secret'),
          label: 'broken',
          analyticsSource: ConnectSource.savedHost,
          analyticsAuthType: ConnectAuthType.password,
        ),
      );

      expect(result.ok, isFalse);
      expect(result.errorDetails, isNotNull);
      expect(analytics.events, isEmpty);
    },
  );

  test(
    'execute writes terminal appearance overrides into connection',
    () async {
      final analytics = InMemoryAppAnalytics();
      final metrics = ActivationMetrics(analytics: analytics);

      final container = ProviderContainer(
        overrides: [
          sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
          appAnalyticsProvider.overrideWithValue(analytics),
          activationMetricsProvider.overrideWithValue(metrics),
        ],
      );
      addTearDown(container.dispose);

      final useCase = container.read(connectHostUseCaseProvider);
      final result = await useCase.execute(
        request: const ConnectHostRequest(
          host: '10.0.0.2',
          port: 22,
          username: 'dev',
          auth: SshAuth.password('secret'),
          label: 'dev@10.0.0.2',
          analyticsSource: ConnectSource.savedHost,
          analyticsAuthType: ConnectAuthType.password,
          terminalThemeIdOverride: 'nord',
          terminalFontSizeOverride: 20,
          terminalCursorStyleOverride: 'underline',
        ),
      );

      expect(result.ok, isTrue);

      final active = container
          .read(connectionsManagerProvider)
          .activeConnection;
      expect(active, isNotNull);
      expect(active!.terminalThemeIdOverride, 'nord');
      expect(active.terminalFontSizeOverride, 20);
      expect(active.terminalCursorStyleOverride, 'underline');
    },
  );
}
