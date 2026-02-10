import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:xterm/xterm.dart';

/// A test-friendly session handle used by basic state tests.
SshSessionHandle _testHandle() {
  final input = StreamController<Uint8List>.broadcast();
  final output = StreamController<Uint8List>.broadcast();
  final doneCompleter = Completer<void>();

  return SshSessionHandle(
    isConnected: true,
    stdout: output.stream,
    stderr: Stream<Uint8List>.empty(),
    stdin: input.sink,
    done: doneCompleter.future,
    close: () async {
      if (!doneCompleter.isCompleted) {
        doneCompleter.complete();
      }
      await input.close();
      await output.close();
    },
  );
}

class _FakeSshManager implements TerminalSessionManager {
  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    return _testHandle();
  }
}

class _ControllableSshManager implements TerminalSessionManager {
  final stdoutController = StreamController<Uint8List>.broadcast();
  final stderrController = StreamController<Uint8List>.broadcast();
  final stdinController = StreamController<Uint8List>.broadcast();
  final doneCompleter = Completer<void>();

  int? lastResizeWidth;
  int? lastResizeHeight;

  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    return SshSessionHandle(
      isConnected: true,
      stdout: stdoutController.stream,
      stderr: stderrController.stream,
      stdin: stdinController.sink,
      done: doneCompleter.future,
      resizeTerminal: (width, height) async {
        lastResizeWidth = width;
        lastResizeHeight = height;
      },
      close: () async {
        if (!doneCompleter.isCompleted) {
          doneCompleter.complete();
        }
        await stdinController.close();
        await stdoutController.close();
        await stderrController.close();
      },
    );
  }
}

class _ReconnectScenarioSshManager implements TerminalSessionManager {
  final int failReconnectAttempts;

  int connectCount = 0;
  final List<Completer<void>> doneCompleters = [];

  _ReconnectScenarioSshManager({this.failReconnectAttempts = 0});

  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    connectCount += 1;

    final reconnectAttempt = connectCount - 1;
    if (reconnectAttempt > 0 && reconnectAttempt <= failReconnectAttempts) {
      throw Exception('reconnect failed #$reconnectAttempt');
    }

    final stdoutController = StreamController<Uint8List>.broadcast();
    final stderrController = StreamController<Uint8List>.broadcast();
    final stdinController = StreamController<Uint8List>.broadcast();
    final doneCompleter = Completer<void>();
    doneCompleters.add(doneCompleter);

    return SshSessionHandle(
      isConnected: true,
      stdout: stdoutController.stream,
      stderr: stderrController.stream,
      stdin: stdinController.sink,
      done: doneCompleter.future,
      close: () async {
        if (!doneCompleter.isCompleted) {
          doneCompleter.complete();
        }
        await stdinController.close();
        await stdoutController.close();
        await stderrController.close();
      },
    );
  }
}

String _terminalText(TerminalConnection connection) {
  final buffer = StringBuffer();
  connection.terminal.lines.forEach((line) {
    buffer.writeln(line.getText());
  });
  return buffer.toString();
}

void main() {
  test('connect adds a session and sets active', () async {
    final manager = ConnectionsManager(_FakeSshManager());

    expect(manager.state.isEmpty, true);

    await manager.connect(
      host: '192.168.0.10',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    expect(manager.state.count, 1);
    expect(manager.state.activeIndex, 0);
    expect(
      manager.state.activeConnection?.status,
      TerminalConnectionStatus.connected,
    );
  });

  test('close removes session', () async {
    final manager = ConnectionsManager(_FakeSshManager());

    await manager.connect(
      host: '192.168.0.10',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );
    expect(manager.state.count, 1);

    await manager.close(0);
    expect(manager.state.count, 0);
  });

  test('switchTo changes active index', () async {
    final manager = ConnectionsManager(_FakeSshManager());

    await manager.connect(
      host: '10.0.0.1',
      port: 22,
      username: 'a',
      auth: const SshAuth.password('pw'),
    );
    await manager.connect(
      host: '10.0.0.2',
      port: 22,
      username: 'b',
      auth: const SshAuth.password('pw'),
    );

    expect(manager.state.activeIndex, 1);

    manager.switchTo(0);
    expect(manager.state.activeIndex, 0);
  });

  test('setActiveThemeOverride updates active connection override', () async {
    final manager = ConnectionsManager(_FakeSshManager());

    await manager.connect(
      host: '10.0.0.2',
      port: 22,
      username: 'b',
      auth: const SshAuth.password('pw'),
    );

    manager.setActiveThemeOverride('nord');
    expect(manager.state.activeConnection?.terminalThemeIdOverride, 'nord');

    manager.setActiveThemeOverride(null);
    expect(manager.state.activeConnection?.terminalThemeIdOverride, isNull);
  });

  test('setActiveFontAndCursorOverrides update active connection', () async {
    final manager = ConnectionsManager(_FakeSshManager());

    await manager.connect(
      host: '10.0.0.7',
      port: 22,
      username: 'dev',
      auth: const SshAuth.password('pw'),
    );

    manager.setActiveFontSizeOverride(18);
    manager.setActiveCursorStyleOverride('bar');
    expect(manager.state.activeConnection?.terminalFontSizeOverride, 18);
    expect(manager.state.activeConnection?.terminalCursorStyleOverride, 'bar');

    manager.setActiveFontSizeOverride(null);
    manager.setActiveCursorStyleOverride(null);
    expect(manager.state.activeConnection?.terminalFontSizeOverride, isNull);
    expect(manager.state.activeConnection?.terminalCursorStyleOverride, isNull);
  });

  test('stdout split utf8 bytes still renders chinese text', () async {
    final sshManager = _ControllableSshManager();
    final manager = ConnectionsManager(sshManager);

    await manager.connect(
      host: '10.0.0.3',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    final bytes = utf8.encode('中文界面');
    sshManager.stdoutController.add(Uint8List.fromList(bytes.sublist(0, 2)));
    sshManager.stdoutController.add(Uint8List.fromList(bytes.sublist(2)));

    await Future<void>.delayed(Duration.zero);

    final active = manager.state.activeConnection;
    expect(active, isNotNull);
    expect(_terminalText(active!), contains('中文界面'));

    await manager.close(0);
  });

  test('terminal resize is forwarded to ssh pty', () async {
    final sshManager = _ControllableSshManager();
    final manager = ConnectionsManager(sshManager);

    await manager.connect(
      host: '10.0.0.6',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    final active = manager.state.activeConnection;
    expect(active, isNotNull);

    active!.terminal.resize(120, 40);
    await Future<void>.delayed(Duration.zero);

    expect(sshManager.lastResizeWidth, 120);
    expect(sshManager.lastResizeHeight, 40);

    await manager.close(0);
  });

  test('terminal enter key is forwarded to ssh stdin', () async {
    final sshManager = _ControllableSshManager();
    final manager = ConnectionsManager(sshManager);

    await manager.connect(
      host: '10.0.0.4',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    final active = manager.state.activeConnection;
    expect(active, isNotNull);

    final nextInput = sshManager.stdinController.stream.first;
    active!.terminal.keyInput(TerminalKey.enter);
    final bytes = await nextInput.timeout(const Duration(seconds: 1));

    expect(utf8.decode(bytes), anyOf('\r', '\n', '\r\n'));

    await manager.close(0);
  });

  test('sendActiveSnippetCommand forwards command with newline', () async {
    final sshManager = _ControllableSshManager();
    final manager = ConnectionsManager(sshManager);

    await manager.connect(
      host: '10.0.0.5',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    final nextInput = sshManager.stdinController.stream.first;
    manager.sendActiveSnippetCommand('ls -la');
    final bytes = await nextInput.timeout(const Duration(seconds: 1));

    expect(utf8.decode(bytes), 'ls -la\n');

    await manager.close(0);
  });

  test('sendActiveCommandLine forwards raw command with newline', () async {
    final sshManager = _ControllableSshManager();
    final manager = ConnectionsManager(sshManager);

    await manager.connect(
      host: '10.0.0.11',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    final nextInput = sshManager.stdinController.stream.first;
    manager.sendActiveCommandLine('  echo hello  ');
    final bytes = await nextInput.timeout(const Duration(seconds: 1));

    expect(utf8.decode(bytes), '  echo hello  \n');

    await manager.close(0);
  });

  test('unexpected session close triggers auto reconnect', () async {
    final sshManager = _ReconnectScenarioSshManager();
    final manager = ConnectionsManager(
      sshManager,
      autoReconnectMaxAttempts: 2,
      autoReconnectBaseDelay: const Duration(milliseconds: 5),
    );

    await manager.connect(
      host: '10.0.0.21',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    expect(sshManager.connectCount, 1);
    expect(manager.state.activeConnection?.status, TerminalConnectionStatus.connected);

    sshManager.doneCompleters.first.complete();
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(sshManager.connectCount, 2);
    expect(manager.state.activeConnection?.status, TerminalConnectionStatus.connected);
    expect(manager.state.activeConnection?.reconnectAttempt, 0);

    await manager.close(0);
  });

  test('auto reconnect stops after max attempts', () async {
    final sshManager = _ReconnectScenarioSshManager(failReconnectAttempts: 2);
    final manager = ConnectionsManager(
      sshManager,
      autoReconnectMaxAttempts: 2,
      autoReconnectBaseDelay: const Duration(milliseconds: 5),
    );

    await manager.connect(
      host: '10.0.0.22',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    sshManager.doneCompleters.first.complete();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    final active = manager.state.activeConnection;
    expect(sshManager.connectCount, 3);
    expect(active?.status, TerminalConnectionStatus.error);
    expect(active?.reconnectAttempt, 2);

    await manager.close(0);
  });

  test('manual reconnect reconnects active session immediately', () async {
    final sshManager = _ReconnectScenarioSshManager();
    final manager = ConnectionsManager(
      sshManager,
      autoReconnectMaxAttempts: 2,
      autoReconnectBaseDelay: const Duration(milliseconds: 5),
    );

    await manager.connect(
      host: '10.0.0.23',
      port: 22,
      username: 'root',
      auth: const SshAuth.password('pw'),
    );

    expect(sshManager.connectCount, 1);
    await manager.reconnectActive();

    expect(sshManager.connectCount, 2);
    expect(manager.state.activeConnection?.status, TerminalConnectionStatus.connected);

    await manager.close(0);
  });
}
