import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';

void main() {
  test('connect returns false when form is invalid', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(quickConnectControllerProvider.notifier);
    final ok = await controller.connect();

    expect(ok, isFalse);
    final state = container.read(quickConnectControllerProvider);
    expect(state.error, isNotNull);
  });
}
