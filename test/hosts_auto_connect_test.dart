import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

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
  testWidgets('tapping host auto-connects when credential exists', (tester) async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();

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
      encodeCredentialPayload(
        HostCredentialPayload.password('secret'),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(repo),
          credentialVaultProvider.overrideWithValue(vault),
          sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        ],
        child: const MaterialApp(home: HostsListPage()),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('My Server'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(TerminalPage), findsOneWidget);
  });
}
