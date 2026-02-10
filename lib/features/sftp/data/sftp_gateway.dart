import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

class SftpEntry {
  final String name;
  final bool isDirectory;
  final int? size;

  const SftpEntry({required this.name, required this.isDirectory, this.size});
}

class SftpListResult {
  final String absolutePath;
  final List<SftpEntry> entries;

  const SftpListResult({required this.absolutePath, required this.entries});
}

class SftpConnectionConfig {
  final String host;
  final int port;
  final String username;
  final SshAuth auth;

  const SftpConnectionConfig({
    required this.host,
    required this.port,
    required this.username,
    required this.auth,
  });
}

abstract class SftpGateway {
  Future<SftpListResult> listDirectory({
    required SftpConnectionConfig config,
    required String path,
  });

  Future<Uint8List> downloadFile({
    required SftpConnectionConfig config,
    required String remotePath,
  });
}

class DartSftpGateway implements SftpGateway {
  const DartSftpGateway();

  @override
  Future<SftpListResult> listDirectory({
    required SftpConnectionConfig config,
    required String path,
  }) {
    return _withClient(config, (client) async {
      final sftp = await client.sftp();
      try {
        final absolutePath = await sftp.absolute(path);
        final names = await sftp.listdir(absolutePath);

        final entries = <SftpEntry>[];
        for (final name in names) {
          if (name.filename == '.' || name.filename == '..') continue;
          entries.add(
            SftpEntry(
              name: name.filename,
              isDirectory: name.attr.isDirectory,
              size: name.attr.size,
            ),
          );
        }

        entries.sort((a, b) {
          if (a.isDirectory != b.isDirectory) {
            return a.isDirectory ? -1 : 1;
          }
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });

        return SftpListResult(absolutePath: absolutePath, entries: entries);
      } finally {
        sftp.close();
      }
    });
  }

  @override
  Future<Uint8List> downloadFile({
    required SftpConnectionConfig config,
    required String remotePath,
  }) {
    return _withClient(config, (client) async {
      final sftp = await client.sftp();
      try {
        final absolutePath = await sftp.absolute(remotePath);
        final file = await sftp.open(absolutePath);
        try {
          return await file.readBytes();
        } finally {
          await file.close();
        }
      } finally {
        sftp.close();
      }
    });
  }

  Future<T> _withClient<T>(
    SftpConnectionConfig config,
    Future<T> Function(SSHClient client) run,
  ) async {
    final socket = await SSHSocket.connect(
      config.host,
      config.port,
      timeout: const Duration(seconds: 10),
    );

    List<SSHKeyPair>? identities;
    SSHPasswordRequestHandler? onPasswordRequest;

    switch (config.auth) {
      case SshPasswordAuth(:final password):
        onPasswordRequest = () => password;
        break;
      case SshKeyAuth(:final privateKey, :final passphrase):
        identities = SSHKeyPair.fromPem(privateKey, passphrase);
        break;
    }

    final client = SSHClient(
      socket,
      username: config.username,
      identities: identities,
      onPasswordRequest: onPasswordRequest,
      keepAliveInterval: const Duration(seconds: 15),
    );

    try {
      return await run(client);
    } finally {
      client.close();
      await socket.close();
    }
  }
}

final sftpGatewayProvider = Provider<SftpGateway>((ref) {
  return const DartSftpGateway();
});
