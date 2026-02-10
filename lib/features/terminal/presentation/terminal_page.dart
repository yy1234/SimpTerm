import 'package:flutter/material.dart';
import 'package:simptem/core/di/providers.dart';
import 'package:simptem/features/terminal/presentation/keyboard_bar.dart';
import 'package:simptem/l10n/app_localizations.dart';
import 'package:xterm/xterm.dart';

class TerminalPage extends ConsumerWidget {
  const TerminalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connState = ref.watch(connectionsManagerProvider);
    final active = connState.activeConnection;
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    final status = active?.status ?? TerminalConnectionStatus.disconnected;
    final statusText = switch (status) {
      TerminalConnectionStatus.connected => loc.terminalStatusConnected,
      TerminalConnectionStatus.connecting => loc.terminalStatusConnecting,
      TerminalConnectionStatus.error => loc.terminalStatusError,
      TerminalConnectionStatus.disconnected => loc.terminalStatusDisconnected,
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
                    active?.hostLabel ?? loc.terminalTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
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
                child: active == null
                    ? const SizedBox.shrink()
                    : TerminalView(
                        active.terminal,
                        autofocus: true,
                        backgroundOpacity: 0,
                        keyboardType: TextInputType.text,
                        inputAction: TextInputAction.send,
                        textStyle: const TerminalStyle(
                          fontSize: 14,
                          height: 1.0,
                          fontFamily: 'Menlo',
                        ),
                        textScaler: const TextScaler.linear(1.0),
                      ),
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: KeyboardBar(
                onKey: active == null
                    ? null
                    : (key, {ctrl = false, alt = false, shift = false}) {
                        active.terminal.keyInput(
                          key,
                          ctrl: ctrl,
                          alt: alt,
                          shift: shift,
                        );
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
