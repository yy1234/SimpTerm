import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/security/credential_vault.dart';

final credentialVaultProvider = Provider<CredentialVault>((ref) {
  return SecureCredentialVault();
});
