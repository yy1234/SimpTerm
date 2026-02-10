import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/analytics/app_analytics.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/security/credential_vault.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

import 'test_app.dart';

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
    throw Exception('connection failed');
  }
}

void main() {
  testWidgets('tapping host auto-connects and emits activation analytics', (
    tester,
  ) async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    final analytics = InMemoryAppAnalytics();
    final metrics = ActivationMetrics(analytics: analytics);

    final host = Host()
      ..alias = 'My Server'
      ..hostname = '192.168.0.10'
      ..port = 22
      ..username = 'root'
      ..authType = 'password';
    await repo.upsert(host);

    final id = credentialId(
      host: host.hostname,
      port: host.port,
      username: host.username,
      authType: host.authType,
    );
    await vault.save(
      id,
      encodeCredentialPayload(HostCredentialPayload.password('secret')),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(repo),
          credentialVaultProvider.overrideWithValue(vault),
          sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
          appAnalyticsProvider.overrideWithValue(analytics),
          activationMetricsProvider.overrideWithValue(metrics),
        ],
        child: buildTestApp(const HostsListPage()),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('My Server'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(
      analytics.events.any(
        (e) => e.name == AnalyticsEventType.sshConnectSuccess.value,
      ),
      isTrue,
    );
  });

  testWidgets('failed host auto-connect does not emit activation analytics', (
    tester,
  ) async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    final analytics = InMemoryAppAnalytics();
    final metrics = ActivationMetrics(analytics: analytics);

    final host = Host()
      ..alias = 'Broken Server'
      ..hostname = '10.0.0.99'
      ..port = 22
      ..username = 'root'
      ..authType = 'password';
    await repo.upsert(host);

    final id = credentialId(
      host: host.hostname,
      port: host.port,
      username: host.username,
      authType: host.authType,
    );
    await vault.save(
      id,
      encodeCredentialPayload(HostCredentialPayload.password('bad')),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(repo),
          credentialVaultProvider.overrideWithValue(vault),
          sshSessionManagerProvider.overrideWithValue(_FailingSshManager()),
          appAnalyticsProvider.overrideWithValue(analytics),
          activationMetricsProvider.overrideWithValue(metrics),
        ],
        child: buildTestApp(const HostsListPage()),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Broken Server'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(
      analytics.events.any(
        (e) => e.name == AnalyticsEventType.sshConnectSuccess.value,
      ),
      isFalse,
    );
  });
}
