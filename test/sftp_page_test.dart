import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/security/credential_vault.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/sftp/data/sftp_gateway.dart';
import 'package:simptem/features/sftp/presentation/sftp_page.dart';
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

class _FakeSftpGateway implements SftpGateway {
  final Map<String, SftpListResult> listResponses;
  final Map<String, Uint8List> downloadResponses;
  final List<String> downloadedPaths = [];

  _FakeSftpGateway({
    required this.listResponses,
    required this.downloadResponses,
  });

  @override
  Future<SftpListResult> listDirectory({
    required SftpConnectionConfig config,
    required String path,
  }) async {
    return listResponses[path] ??
        const SftpListResult(absolutePath: '/home/dev', entries: []);
  }

  @override
  Future<Uint8List> downloadFile({
    required SftpConnectionConfig config,
    required String remotePath,
  }) async {
    downloadedPaths.add(remotePath);
    return downloadResponses[remotePath] ?? Uint8List(0);
  }
}

void main() {
  testWidgets('sftp page shows no-active-connection state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const SftpPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sftp-no-active-connection')), findsOneWidget);
  });

  testWidgets('sftp page lists directories and downloads files', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final hostRepo = InMemoryHostRepository();
    final host = Host()
      ..alias = 'Ubuntu VM'
      ..hostname = '10.0.0.40'
      ..port = 22
      ..username = 'dev'
      ..authType = 'password';
    await hostRepo.upsert(host);

    final vault = InMemoryCredentialVault();
    await vault.save(
      credentialId(
        host: host.hostname,
        port: host.port,
        username: host.username,
        authType: host.authType,
      ),
      encodeCredentialPayload(HostCredentialPayload.password('secret')),
    );

    final fakeGateway = _FakeSftpGateway(
      listResponses: {
        '.': const SftpListResult(
          absolutePath: '/home/dev',
          entries: [
            SftpEntry(name: 'Documents', isDirectory: true),
            SftpEntry(name: 'app.log', isDirectory: false, size: 120000),
          ],
        ),
        '/home/dev/Documents': const SftpListResult(
          absolutePath: '/home/dev/Documents',
          entries: [
            SftpEntry(name: 'notes.txt', isDirectory: false, size: 1024),
          ],
        ),
      },
      downloadResponses: {
        '/home/dev/Documents/notes.txt': Uint8List.fromList([1, 2, 3]),
      },
    );

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        hostRepositoryProvider.overrideWithValue(hostRepo),
        credentialVaultProvider.overrideWithValue(vault),
        sftpGatewayProvider.overrideWithValue(fakeGateway),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.40',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const SftpPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('/home/dev'), findsOneWidget);
    expect(find.byKey(const Key('sftp-entry-Documents')), findsOneWidget);
    expect(find.byKey(const Key('sftp-entry-app.log')), findsOneWidget);

    await tester.tap(find.byKey(const Key('sftp-entry-Documents')));
    await tester.pumpAndSettle();

    expect(find.text('/home/dev/Documents'), findsOneWidget);
    expect(find.byKey(const Key('sftp-entry-notes.txt')), findsOneWidget);

    await tester.tap(find.byKey(const Key('sftp-download-notes.txt')));
    await tester.pump(const Duration(milliseconds: 100));

    expect(fakeGateway.downloadedPaths, ['/home/dev/Documents/notes.txt']);
  });
}
