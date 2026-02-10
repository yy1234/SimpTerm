// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_connect_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$quickConnectControllerHash() =>
    r'16562a06e6e92658b27be9495ea9fe8bb7ed972f';

/// Quick Connect 的核心控制器。
///
/// 负责三件事：
/// 1) 维护表单状态；
/// 2) 通过连接用例发起 SSH 连接；
/// 3) 连接成功后按需落库凭据。
///
/// Copied from [QuickConnectController].
@ProviderFor(QuickConnectController)
final quickConnectControllerProvider = AutoDisposeNotifierProvider<
    QuickConnectController, QuickConnectState>.internal(
  QuickConnectController.new,
  name: r'quickConnectControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$quickConnectControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$QuickConnectController = AutoDisposeNotifier<QuickConnectState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
