import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/security/credential_vault.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';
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
  testWidgets('connect closes quick connect sheet', (tester) async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(repo),
          sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
          credentialVaultProvider.overrideWithValue(vault),
        ],
        child: buildTestApp(const HostsListPage()),
      ),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final fields = find.descendant(
      of: find.byType(QuickConnectSheet),
      matching: find.byType(TextField),
    );

    await tester.enterText(fields.at(0), '192.168.0.10');
    await tester.enterText(fields.at(1), 'root');
    await tester.enterText(fields.at(2), 'secret');
    await tester.pump();

    await tester.tap(find.text('Connect'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(QuickConnectSheet, skipOffstage: false), findsNothing);
  });

  testWidgets('connect failure keeps quick connect sheet open', (tester) async {
    final repo = InMemoryHostRepository();
    final vault = InMemoryCredentialVault();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hostRepositoryProvider.overrideWithValue(repo),
          sshSessionManagerProvider.overrideWithValue(_FailingSshManager()),
          credentialVaultProvider.overrideWithValue(vault),
        ],
        child: buildTestApp(const HostsListPage()),
      ),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final fields = find.descendant(
      of: find.byType(QuickConnectSheet),
      matching: find.byType(TextField),
    );

    await tester.enterText(fields.at(0), '10.0.0.2');
    await tester.enterText(fields.at(1), 'root');
    await tester.enterText(fields.at(2), 'bad');
    await tester.pump();

    await tester.tap(find.text('Connect'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(QuickConnectSheet, skipOffstage: false), findsOneWidget);
  });
}
