import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:simptem/features/terminal/presentation/connections_page.dart';

import 'test_app.dart';

class _AlwaysFailSshManager implements TerminalSessionManager {
  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    throw Exception('permission denied');
  }
}

void main() {
  testWidgets('error status shows concise disconnect reason', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_AlwaysFailSshManager()),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.200',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );

    expect(success, isFalse);
    expect(
      container.read(connectionsManagerProvider).activeConnection?.status,
      TerminalConnectionStatus.error,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('permission denied'), findsOneWidget);
  });
}
