import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/application/terminal_session_controller.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

void main() {
  test('connect transitions to connected', () async {
    final controller = TerminalSessionController(_FakeSessionManager());
    await controller.connect(_FakeConnectRequest());
    expect(controller.state.status, TerminalStatus.connected);
  });
}

class _FakeConnectRequest extends TerminalConnectRequest {
  _FakeConnectRequest()
      : super(
          host: '1.2.3.4',
          port: 22,
          username: 'u',
          auth: const SshAuth.password('p'),
        );
}

class _FakeSessionManager implements TerminalSessionManager {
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
