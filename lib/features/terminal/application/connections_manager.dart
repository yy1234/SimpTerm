import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:xterm/xterm.dart';

/// A single terminal session with its metadata.
///
/// 说明：一个 TerminalConnection 对应一个独立 SSH 会话。
/// UI 层通过 `Terminal` 渲染，网络层通过 `SshSessionHandle` 收发数据。
class TerminalConnection {
  final String id;
  final String hostLabel;
  final String host;
  final int port;
  final String username;

  /// 仅用于自动重连与手动重连。
  /// 测试场景允许为 null，不影响纯 UI 渲染。
  final SshAuth? auth;

  final Terminal terminal;

  /// 主机级终端外观覆盖；为空时跟随全局设置。
  String? terminalThemeIdOverride;
  double? terminalFontSizeOverride;
  String? terminalCursorStyleOverride;

  TerminalConnectionStatus status;
  SshSessionHandle? session;
  String? error;

  /// 自动重连相关状态。
  int reconnectAttempt;
  final int reconnectMaxAttempts;

  StreamSubscription<String>? _stdoutSub;
  StreamSubscription<String>? _stderrSub;

  TerminalConnection({
    required this.id,
    required this.hostLabel,
    required this.host,
    required this.port,
    required this.username,
    this.auth,
    this.terminalThemeIdOverride,
    this.terminalFontSizeOverride,
    this.terminalCursorStyleOverride,
    this.reconnectAttempt = 0,
    this.reconnectMaxAttempts = ConnectionsManager.defaultAutoReconnectMaxAttempts,
    TerminalConnectionStatus? status,
  }) : terminal = Terminal(maxLines: 10000),
       status = status ?? TerminalConnectionStatus.connecting;

  void bindSession(SshSessionHandle handle) {
    session = handle;
    status = TerminalConnectionStatus.connected;
    reconnectAttempt = 0;
    error = null;

    // 重新绑定前清理旧订阅，避免重复写入。
    _stdoutSub?.cancel();
    _stderrSub?.cancel();

    // 终端输入 -> SSH stdin
    terminal.onOutput = (data) {
      handle.stdin.add(Uint8List.fromList(utf8.encode(data)));
    };

    // 把本地 terminal 尺寸同步到远端 PTY，避免 TUI 布局错位。
    terminal.onResize = (width, height, _, _) {
      if (width <= 0 || height <= 0) return;
      handle.resizeTerminal?.call(width, height);
    };

    // SSH stdout/stderr -> 终端输出
    // 使用流式 UTF-8 解码，避免多字节字符（如中文）在分包时被错误切断。
    const decoder = Utf8Decoder(allowMalformed: true);
    _stdoutSub = decoder.bind(handle.stdout).listen((text) {
      terminal.write(text);
    });
    _stderrSub = decoder.bind(handle.stderr).listen((text) {
      terminal.write(text);
    });
  }

  Future<void> dispose() async {
    terminal.onOutput = null;
    terminal.onResize = null;
    await _stdoutSub?.cancel();
    await _stderrSub?.cancel();

    final active = session;
    session = null;
    if (active != null) {
      await active.close();
    }
  }
}

enum TerminalConnectionStatus { connecting, connected, error, disconnected }

/// State holding all active connections and the currently selected one.
///
/// 说明：ConnectionsState 是“多会话终端”的单一状态源。
/// - connections: 当前打开的连接列表
/// - activeIndex: 当前正在显示的连接索引
class ConnectionsState {
  final List<TerminalConnection> connections;
  final int activeIndex;

  const ConnectionsState({this.connections = const [], this.activeIndex = 0});

  int get count => connections.length;
  bool get isEmpty => connections.isEmpty;

  TerminalConnection? get activeConnection =>
      connections.isNotEmpty &&
          activeIndex >= 0 &&
          activeIndex < connections.length
      ? connections[activeIndex]
      : null;

  ConnectionsState copyWith({
    List<TerminalConnection>? connections,
    int? activeIndex,
  }) {
    return ConnectionsState(
      connections: connections ?? this.connections,
      activeIndex: activeIndex ?? this.activeIndex,
    );
  }
}

/// Manages multiple terminal connections.
///
/// 设计意图：把“连接生命周期”与“页面展示”解耦。
/// 页面只关心状态渲染；连接、切换、关闭由该管理器统一处理。
class ConnectionsManager extends StateNotifier<ConnectionsState> {
  static const int defaultAutoReconnectMaxAttempts = 3;
  static const Duration defaultAutoReconnectBaseDelay = Duration(seconds: 1);

  final TerminalSessionManager _sessionManager;
  final int autoReconnectMaxAttempts;
  final Duration autoReconnectBaseDelay;

  final Map<String, Timer> _reconnectTimers = {};
  bool _isDisposed = false;

  ConnectionsManager(
    this._sessionManager, {
    this.autoReconnectMaxAttempts = defaultAutoReconnectMaxAttempts,
    this.autoReconnectBaseDelay = defaultAutoReconnectBaseDelay,
  }) : super(const ConnectionsState());

  /// Open a new connection. Returns true when connected.
  Future<bool> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
    String? label,
    String? terminalThemeIdOverride,
    double? terminalFontSizeOverride,
    String? terminalCursorStyleOverride,
  }) async {
    final id = '${host}_${port}_${DateTime.now().millisecondsSinceEpoch}';
    final connection = TerminalConnection(
      id: id,
      hostLabel: label ?? '$username@$host',
      host: host,
      port: port,
      username: username,
      auth: auth,
      terminalThemeIdOverride: _normalizeThemeOverride(terminalThemeIdOverride),
      terminalFontSizeOverride: _normalizeFontSizeOverride(
        terminalFontSizeOverride,
      ),
      terminalCursorStyleOverride: _normalizeCursorStyleOverride(
        terminalCursorStyleOverride,
      ),
      reconnectMaxAttempts: autoReconnectMaxAttempts,
    );

    // 先把“连接中”会话放入列表，保证 UI 立刻可见。
    final updated = [...state.connections, connection];
    state = state.copyWith(
      connections: updated,
      activeIndex: updated.length - 1,
    );

    final connected = await _openConnection(connection);
    _publish();
    return connected;
  }

  /// 手动重连指定连接。
  Future<void> reconnect(int index) async {
    if (index < 0 || index >= state.connections.length) return;
    final connection = state.connections[index];

    _cancelReconnectTimer(connection.id);

    final previousSession = connection.session;
    connection.session = null;
    if (previousSession != null) {
      await previousSession.close();
    }

    connection.reconnectAttempt = 0;
    connection.status = TerminalConnectionStatus.connecting;
    connection.error = null;
    _publish();

    final connected = await _openConnection(connection);
    if (!connected) {
      _scheduleReconnect(connection);
      return;
    }

    _publish();
  }

  /// 手动重连当前活跃连接。
  Future<void> reconnectActive() async {
    if (state.isEmpty) return;
    await reconnect(state.activeIndex);
  }

  /// 动态设置当前会话主题覆盖（null 表示跟随全局）。
  void setActiveThemeOverride(String? themeId) {
    final active = state.activeConnection;
    if (active == null) return;
    active.terminalThemeIdOverride = _normalizeThemeOverride(themeId);
    _publish();
  }

  /// 动态设置当前会话字号覆盖（null 表示跟随全局）。
  void setActiveFontSizeOverride(double? fontSize) {
    final active = state.activeConnection;
    if (active == null) return;
    active.terminalFontSizeOverride = _normalizeFontSizeOverride(fontSize);
    _publish();
  }

  /// 动态设置当前会话光标样式覆盖（null 表示跟随全局）。
  void setActiveCursorStyleOverride(String? style) {
    final active = state.activeConnection;
    if (active == null) return;
    active.terminalCursorStyleOverride = _normalizeCursorStyleOverride(style);
    _publish();
  }

  /// 将一行命令发送到当前活跃 SSH 会话。
  /// [rawCommand] 会保留输入内容，仅在空白校验时做 trim。
  void sendActiveCommandLine(String rawCommand) {
    final active = state.activeConnection;
    if (active == null || active.session == null) return;
    if (rawCommand.trim().isEmpty) return;

    active.session!.stdin.add(Uint8List.fromList(utf8.encode('$rawCommand\n')));
  }

  /// 将 snippet 命令发送到当前活跃 SSH 会话。
  void sendActiveSnippetCommand(String command) {
    sendActiveCommandLine(command.trim());
  }

  String? _normalizeThemeOverride(String? themeId) {
    if (themeId == null) return null;
    final normalized = themeId.trim();
    if (normalized.isEmpty) return null;
    return normalized;
  }

  double? _normalizeFontSizeOverride(double? fontSize) {
    if (fontSize == null) return null;
    return fontSize.clamp(10.0, 24.0).toDouble();
  }

  String? _normalizeCursorStyleOverride(String? style) {
    if (style == null) return null;
    return switch (style) {
      'block' => 'block',
      'underline' => 'underline',
      'bar' => 'bar',
      _ => null,
    };
  }

  /// Switch to a connection by index.
  void switchTo(int index) {
    if (index >= 0 && index < state.connections.length) {
      state = state.copyWith(activeIndex: index);
    }
  }

  /// Close and remove a connection by index.
  Future<void> close(int index) async {
    if (index < 0 || index >= state.connections.length) return;
    final conn = state.connections[index];
    conn.status = TerminalConnectionStatus.disconnected;
    conn.error = null;
    conn.reconnectAttempt = 0;
    _cancelReconnectTimer(conn.id);
    await conn.dispose();

    final updated = [...state.connections]..removeAt(index);
    int newIndex = state.activeIndex;
    if (newIndex >= updated.length) {
      newIndex = updated.isEmpty ? 0 : updated.length - 1;
    }
    state = state.copyWith(connections: updated, activeIndex: newIndex);
  }

  Future<bool> _openConnection(TerminalConnection connection) async {
    final auth = connection.auth;
    if (auth == null) {
      connection.status = TerminalConnectionStatus.error;
      connection.error = 'Missing auth info for reconnect';
      return false;
    }

    try {
      final session = await _sessionManager.connect(
        host: connection.host,
        port: connection.port,
        username: connection.username,
        auth: auth,
      );
      connection.bindSession(session);
      _watchSessionDone(connection, session);
      return true;
    } catch (e) {
      connection.status = TerminalConnectionStatus.error;
      connection.error = e.toString();
      return false;
    }
  }

  void _watchSessionDone(TerminalConnection connection, SshSessionHandle session) {
    session.done.then((_) {
      _onSessionEnded(connection: connection, session: session);
    }).catchError((Object error, StackTrace _) {
      _onSessionEnded(connection: connection, session: session, cause: error);
    });
  }

  void _onSessionEnded({
    required TerminalConnection connection,
    required SshSessionHandle session,
    Object? cause,
  }) {
    if (_isDisposed) return;

    final latest = _findConnectionById(connection.id);
    if (latest == null) return;

    if (!identical(latest.session, session)) return;
    if (latest.status == TerminalConnectionStatus.disconnected) return;

    latest.session = null;
    if (cause != null) {
      latest.error = cause.toString();
    }

    _scheduleReconnect(latest);
  }

  void _scheduleReconnect(TerminalConnection connection) {
    if (_isDisposed) return;
    if (connection.status == TerminalConnectionStatus.disconnected) return;

    _cancelReconnectTimer(connection.id);

    if (connection.reconnectAttempt >= connection.reconnectMaxAttempts) {
      connection.status = TerminalConnectionStatus.error;
      connection.error ??= 'Auto reconnect failed';
      _publish();
      return;
    }

    connection.reconnectAttempt += 1;
    connection.status = TerminalConnectionStatus.connecting;
    _publish();

    final delay = _nextReconnectDelay(connection.reconnectAttempt);
    _reconnectTimers[connection.id] = Timer(delay, () async {
      _reconnectTimers.remove(connection.id);

      if (_isDisposed) return;

      final latest = _findConnectionById(connection.id);
      if (latest == null) return;
      if (latest.status == TerminalConnectionStatus.disconnected) return;

      final connected = await _openConnection(latest);
      if (!connected) {
        _scheduleReconnect(latest);
        return;
      }

      _publish();
    });
  }

  Duration _nextReconnectDelay(int attempt) {
    final safeAttempt = attempt < 1 ? 1 : attempt;
    final multiplier = 1 << (safeAttempt - 1);
    final ms = autoReconnectBaseDelay.inMilliseconds * multiplier;
    return Duration(milliseconds: ms < 1 ? 1 : ms);
  }

  TerminalConnection? _findConnectionById(String id) {
    for (final connection in state.connections) {
      if (connection.id == id) return connection;
    }
    return null;
  }

  void _cancelReconnectTimer(String connectionId) {
    _reconnectTimers.remove(connectionId)?.cancel();
  }

  void _publish() {
    if (_isDisposed) return;
    state = state.copyWith(connections: [...state.connections]);
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final timer in _reconnectTimers.values) {
      timer.cancel();
    }
    _reconnectTimers.clear();

    for (final c in state.connections) {
      unawaited(c.dispose());
    }
    super.dispose();
  }
}
