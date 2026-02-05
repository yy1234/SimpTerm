import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quick_connect_controller.g.dart';

@immutable
class QuickConnectState {
  final String host;
  final String username;
  final String password;
  final int port;
  final bool saveHost;
  final bool isLoading;
  final String? error;

  const QuickConnectState({
    required this.host,
    required this.username,
    required this.password,
    this.port = 22,
    this.saveHost = true,
    this.isLoading = false,
    this.error,
  });

  bool get isValid =>
      host.trim().isNotEmpty &&
      username.trim().isNotEmpty &&
      password.isNotEmpty;

  QuickConnectState copyWith({
    String? host,
    String? username,
    String? password,
    int? port,
    bool? saveHost,
    bool? isLoading,
    String? error,
  }) {
    return QuickConnectState(
      host: host ?? this.host,
      username: username ?? this.username,
      password: password ?? this.password,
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
    return const QuickConnectState(host: '', username: '', password: '');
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
