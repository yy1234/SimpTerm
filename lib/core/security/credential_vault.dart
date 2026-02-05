import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:simptem/core/security/crypto.dart';

abstract class CredentialVault {
  Future<void> save(String id, String secret);
  Future<String?> read(String id);
  Future<void> delete(String id);
}

class InMemoryCredentialVault implements CredentialVault {
  final CryptoService _crypto;
  late final Future<SecretKey> _key;
  final Map<String, String> _store = {};

  InMemoryCredentialVault({CryptoService? crypto}) : _crypto = crypto ?? CryptoService() {
    _key = _crypto.ensureKey();
  }

  @override
  Future<void> save(String id, String secret) async {
    final key = await _key;
    final payload = await _crypto.encryptToString(key, secret);
    _store[id] = payload;
  }

  @override
  Future<String?> read(String id) async {
    final payload = _store[id];
    if (payload == null) return null;
    final key = await _key;
    return _crypto.decryptFromString(key, payload);
  }

  @override
  Future<void> delete(String id) async {
    _store.remove(id);
  }
}

class SecureCredentialVault implements CredentialVault {
  final FlutterSecureStorage _storage;
  final CryptoService _crypto;
  final String _keyStorageKey;

  SecureCredentialVault({
    FlutterSecureStorage? storage,
    CryptoService? crypto,
    String keyStorageKey = 'simptem.aes.key',
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _crypto = crypto ?? CryptoService(),
        _keyStorageKey = keyStorageKey;

  @override
  Future<void> save(String id, String secret) async {
    final key = await _loadKey();
    final payload = await _crypto.encryptToString(key, secret);
    await _storage.write(key: _entryKey(id), value: payload);
  }

  @override
  Future<String?> read(String id) async {
    final payload = await _storage.read(key: _entryKey(id));
    if (payload == null) return null;
    final key = await _loadKey();
    return _crypto.decryptFromString(key, payload);
  }

  @override
  Future<void> delete(String id) async {
    await _storage.delete(key: _entryKey(id));
  }

  String _entryKey(String id) => 'credential.$id';

  Future<SecretKey> _loadKey() async {
    final encoded = await _storage.read(key: _keyStorageKey);
    if (encoded != null) {
      return _crypto.importKey(encoded);
    }
    final key = await _crypto.ensureKey();
    final export = await _crypto.exportKey(key);
    await _storage.write(key: _keyStorageKey, value: export);
    return key;
  }
}
