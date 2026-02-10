import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

class ConnectHostRequest {
  final String host;
  final int port;
  final String username;
  final SshAuth auth;
  final String? label;
  final ConnectSource analyticsSource;
  final ConnectAuthType analyticsAuthType;

  /// 主机级终端外观覆盖；为空时跟随全局设置。
  final String? terminalThemeIdOverride;
  final double? terminalFontSizeOverride;
  final String? terminalCursorStyleOverride;

  const ConnectHostRequest({
    required this.host,
    required this.port,
    required this.username,
    required this.auth,
    required this.analyticsSource,
    required this.analyticsAuthType,
    this.label,
    this.terminalThemeIdOverride,
    this.terminalFontSizeOverride,
    this.terminalCursorStyleOverride,
  });
}

class ConnectHostResult {
  final bool ok;
  final String? errorDetails;

  const ConnectHostResult._({required this.ok, this.errorDetails});

  const ConnectHostResult.success() : this._(ok: true);

  const ConnectHostResult.failure({String? errorDetails})
    : this._(ok: false, errorDetails: errorDetails);
}

/// 统一主机连接用例：负责连接与激活埋点。
class ConnectHostUseCase {
  final Ref _ref;

  const ConnectHostUseCase(this._ref);

  Future<ConnectHostResult> execute({
    required ConnectHostRequest request,
  }) async {
    final manager = _ref.read(connectionsManagerProvider.notifier);

    final ok = await manager.connect(
      host: request.host,
      port: request.port,
      username: request.username,
      auth: request.auth,
      label: request.label,
      terminalThemeIdOverride: request.terminalThemeIdOverride,
      terminalFontSizeOverride: request.terminalFontSizeOverride,
      terminalCursorStyleOverride: request.terminalCursorStyleOverride,
    );

    if (!ok) {
      final connState = _ref.read(connectionsManagerProvider);
      final error = connState.activeConnection?.error;
      return ConnectHostResult.failure(errorDetails: error);
    }

    final metrics = _ref.read(activationMetricsProvider);
    await metrics.recordConnectSuccess(
      source: request.analyticsSource,
      authType: request.analyticsAuthType,
    );

    return const ConnectHostResult.success();
  }
}

final connectHostUseCaseProvider = Provider<ConnectHostUseCase>((ref) {
  return ConnectHostUseCase(ref);
});
