import 'dart:convert';

class HostCredentialPayload {
  final String authType;
  final String? password;
  final String? privateKey;
  final String? passphrase;

  const HostCredentialPayload({
    required this.authType,
    this.password,
    this.privateKey,
    this.passphrase,
  });

  factory HostCredentialPayload.password(String password) {
    return HostCredentialPayload(authType: 'password', password: password);
  }

  factory HostCredentialPayload.key(String privateKey, {String? passphrase}) {
    return HostCredentialPayload(
      authType: 'key',
      privateKey: privateKey,
      passphrase: passphrase,
    );
  }

  factory HostCredentialPayload.fromJson(Map<String, dynamic> json) {
    return HostCredentialPayload(
      authType: json['authType'] as String? ?? 'password',
      password: json['password'] as String?,
      privateKey: json['privateKey'] as String?,
      passphrase: json['passphrase'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'authType': authType,
      'password': password,
      'privateKey': privateKey,
      'passphrase': passphrase,
    };
  }
}

String credentialId({
  required String host,
  required int port,
  required String username,
  required String authType,
}) {
  return '$host|$port|$username|$authType';
}

String encodeCredentialPayload(HostCredentialPayload payload) {
  return jsonEncode(payload.toJson());
}

HostCredentialPayload decodeCredentialPayload(String raw) {
  return HostCredentialPayload.fromJson(
    jsonDecode(raw) as Map<String, dynamic>,
  );
}
