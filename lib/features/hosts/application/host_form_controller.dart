import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

part 'host_form_controller.g.dart';

@immutable
class HostFormState {
  final String alias;
  final String hostname;
  final String username;
  final int port;
  final String authType;
  final int? groupId;
  final List<int> tagIds;
  final bool isLoading;
  final String? error;

  const HostFormState({
    required this.alias,
    required this.hostname,
    required this.username,
    required this.port,
    required this.authType,
    required this.groupId,
    required this.tagIds,
    this.isLoading = false,
    this.error,
  });

  bool get isValid => hostname.trim().isNotEmpty && username.trim().isNotEmpty;

  HostFormState copyWith({
    String? alias,
    String? hostname,
    String? username,
    int? port,
    String? authType,
    int? groupId,
    List<int>? tagIds,
    bool? isLoading,
    String? error,
  }) {
    return HostFormState(
      alias: alias ?? this.alias,
      hostname: hostname ?? this.hostname,
      username: username ?? this.username,
      port: port ?? this.port,
      authType: authType ?? this.authType,
      groupId: groupId ?? this.groupId,
      tagIds: tagIds ?? this.tagIds,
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
    );
  }
}

@riverpod
class HostFormController extends _$HostFormController {
  @override
  HostFormState build({Host? initial}) {
    return HostFormState.fromHost(initial);
  }

  void updateHost(String value) => state = state.copyWith(hostname: value, error: null);

  void updateUsername(String value) =>
      state = state.copyWith(username: value, error: null);

  void updateAlias(String value) => state = state.copyWith(alias: value, error: null);

  void updatePort(int value) => state = state.copyWith(port: value, error: null);

  void updateAuthType(String value) =>
      state = state.copyWith(authType: value, error: null);

  void updateGroup(int? value) => state = state.copyWith(groupId: value, error: null);

  void updateTags(List<int> value) => state = state.copyWith(tagIds: value, error: null);

  Future<bool> save() async {
    if (!state.isValid) {
      state = state.copyWith(error: '请填写 Host 与 Username');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final repo = ref.read(hostRepositoryProvider);
    final host = Host()
      ..alias = state.alias.trim().isEmpty ? state.hostname.trim() : state.alias.trim()
      ..hostname = state.hostname.trim()
      ..username = state.username.trim()
      ..port = state.port
      ..authType = state.authType
      ..groupId = state.groupId
      ..tagIds = List<int>.from(state.tagIds)
      ..lastUsedAt = DateTime.now();

    await repo.upsert(host);

    state = state.copyWith(isLoading: false, error: null);
    return true;
  }
}
