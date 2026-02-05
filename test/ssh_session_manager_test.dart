import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

void main() {
  test('connect uses provided connector', () async {
    final manager = SshSessionManager(connector: _FakeSshConnector());
    final result = await manager.connect(
      host: '1.2.3.4',
      port: 22,
      username: 'u',
      auth: const SshAuth.password('p'),
    );
    expect(result.isConnected, true);
  });
}

class _FakeSshConnector {
  Future<SshSessionHandle> call(SshConnectRequest request) async {
    return SshSessionHandle.connected();
  }
}
