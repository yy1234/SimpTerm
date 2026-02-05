import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

enum TerminalStatus { idle, connecting, connected, error, disconnected }

class TerminalSessionState {
  final TerminalStatus status;
  final String? error;
  final String? host;
  final SshSessionHandle? session;

  const TerminalSessionState({
    required this.status,
    this.error,
    this.host,
    this.session,
  });

  factory TerminalSessionState.idle() {
    return const TerminalSessionState(status: TerminalStatus.idle);
  }

  TerminalSessionState copyWith({
    TerminalStatus? status,
    String? error,
    String? host,
    SshSessionHandle? session,
  }) {
    return TerminalSessionState(
      status: status ?? this.status,
      error: error,
      host: host ?? this.host,
      session: session ?? this.session,
    );
  }
}

class TerminalConnectRequest {
  final String host;
  final int port;
  final String username;
  final SshAuth auth;

  const TerminalConnectRequest({
    required this.host,
    required this.port,
    required this.username,
    required this.auth,
  });
}

class TerminalSessionController extends StateNotifier<TerminalSessionState> {
  final TerminalSessionManager _manager;

  TerminalSessionController(this._manager) : super(TerminalSessionState.idle());

  Future<void> connect(TerminalConnectRequest request) async {
    state = state.copyWith(
      status: TerminalStatus.connecting,
      error: null,
      host: request.host,
    );
    try {
      final session = await _manager.connect(
        host: request.host,
        port: request.port,
        username: request.username,
        auth: request.auth,
      );
      state = state.copyWith(
        status: TerminalStatus.connected,
        session: session,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        status: TerminalStatus.error,
        error: _mapError(error),
      );
    }
  }

  Future<void> disconnect() async {
    final session = state.session;
    if (session != null) {
      await session.close();
    }
    state = state.copyWith(status: TerminalStatus.disconnected, session: null);
  }

  String _mapError(Object error) {
    return '连接失败：${error.toString()}';
  }
}
