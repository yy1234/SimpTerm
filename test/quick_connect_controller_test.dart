import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';

void main() {
  test('validation fails without host', () {
    final state = QuickConnectState(host: '', username: 'u', password: 'p');
    expect(state.isValid, false);
  });
}
