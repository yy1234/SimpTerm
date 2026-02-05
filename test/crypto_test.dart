import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/security/crypto.dart';

void main() {
  test('encrypt/decrypt roundtrip', () async {
    final c = CryptoService();
    final key = await c.ensureKey();
    final enc = await c.encrypt(key, 'secret');
    final dec = await c.decrypt(key, enc);
    expect(dec, 'secret');
  });
}
