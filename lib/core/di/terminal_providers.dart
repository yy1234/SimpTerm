import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';

/// 底层 SSH 会话管理器 Provider。
///
/// 说明：连接类 Provider 都依赖它，便于测试时统一 override。
final sshSessionManagerProvider = Provider<TerminalSessionManager>((ref) {
  return SshSessionManager();
});

/// 多会话连接管理器（当前唯一主链路）。
final connectionsManagerProvider =
    StateNotifierProvider<ConnectionsManager, ConnectionsState>((ref) {
      final manager = ref.read(sshSessionManagerProvider);

      (int, int) reconnectPolicy;
      try {
        reconnectPolicy = ref.watch(
          appSettingsProvider.select(
            (s) => (
              s.terminalReconnectMaxAttempts,
              s.terminalReconnectBaseDelaySeconds,
            ),
          ),
        );
      } on UnimplementedError {
        reconnectPolicy = (
          ConnectionsManager.defaultAutoReconnectMaxAttempts,
          ConnectionsManager.defaultAutoReconnectBaseDelay.inSeconds,
        );
      }

      return ConnectionsManager(
        manager,
        autoReconnectMaxAttempts: reconnectPolicy.$1,
        autoReconnectBaseDelay: Duration(seconds: reconnectPolicy.$2),
      );
    });
