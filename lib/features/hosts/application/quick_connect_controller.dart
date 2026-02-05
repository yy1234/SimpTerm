import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/terminal/application/terminal_session_controller.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';

part 'quick_connect_controller.g.dart';

enum AuthType { password, key }

@immutable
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
  final String? error;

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
    String? error,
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
      error: error,
    );
  }
}

@riverpod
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
    state = state.copyWith(authType: value, error: null);
  }

  void updateHost(String value) {
    state = state.copyWith(host: value, error: null);
  }

  void updateUsername(String value) {
    state = state.copyWith(username: value, error: null);
  }

  void updatePassword(String value) {
    state = state.copyWith(password: value, error: null);
  }

  void updatePrivateKey(String value) {
    state = state.copyWith(privateKey: value, error: null);
  }

  void updatePassphrase(String value) {
    state = state.copyWith(passphrase: value, error: null);
  }

  void updatePort(int value) {
    state = state.copyWith(port: value, error: null);
  }

  void toggleSaveHost(bool value) {
    state = state.copyWith(saveHost: value, error: null);
  }

  void setError(String message) {
    state = state.copyWith(error: message, isLoading: false);
  }

  Future<bool> connect() async {
    if (!state.isValid) {
      state = state.copyWith(error: '请填写完整连接信息');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final auth = switch (state.authType) {
      AuthType.password => SshAuth.password(state.password),
      AuthType.key => SshAuth.key(
          privateKey: state.privateKey,
          passphrase: state.passphrase.trim().isEmpty ? null : state.passphrase,
        ),
    };

    final controller = ref.read(terminalSessionControllerProvider.notifier);
    await controller.connect(
      TerminalConnectRequest(
        host: state.host.trim(),
        port: state.port,
        username: state.username.trim(),
        auth: auth,
      ),
    );

    final terminalState = ref.read(terminalSessionControllerProvider);
    final ok = terminalState.status == TerminalStatus.connected;

    if (ok && state.saveHost) {
      final repo = ref.read(hostRepositoryProvider);
      final vault = ref.read(credentialVaultProvider);
      final authType = state.authType == AuthType.password ? 'password' : 'key';
      final host = Host()
        ..alias = state.host.trim()
        ..hostname = state.host.trim()
        ..port = state.port
        ..username = state.username.trim()
        ..authType = authType
        ..lastUsedAt = DateTime.now();
      await repo.upsert(host);

      final payload = state.authType == AuthType.password
          ? HostCredentialPayload.password(state.password)
          : HostCredentialPayload.key(
              state.privateKey,
              passphrase: state.passphrase.trim().isEmpty ? null : state.passphrase,
            );
      await vault.save(
        credentialId(
          host: host.hostname,
          port: host.port,
          username: host.username,
          authType: host.authType,
        ),
        encodeCredentialPayload(payload),
      );
    }

    state = state.copyWith(
      isLoading: false,
      error: ok ? null : (terminalState.error ?? '连接失败'),
    );

    return ok;
  }
}
