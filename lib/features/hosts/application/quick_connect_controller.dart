import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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

  Future<void> connect() async {
    state = state.copyWith(isLoading: true, error: null);
    state = state.copyWith(isLoading: false);
  }
}
