import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/providers.dart';
import 'package:simptem/features/terminal/presentation/keyboard_bar.dart';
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

    final statusText = switch (sessionState.status) {
      TerminalStatus.connected => 'Connected',
      TerminalStatus.connecting => 'Connecting',
      TerminalStatus.error => 'Error',
      TerminalStatus.disconnected => 'Disconnected',
      TerminalStatus.idle => 'Disconnected',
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
                    sessionState.host ?? 'Terminal',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B1220),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Text(statusText),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFF1E293B)),
            Expanded(
              child: Container(
                color: const Color(0xFF020617),
                child: TerminalView(
                  _terminal,
                  autofocus: true,
                  backgroundOpacity: 0,
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFF1E293B)),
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
