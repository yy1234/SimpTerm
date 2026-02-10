import 'package:dartssh2/dartssh2.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

typedef SshConnector =
    Future<SshSessionHandle> Function(SshConnectRequest request);

abstract class TerminalSessionManager {
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  });
}

class SshSessionManager implements TerminalSessionManager {
  static const Map<String, String> _defaultShellEnvironment = {
    // 主动声明 UTF-8 locale，降低远端返回中文乱码的概率。
    'LANG': 'C.UTF-8',
    'LC_ALL': 'C.UTF-8',
    'LC_CTYPE': 'C.UTF-8',
    // 对 TUI（如 codexcli）声明终端能力，减少界面错乱。
    'TERM': 'xterm-256color',
    'COLORTERM': 'truecolor',
  };

  final int keepAliveSeconds;
  final SshConnector _connector;

  SshSessionManager({this.keepAliveSeconds = 15, SshConnector? connector})
    : _connector = connector ?? _defaultConnector;

  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) {
    return _connector(
      SshConnectRequest(
        host: host,
        port: port,
        username: username,
        auth: auth,
        keepAliveSeconds: keepAliveSeconds,
        environment: _defaultShellEnvironment,
      ),
    );
  }

  static Future<SshSessionHandle> _defaultConnector(
    SshConnectRequest request,
  ) async {
    final socket = await SSHSocket.connect(
      request.host,
      request.port,
      timeout: const Duration(seconds: 10),
    );

    List<SSHKeyPair>? identities;
    SSHPasswordRequestHandler? onPasswordRequest;

    switch (request.auth) {
      case SshPasswordAuth(:final password):
        onPasswordRequest = () => password;
        break;
      case SshKeyAuth(:final privateKey, :final passphrase):
        identities = SSHKeyPair.fromPem(privateKey, passphrase);
        break;
    }

    final client = SSHClient(
      socket,
      username: request.username,
      identities: identities,
      onPasswordRequest: onPasswordRequest,
      keepAliveInterval: Duration(seconds: request.keepAliveSeconds),
    );

    final session = await client.shell(
      environment: request.environment.isEmpty ? null : request.environment,
    );

    return SshSessionHandle(
      isConnected: true,
      stdout: session.stdout,
      stderr: session.stderr,
      stdin: session.stdin,
      done: session.done,
      resizeTerminal: (width, height) async {
        session.resizeTerminal(width, height);
      },
      close: () async {
        client.close();
        await socket.close();
      },
    );
  }
}
