import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/providers.dart';
import 'package:simptem/features/terminal/presentation/keyboard_bar.dart';
import 'package:simptem/l10n/app_localizations.dart';
import 'package:xterm/xterm.dart';

class TerminalPage extends ConsumerStatefulWidget {
  const TerminalPage({super.key});

  @override
  ConsumerState<TerminalPage> createState() => _TerminalPageState();
}

class _TerminalPageState extends ConsumerState<TerminalPage> {
  late final Terminal _terminal = Terminal(maxLines: 10000);
  StreamSubscription<Uint8List>? _stdoutSub;
  StreamSubscription<Uint8List>? _stderrSub;
  Object? _boundSession;

  @override
  void dispose() {
    _stdoutSub?.cancel();
    _stderrSub?.cancel();
    super.dispose();
  }

  void _bindSession(TerminalSessionState state) {
    final session = state.session;
    if (session == null || identical(_boundSession, session)) {
      return;
    }
    _boundSession = session;
    _stdoutSub?.cancel();
    _stderrSub?.cancel();

    _terminal.onOutput = (data) {
      session.stdin.add(Uint8List.fromList(utf8.encode(data)));
    };

    _stdoutSub = session.stdout.listen((data) {
      _terminal.write(utf8.decode(data));
    });
    _stderrSub = session.stderr.listen((data) {
      _terminal.write(utf8.decode(data));
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(terminalSessionControllerProvider);
    _bindSession(sessionState);
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    final statusText = switch (sessionState.status) {
      TerminalStatus.connected => loc.terminalStatusConnected,
      TerminalStatus.connecting => loc.terminalStatusConnecting,
      TerminalStatus.error => loc.terminalStatusError,
      TerminalStatus.disconnected => loc.terminalStatusDisconnected,
      TerminalStatus.idle => loc.terminalStatusDisconnected,
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Text(
                    sessionState.host ?? loc.terminalTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: theme.colorScheme.outline),
                    ),
                    child: Text(statusText),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outline),
            Expanded(
              child: Container(
                color: theme.colorScheme.surface,
                child: TerminalView(
                  _terminal,
                  autofocus: true,
                  backgroundOpacity: 0,
                ),
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: KeyboardBar(
                onKey: (key, {ctrl = false, alt = false}) {
                  _terminal.keyInput(key, ctrl: ctrl, alt: alt);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
