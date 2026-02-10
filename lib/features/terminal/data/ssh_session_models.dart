import 'dart:async';
import 'dart:typed_data';

sealed class SshAuth {
  const SshAuth();

  const factory SshAuth.password(String password) = SshPasswordAuth;
  const factory SshAuth.key({required String privateKey, String? passphrase}) =
      SshKeyAuth;
}

final class SshPasswordAuth extends SshAuth {
  final String password;
  const SshPasswordAuth(this.password);
}

final class SshKeyAuth extends SshAuth {
  final String privateKey;
  final String? passphrase;
  const SshKeyAuth({required this.privateKey, this.passphrase});
}

class SshConnectRequest {
  final String host;
  final int port;
  final String username;
  final SshAuth auth;
  final int keepAliveSeconds;
  final Map<String, String> environment;

  const SshConnectRequest({
    required this.host,
    required this.port,
    required this.username,
    required this.auth,
    required this.keepAliveSeconds,
    this.environment = const {},
  });
}

class SshSessionHandle {
  final bool isConnected;
  final Stream<Uint8List> stdout;
  final Stream<Uint8List> stderr;
  final StreamSink<Uint8List> stdin;
  final Future<void> done;
  final Future<void> Function(int width, int height)? resizeTerminal;
  final Future<void> Function() close;

  SshSessionHandle({
    required this.isConnected,
    required this.stdout,
    required this.stderr,
    required this.stdin,
    required this.done,
    this.resizeTerminal,
    required this.close,
  });

  factory SshSessionHandle.connected() {
    final input = StreamController<Uint8List>();
    final output = StreamController<Uint8List>();
    return SshSessionHandle(
      isConnected: true,
      stdout: output.stream,
      stderr: Stream<Uint8List>.empty(),
      stdin: input.sink,
      done: Future.wait([input.done, output.done]),
      close: () async {
        await input.close();
        await output.close();
      },
    );
  }
}
