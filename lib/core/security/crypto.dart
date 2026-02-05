import 'package:cryptography/cryptography.dart';

class CryptoService {
  final _algo = AesGcm.with256bits();

  Future<SecretKey> ensureKey() async {
    final key = await _algo.newSecretKey();
    return key;
  }

  Future<SecretBox> encrypt(SecretKey key, String plain) async {
    final nonce = _algo.newNonce();
    return _algo.encrypt(plain.codeUnits, secretKey: key, nonce: nonce);
  }

  Future<String> decrypt(SecretKey key, SecretBox box) async {
    final bytes = await _algo.decrypt(box, secretKey: key);
    return String.fromCharCodes(bytes);
  }
}
