import 'dart:convert';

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

  Future<String> encryptToString(SecretKey key, String plain) async {
    final box = await encrypt(key, plain);
    return _encodeBox(box);
  }

  Future<String> decryptFromString(SecretKey key, String encoded) async {
    final box = _decodeBox(encoded);
    return decrypt(key, box);
  }

  Future<String> exportKey(SecretKey key) async {
    final bytes = await key.extractBytes();
    return base64UrlEncode(bytes);
  }

  SecretKey importKey(String encoded) {
    return SecretKey(base64Url.decode(encoded));
  }

  String _encodeBox(SecretBox box) {
    final parts = [
      base64UrlEncode(box.cipherText),
      base64UrlEncode(box.nonce),
      base64UrlEncode(box.mac.bytes),
    ];
    return parts.join('.');
  }

  SecretBox _decodeBox(String encoded) {
    final parts = encoded.split('.');
    if (parts.length != 3) {
      throw const FormatException('Invalid secret box');
    }
    return SecretBox(
      base64Url.decode(parts[0]),
      nonce: base64Url.decode(parts[1]),
      mac: Mac(base64Url.decode(parts[2])),
    );
  }
}
