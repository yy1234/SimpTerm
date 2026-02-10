import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

part 'host_form_controller.g.dart';

class _Unset {
  const _Unset();
}

const _unset = _Unset();

@immutable
class HostFormState {
  final String alias;
  final String hostname;
  final String username;
  final int port;
  final String authType;
  final String password;
  final String privateKey;
  final String passphrase;
  final int? groupId;
  final List<int> tagIds;

  /// 主机级终端外观覆盖（为空时跟随全局设置）。
  final String? terminalThemeIdOverride;
  final double? terminalFontSizeOverride;
  final String? terminalCursorStyleOverride;

  final bool isLoading;
  final String? error;

  const HostFormState({
    required this.alias,
    required this.hostname,
    required this.username,
    required this.port,
    required this.authType,
    this.password = '',
    this.privateKey = '',
    this.passphrase = '',
    required this.groupId,
    required this.tagIds,
    this.terminalThemeIdOverride,
    this.terminalFontSizeOverride,
    this.terminalCursorStyleOverride,
    this.isLoading = false,
    this.error,
  });

  bool get isValid {
    if (hostname.trim().isEmpty || username.trim().isEmpty) return false;
    if (authType == 'password') return password.isNotEmpty;
    if (authType == 'key') return privateKey.trim().isNotEmpty;
    return true;
  }

  HostFormState copyWith({
    String? alias,
    String? hostname,
    String? username,
    int? port,
    String? authType,
    String? password,
    String? privateKey,
    String? passphrase,
    Object? groupId = _unset,
    List<int>? tagIds,
    Object? terminalThemeIdOverride = _unset,
    Object? terminalFontSizeOverride = _unset,
    Object? terminalCursorStyleOverride = _unset,
    bool? isLoading,
    String? error,
  }) {
    return HostFormState(
      alias: alias ?? this.alias,
      hostname: hostname ?? this.hostname,
      username: username ?? this.username,
      port: port ?? this.port,
      authType: authType ?? this.authType,
      password: password ?? this.password,
      privateKey: privateKey ?? this.privateKey,
      passphrase: passphrase ?? this.passphrase,
      groupId: groupId == _unset ? this.groupId : groupId as int?,
      tagIds: tagIds ?? this.tagIds,
      terminalThemeIdOverride: terminalThemeIdOverride == _unset
          ? this.terminalThemeIdOverride
          : terminalThemeIdOverride as String?,
      terminalFontSizeOverride: terminalFontSizeOverride == _unset
          ? this.terminalFontSizeOverride
          : terminalFontSizeOverride as double?,
      terminalCursorStyleOverride: terminalCursorStyleOverride == _unset
          ? this.terminalCursorStyleOverride
          : terminalCursorStyleOverride as String?,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  factory HostFormState.fromHost(Host? host) {
    return HostFormState(
      alias: host?.alias ?? '',
      hostname: host?.hostname ?? '',
      username: host?.username ?? '',
      port: host?.port ?? 22,
      authType: host?.authType ?? 'password',
      groupId: host?.groupId,
      tagIds: List<int>.from(host?.tagIds ?? const []),
      terminalThemeIdOverride: host?.terminalThemeIdOverride,
      terminalFontSizeOverride: host?.terminalFontSizeOverride,
      terminalCursorStyleOverride: host?.terminalCursorStyleOverride,
    );
  }
}

@riverpod
class HostFormController extends _$HostFormController {
  @override
  HostFormState build({Host? initial}) {
    return HostFormState.fromHost(initial);
  }

  void updateHost(String value) =>
      state = state.copyWith(hostname: value, error: null);

  void updateUsername(String value) =>
      state = state.copyWith(username: value, error: null);

  void updateAlias(String value) =>
      state = state.copyWith(alias: value, error: null);

  void updatePort(int value) =>
      state = state.copyWith(port: value, error: null);

  void updateAuthType(String value) =>
      state = state.copyWith(authType: value, error: null);

  void updatePassword(String value) =>
      state = state.copyWith(password: value, error: null);

  void updatePrivateKey(String value) =>
      state = state.copyWith(privateKey: value, error: null);

  void updatePassphrase(String value) =>
      state = state.copyWith(passphrase: value, error: null);

  void updateGroup(int? value) =>
      state = state.copyWith(groupId: value, error: null);

  void updateTags(List<int> value) =>
      state = state.copyWith(tagIds: value, error: null);

  void updateTerminalThemeIdOverride(String? value) {
    state = state.copyWith(terminalThemeIdOverride: value, error: null);
  }

  void updateTerminalFontSizeOverride(double? value) {
    state = state.copyWith(terminalFontSizeOverride: value, error: null);
  }

  void updateTerminalCursorStyleOverride(String? value) {
    state = state.copyWith(terminalCursorStyleOverride: value, error: null);
  }

  Future<bool> save() async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Please fill in all required fields');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final repo = ref.read(hostRepositoryProvider);
    final vault = ref.read(credentialVaultProvider);

    final host = Host()
      ..alias = state.alias.trim().isEmpty
          ? state.hostname.trim()
          : state.alias.trim()
      ..hostname = state.hostname.trim()
      ..username = state.username.trim()
      ..port = state.port
      ..authType = state.authType
      ..groupId = state.groupId
      ..tagIds = List<int>.from(state.tagIds)
      ..terminalThemeIdOverride = state.terminalThemeIdOverride
      ..terminalFontSizeOverride = state.terminalFontSizeOverride
      ..terminalCursorStyleOverride = state.terminalCursorStyleOverride
      ..lastUsedAt = DateTime.now();

    await repo.upsert(host);

    // Save credentials to vault.
    final payload = state.authType == 'password'
        ? HostCredentialPayload.password(state.password)
        : HostCredentialPayload.key(
            state.privateKey,
            passphrase: state.passphrase.trim().isEmpty
                ? null
                : state.passphrase,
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

    state = state.copyWith(isLoading: false, error: null);
    return true;
  }
}
