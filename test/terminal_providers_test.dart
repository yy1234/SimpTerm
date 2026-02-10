import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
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
  test(
    'connectionsManagerProvider uses reconnect settings from app settings',
    () async {
      SharedPreferences.setMockInitialValues({
        'settings.terminal_reconnect_max_attempts': 7,
        'settings.terminal_reconnect_base_delay_seconds': 4,
      });
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        ],
      );
      addTearDown(container.dispose);

      final manager = container.read(connectionsManagerProvider.notifier);

      expect(manager.autoReconnectMaxAttempts, 7);
      expect(manager.autoReconnectBaseDelay, const Duration(seconds: 4));
    },
  );

  test('connectionsManagerProvider falls back to reconnect defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
      ],
    );
    addTearDown(container.dispose);

    final manager = container.read(connectionsManagerProvider.notifier);

    expect(manager.autoReconnectMaxAttempts, equals(3));
    expect(manager.autoReconnectBaseDelay, const Duration(seconds: 1));
  });
}
