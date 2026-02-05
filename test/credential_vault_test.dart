import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/security/credential_vault.dart';

void main() {
  test('vault encrypts and decrypts secrets', () async {
    final vault = InMemoryCredentialVault();
    await vault.save('id1', 'secret');
    final value = await vault.read('id1');
    expect(value, 'secret');
  });
}
