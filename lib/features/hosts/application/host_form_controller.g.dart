// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'host_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$hostFormControllerHash() =>
    r'0c9d31e38635d5a94ecfc6c5992b6776af82b7f9';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$HostFormController
    extends BuildlessAutoDisposeNotifier<HostFormState> {
  late final Host? initial;

  HostFormState build({
    Host? initial,
  });
}

/// See also [HostFormController].
@ProviderFor(HostFormController)
const hostFormControllerProvider = HostFormControllerFamily();

/// See also [HostFormController].
class HostFormControllerFamily extends Family<HostFormState> {
  /// See also [HostFormController].
  const HostFormControllerFamily();

  /// See also [HostFormController].
  HostFormControllerProvider call({
    Host? initial,
  }) {
    return HostFormControllerProvider(
      initial: initial,
    );
  }

  @override
  HostFormControllerProvider getProviderOverride(
    covariant HostFormControllerProvider provider,
  ) {
    return call(
      initial: provider.initial,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'hostFormControllerProvider';
}

/// See also [HostFormController].
class HostFormControllerProvider
    extends AutoDisposeNotifierProviderImpl<HostFormController, HostFormState> {
  /// See also [HostFormController].
  HostFormControllerProvider({
    Host? initial,
  }) : this._internal(
          () => HostFormController()..initial = initial,
          from: hostFormControllerProvider,
          name: r'hostFormControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$hostFormControllerHash,
          dependencies: HostFormControllerFamily._dependencies,
          allTransitiveDependencies:
              HostFormControllerFamily._allTransitiveDependencies,
          initial: initial,
        );

  HostFormControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.initial,
  }) : super.internal();

  final Host? initial;

  @override
  HostFormState runNotifierBuild(
    covariant HostFormController notifier,
  ) {
    return notifier.build(
      initial: initial,
    );
  }

  @override
  Override overrideWith(HostFormController Function() create) {
    return ProviderOverride(
      origin: this,
      override: HostFormControllerProvider._internal(
        () => create()..initial = initial,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        initial: initial,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<HostFormController, HostFormState>
      createElement() {
    return _HostFormControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HostFormControllerProvider && other.initial == initial;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, initial.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin HostFormControllerRef on AutoDisposeNotifierProviderRef<HostFormState> {
  /// The parameter `initial` of this provider.
  Host? get initial;
}

class _HostFormControllerProviderElement
    extends AutoDisposeNotifierProviderElement<HostFormController,
        HostFormState> with HostFormControllerRef {
  _HostFormControllerProviderElement(super.provider);

  @override
  Host? get initial => (origin as HostFormControllerProvider).initial;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
