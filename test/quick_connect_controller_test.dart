import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';

void main() {
  test('password auth requires host/user/password', () {
    final state = QuickConnectState(
      authType: AuthType.password,
      host: '1.2.3.4',
      username: 'u',
      password: 'p',
      privateKey: '',
      passphrase: '',
    );
    expect(state.isValid, true);
  });

  test('key auth requires host/user/privateKey', () {
    final state = QuickConnectState(
      authType: AuthType.key,
      host: '1.2.3.4',
      username: 'u',
      password: '',
      privateKey: '',
      passphrase: '',
    );
    expect(state.isValid, false);
  });
}
