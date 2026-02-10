import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

void main() {
  test('connect uses provided connector', () async {
    final connector = _FakeSshConnector();
    final manager = SshSessionManager(connector: connector.call);

    final result = await manager.connect(
      host: '1.2.3.4',
      port: 22,
      username: 'u',
      auth: const SshAuth.password('p'),
    );

    expect(result.isConnected, true);
    expect(connector.lastRequest, isNotNull);
  });

  test('connect request includes utf8 locale environment', () async {
    final connector = _FakeSshConnector();
    final manager = SshSessionManager(connector: connector.call);

    await manager.connect(
      host: '5.6.7.8',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    final request = connector.lastRequest;
    expect(request, isNotNull);
    expect(request!.environment['LANG'], 'C.UTF-8');
    expect(request.environment['LC_ALL'], 'C.UTF-8');
    expect(request.environment['LC_CTYPE'], 'C.UTF-8');
    expect(request.environment['TERM'], 'xterm-256color');
    expect(request.environment['COLORTERM'], 'truecolor');
  });
}

class _FakeSshConnector {
  SshConnectRequest? lastRequest;

  Future<SshSessionHandle> call(SshConnectRequest request) async {
    lastRequest = request;
    return SshSessionHandle.connected();
  }
}
