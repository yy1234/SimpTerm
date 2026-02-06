import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart';

typedef KeyboardBarKeyHandler = void Function(
  TerminalKey key, {
  bool ctrl,
  bool alt,
});

class KeyboardBar extends StatefulWidget {
  final KeyboardBarKeyHandler? onKey;

  const KeyboardBar({super.key, this.onKey});

  @override
  State<KeyboardBar> createState() => _KeyboardBarState();
}

class _KeyboardBarState extends State<KeyboardBar> {
  bool _ctrl = false;
  bool _alt = false;

  void _sendKey(TerminalKey key) {
    HapticFeedback.lightImpact();
    widget.onKey?.call(key, ctrl: _ctrl, alt: _alt);
    if (_ctrl || _alt) {
      setState(() {
        _ctrl = false;
        _alt = false;
      });
    }
  }

  Widget _key(String label, TerminalKey key, {TerminalKey? longPressKey}) {
    return GestureDetector(
      onTap: () => _sendKey(key),
      onLongPress: longPressKey != null ? () => _sendKey(longPressKey) : null,
      child: _KeyCap(label: label),
    );
  }

  Widget _toggle(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: _KeyCap(label: label, active: active),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _key('Esc', TerminalKey.escape),
          _key('Tab', TerminalKey.tab),
          _toggle('Ctrl', _ctrl, () => setState(() => _ctrl = !_ctrl)),
          _toggle('Alt', _alt, () => setState(() => _alt = !_alt)),
          _key('←', TerminalKey.arrowLeft, longPressKey: TerminalKey.pageUp),
          _key('↑', TerminalKey.arrowUp, longPressKey: TerminalKey.pageUp),
          _key('↓', TerminalKey.arrowDown, longPressKey: TerminalKey.pageDown),
          _key('→', TerminalKey.arrowRight, longPressKey: TerminalKey.pageDown),
        ],
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  final String label;
  final bool active;

  const _KeyCap({required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = active ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceVariant;
    final border = active ? theme.colorScheme.primary : theme.colorScheme.outline;
    final textColor = active ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontSize: 12),
      ),
    );
  }
}
