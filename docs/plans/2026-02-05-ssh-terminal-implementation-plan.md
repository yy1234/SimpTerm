# SSH + Terminal Integration Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Enable real SSH connections (password + private key with passphrase) from Quick Connect and render sessions in xterm.

**Architecture:** Riverpod controllers orchestrate Quick Connect + terminal session states; CredentialVault encrypts secrets via AES and stores them in secure storage; SshSessionManager wraps dartssh2 and exposes a testable session interface.

**Tech Stack:** Flutter (stable), Riverpod (codegen), dartssh2, xterm, flutter_secure_storage, cryptography, file_picker.

---

### Task 0: App ProviderScope + Dependencies

**Files:**
- Modify: `pubspec.yaml`
- Modify: `lib/app.dart`
- Modify: `test/app_smoke_test.dart`

**Step 1: Write the failing test**
```dart
// test/app_smoke_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/app.dart';

void main() {
  testWidgets('App wraps ProviderScope', (tester) async {
    await tester.pumpWidget(const SimpTermApp());
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/app_smoke_test.dart -v`
Expected: FAIL (ProviderScope not found)

**Step 3: Write minimal implementation**
```dart
// lib/app.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

@override
Widget build(BuildContext context) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.dark(),
      home: const AppShell(),
    ),
  );
}
```

**Step 4: Add dependencies**
Add to `pubspec.yaml`:
```yaml
dartssh2: ^2.9.0
xterm: ^4.0.0
flutter_secure_storage: ^9.2.2
file_picker: ^8.1.2
```
Then run: `flutter pub get`

**Step 5: Run test to verify it passes**
Run: `flutter test test/app_smoke_test.dart -v`
Expected: PASS

**Step 6: Commit**
```bash
git add pubspec.yaml lib/app.dart test/app_smoke_test.dart pubspec.lock
git commit -m "feat: add providerscope and ssh deps"
```

---

### Task 1: Quick Connect Auth Fields + Validation

**Files:**
- Modify: `lib/features/hosts/application/quick_connect_controller.dart`
- Modify: `test/quick_connect_controller_test.dart`

**Step 1: Write failing tests**
```dart
// test/quick_connect_controller_test.dart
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
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/quick_connect_controller_test.dart -v`
Expected: FAIL (AuthType/privateKey fields missing)

**Step 3: Implement minimal changes**
- Add `enum AuthType { password, key }`
- Extend `QuickConnectState` with `authType`, `privateKey`, `passphrase`
- Update `isValid` to require password or key depending on auth type
- Add update methods for new fields

**Step 4: Run test to verify it passes**
Run: `flutter test test/quick_connect_controller_test.dart -v`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/features/hosts/application/quick_connect_controller.dart test/quick_connect_controller_test.dart
git commit -m "feat: add quick connect auth fields"
```

---

### Task 2: Credential Vault (AES + Secure Storage)

**Files:**
- Create: `lib/core/security/credential_vault.dart`
- Modify: `lib/core/security/crypto.dart`
- Create: `test/credential_vault_test.dart`

**Step 1: Write failing test**
```dart
// test/credential_vault_test.dart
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
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/credential_vault_test.dart -v`
Expected: FAIL (vault missing)

**Step 3: Implement minimal code**
- Add `CredentialVault` interface with `save/read/delete`.
- Add `InMemoryCredentialVault` for tests.
- Update `CryptoService` to support encrypt/decrypt string payloads + serialization.
- Add `SecureCredentialVault` that uses `FlutterSecureStorage` (not used in tests).

**Step 4: Run test to verify it passes**
Run: `flutter test test/credential_vault_test.dart -v`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/core/security/credential_vault.dart lib/core/security/crypto.dart test/credential_vault_test.dart
git commit -m "feat: add credential vault"
```

---

### Task 3: SSH Session Manager (Password + Key)

**Files:**
- Modify: `lib/features/terminal/data/ssh_session_manager.dart`
- Create: `lib/features/terminal/data/ssh_session_models.dart`
- Create: `test/ssh_session_manager_test.dart`

**Step 1: Write failing test**
```dart
// test/ssh_session_manager_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';

void main() {
  test('connect uses provided connector', () async {
    final manager = SshSessionManager(connector: FakeSshConnector());
    final result = await manager.connect(host: '1.2.3.4', port: 22, username: 'u', auth: const SshAuth.password('p'));
    expect(result.isConnected, true);
  });
}
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/ssh_session_manager_test.dart -v`
Expected: FAIL (connector/auth types missing)

**Step 3: Implement minimal code**
- Add `SshAuth` sealed class (password/key).
- Add `SshSessionHandle` with input/output streams.
- Make `SshSessionManager` accept a connector function for testability.
- Implement real connector using `dartssh2`.

**Step 4: Run test to verify it passes**
Run: `flutter test test/ssh_session_manager_test.dart -v`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/features/terminal/data/ssh_session_manager.dart lib/features/terminal/data/ssh_session_models.dart test/ssh_session_manager_test.dart
git commit -m "feat: add ssh session manager"
```

---

### Task 4: Terminal Session Controller (State Machine)

**Files:**
- Create: `lib/features/terminal/application/terminal_session_controller.dart`
- Modify: `lib/core/di/providers.dart`
- Create: `test/terminal_session_controller_test.dart`

**Step 1: Write failing test**
```dart
// test/terminal_session_controller_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/application/terminal_session_controller.dart';

void main() {
  test('connect transitions to connected', () async {
    final controller = TerminalSessionController(FakeSessionManager());
    await controller.connect(FakeConnectRequest());
    expect(controller.state.status, TerminalStatus.connected);
  });
}
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/terminal_session_controller_test.dart -v`
Expected: FAIL (controller missing)

**Step 3: Implement minimal code**
- Add `TerminalSessionState` with status + error + terminal reference.
- Add `TerminalSessionController` Riverpod notifier.
- Map errors to user-friendly message.

**Step 4: Run test to verify it passes**
Run: `flutter test test/terminal_session_controller_test.dart -v`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/features/terminal/application/terminal_session_controller.dart lib/core/di/providers.dart test/terminal_session_controller_test.dart
git commit -m "feat: add terminal session controller"
```

---

### Task 5: Terminal Page UI (xterm + status)

**Files:**
- Modify: `lib/features/terminal/presentation/terminal_page.dart`
- Modify: `test/terminal_page_test.dart`

**Step 1: Write failing test**
```dart
// test/terminal_page_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

void main() {
  testWidgets('terminal page shows status', (tester) async {
    await tester.pumpWidget(const TerminalPage());
    expect(find.textContaining('Disconnected'), findsOneWidget);
  });
}
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/terminal_page_test.dart -v`
Expected: FAIL (status not shown)

**Step 3: Implement minimal UI**
- Use `TerminalView` from xterm.
- Show status chip + host.
- Include `KeyboardBar` at bottom.

**Step 4: Run test to verify it passes**
Run: `flutter test test/terminal_page_test.dart -v`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/features/terminal/presentation/terminal_page.dart test/terminal_page_test.dart
git commit -m "feat: add terminal UI"
```

---

### Task 6: Quick Connect Sheet Wiring (Auth Toggle + Key Import)

**Files:**
- Modify: `lib/features/hosts/presentation/quick_connect_sheet.dart`
- Modify: `test/quick_connect_sheet_test.dart`

**Step 1: Write failing test**
```dart
// test/quick_connect_sheet_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';

void main() {
  testWidgets('key auth shows passphrase field', (tester) async {
    await tester.pumpWidget(const QuickConnectSheet());
    expect(find.text('Passphrase'), findsOneWidget);
  });
}
```

**Step 2: Run test to verify it fails**
Run: `flutter test test/quick_connect_sheet_test.dart -v`
Expected: FAIL (no key auth UI)

**Step 3: Implement minimal UI wiring**
- Convert to `ConsumerStatefulWidget`.
- Add auth toggle (Password / Key).
- For key: textarea + import button + passphrase input.
- Hook Connect button to `TerminalSessionController.connect`.
- On success: `Navigator.push` to `TerminalPage`.

**Step 4: Run test to verify it passes**
Run: `flutter test test/quick_connect_sheet_test.dart -v`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/features/hosts/presentation/quick_connect_sheet.dart test/quick_connect_sheet_test.dart
git commit -m "feat: wire quick connect auth"
```

---

### Task 7: End-to-End Manual Verification (Simulator)

**Files:** None

**Step 1: Run app**
Run: `flutter run`

**Step 2: Manual checklist**
- Quick Connect -> password connect works
- Quick Connect -> key connect works (paste + file import)
- Terminal shows output and accepts input
- Disconnect shows status + reconnect

**Step 3: Record results**
Note any errors and fix with TDD loop if needed.

---

## Notes
- All commands should use:
  - `PUB_CACHE=/Users/yangyang/.pub-cache-codex`
  - `PUB_HOSTED_URL=https://pub.dev`
  - `FLUTTER_STORAGE_BASE_URL=https://storage.googleapis.com`
