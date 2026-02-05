# SSH + Terminal Design (Password + Private Key)

## Goal
Enable real SSH connections from Quick Connect using password or private key (paste/file) with optional passphrase, and render the session in an xterm-based terminal with clear connection states and safe credential handling.

## Decisions
- Auth methods: password + private key.
- Private key input: paste text and file import.
- Passphrase supported for encrypted keys.
- Secrets stored only via AES-encrypted payloads in secure storage; Isar stores non-sensitive host metadata + credential reference ID.
- Connection states: idle -> connecting -> connected -> error -> disconnected.
- Best-effort keepalive + limited retries; preserve terminal history in memory only.

## Architecture
- UI -> Riverpod (QuickConnectController, TerminalSessionController) -> SshSessionManager -> dartssh2.
- CredentialVault handles AES encryption/decryption; keys stored in platform secure storage.
- xterm Terminal widget binds to SSH shell stream (stdin/stdout).

## UX Flow
1. User opens Quick Connect sheet and selects auth type.
2. For password: enter host/user/password.
3. For key: paste key or import file; if encrypted, prompt passphrase.
4. Tap Connect: show loading, disable button.
5. On success: auto-navigate to Terminal page, show status chip + host.
6. On failure: show inline error; keep form inputs.

## Error Handling
- Normalize SSH errors into user-friendly messages (auth failed, timeout, host unreachable).
- On disconnect: show banner + "Reconnect" action.
- Retry policy: up to 3 attempts with backoff (1s/2s/4s).

## Testing
- Unit tests: state machine, validation, error mapping.
- Widget tests: auth toggle, passphrase field visibility, error banner, loading state.
- No live SSH in tests; use fakes/mocks for session manager.
