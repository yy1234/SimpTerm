import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/terminal/application/connect_host_use_case.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

part 'quick_connect_controller.g.dart';

enum AuthType { password, key }

enum QuickConnectError {
  clipboardEmpty,
  invalidSshCommand,
  readKeyFailed,
  incompleteForm,
  connectFailed,
}

class _Unset {
  const _Unset();
}

const _unset = _Unset();

@immutable
/// Quick Connect 表单状态：包含输入值、加载状态和错误信息。
class QuickConnectState {
  final AuthType authType;
  final String host;
  final String username;
  final String password;
  final String privateKey;
  final String passphrase;
  final int port;
  final bool saveHost;
  final bool isLoading;
  final QuickConnectError? error;
  final String? errorDetails;

  const QuickConnectState({
    required this.authType,
    required this.host,
    required this.username,
    required this.password,
    required this.privateKey,
    required this.passphrase,
    this.port = 22,
    this.saveHost = true,
    this.isLoading = false,
    this.error,
    this.errorDetails,
  });

  bool get isValid {
    final baseValid = host.trim().isNotEmpty && username.trim().isNotEmpty;
    if (!baseValid) return false;
    return switch (authType) {
      AuthType.password => password.isNotEmpty,
      AuthType.key => privateKey.trim().isNotEmpty,
    };
  }

  QuickConnectState copyWith({
    AuthType? authType,
    String? host,
    String? username,
    String? password,
    String? privateKey,
    String? passphrase,
    int? port,
    bool? saveHost,
    bool? isLoading,
    Object? error = _unset,
    Object? errorDetails = _unset,
  }) {
    return QuickConnectState(
      authType: authType ?? this.authType,
      host: host ?? this.host,
      username: username ?? this.username,
      password: password ?? this.password,
      privateKey: privateKey ?? this.privateKey,
      passphrase: passphrase ?? this.passphrase,
      port: port ?? this.port,
      saveHost: saveHost ?? this.saveHost,
      isLoading: isLoading ?? this.isLoading,
      error: error == _unset ? this.error : error as QuickConnectError?,
      errorDetails: errorDetails == _unset
          ? this.errorDetails
          : errorDetails as String?,
    );
  }
}

@riverpod
/// Quick Connect 的核心控制器。
///
/// 负责三件事：
/// 1) 维护表单状态；
/// 2) 通过连接用例发起 SSH 连接；
/// 3) 连接成功后按需落库凭据。
class QuickConnectController extends _$QuickConnectController {
  @override
  QuickConnectState build() {
    return const QuickConnectState(
      authType: AuthType.password,
      host: '',
      username: '',
      password: '',
      privateKey: '',
      passphrase: '',
    );
  }

  void updateAuthType(AuthType value) {
    state = state.copyWith(authType: value, error: null, errorDetails: null);
  }

  void updateHost(String value) {
    state = state.copyWith(host: value, error: null, errorDetails: null);
  }

  void updateUsername(String value) {
    state = state.copyWith(username: value, error: null, errorDetails: null);
  }

  void updatePassword(String value) {
    state = state.copyWith(password: value, error: null, errorDetails: null);
  }

  void updatePrivateKey(String value) {
    state = state.copyWith(privateKey: value, error: null, errorDetails: null);
  }

  void updatePassphrase(String value) {
    state = state.copyWith(passphrase: value, error: null, errorDetails: null);
  }

  void updatePort(int value) {
    state = state.copyWith(port: value, error: null, errorDetails: null);
  }

  void toggleSaveHost(bool value) {
    state = state.copyWith(saveHost: value, error: null, errorDetails: null);
  }

  void setError(QuickConnectError error, {String? details}) {
    state = state.copyWith(
      error: error,
      errorDetails: details,
      isLoading: false,
    );
  }

  Future<bool> connect() async {
    // 第一步：先做最小表单校验，避免无效连接请求进入底层。
    if (!state.isValid) {
      state = state.copyWith(
        error: QuickConnectError.incompleteForm,
        errorDetails: null,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, error: null, errorDetails: null);

    final host = state.host.trim();
    final username = state.username.trim();

    final auth = switch (state.authType) {
      AuthType.password => SshAuth.password(state.password),
      AuthType.key => SshAuth.key(
        privateKey: state.privateKey,
        passphrase: state.passphrase.trim().isEmpty ? null : state.passphrase,
      ),
    };

    final useCase = ref.read(connectHostUseCaseProvider);
    final result = await useCase.execute(
      request: ConnectHostRequest(
        host: host,
        port: state.port,
        username: username,
        auth: auth,
        label: '$username@$host',
        analyticsSource: ConnectSource.quickConnect,
        analyticsAuthType: state.authType == AuthType.password
            ? ConnectAuthType.password
            : ConnectAuthType.key,
      ),
    );

    final ok = result.ok;

    // 按用户选择保存主机与凭据，便于后续一键连接。
    if (ok && state.saveHost) {
      final repo = ref.read(hostRepositoryProvider);
      final vault = ref.read(credentialVaultProvider);
      final authType = state.authType == AuthType.password ? 'password' : 'key';
      final savedHost = Host()
        ..alias = host
        ..hostname = host
        ..port = state.port
        ..username = username
        ..authType = authType
        ..lastUsedAt = DateTime.now();
      await repo.upsert(savedHost);

      final payload = state.authType == AuthType.password
          ? HostCredentialPayload.password(state.password)
          : HostCredentialPayload.key(
              state.privateKey,
              passphrase: state.passphrase.trim().isEmpty
                  ? null
                  : state.passphrase,
            );
      await vault.save(
        credentialId(
          host: savedHost.hostname,
          port: savedHost.port,
          username: savedHost.username,
          authType: savedHost.authType,
        ),
        encodeCredentialPayload(payload),
      );
    }

    // 最后：回写 UI 状态，失败时透传底层错误详情。
    state = state.copyWith(
      isLoading: false,
      error: ok ? null : QuickConnectError.connectFailed,
      errorDetails: ok ? null : result.errorDetails,
    );

    return ok;
  }
}
