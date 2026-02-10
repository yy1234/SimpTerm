import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:xterm/xterm.dart';

typedef KeyboardBarKeyHandler =
    void Function(TerminalKey key, {bool ctrl, bool alt, bool shift});

enum KeyboardBarVariant { compact, grid }

class KeyboardBar extends StatefulWidget {
  final KeyboardBarKeyHandler? onKey;

  /// If provided, focus will be returned to this node after each key press
  /// so the system keyboard keeps sending input to the terminal.
  final FocusNode? terminalFocusNode;

  final KeyboardBarVariant variant;

  const KeyboardBar({
    super.key,
    this.onKey,
    this.terminalFocusNode,
    this.variant = KeyboardBarVariant.compact,
  });

  @override
  State<KeyboardBar> createState() => _KeyboardBarState();
}

class _KeyboardBarState extends State<KeyboardBar> {
  bool _ctrl = false;
  bool _alt = false;
  bool _shift = false;

  void _sendKey(TerminalKey key) {
    _emitKey(key, ctrl: _ctrl, alt: _alt, shift: _shift);
  }

  void _sendDirectKey(
    TerminalKey key, {
    bool ctrl = false,
    bool alt = false,
    bool shift = false,
  }) {
    _emitKey(key, ctrl: ctrl, alt: alt, shift: shift);
  }

  void _emitKey(
    TerminalKey key, {
    bool ctrl = false,
    bool alt = false,
    bool shift = false,
  }) {
    HapticFeedback.lightImpact();
    widget.onKey?.call(key, ctrl: ctrl, alt: alt, shift: shift);
    if (_ctrl || _alt || _shift) {
      setState(() {
        _ctrl = false;
        _alt = false;
        _shift = false;
      });
    }
    widget.terminalFocusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.variant) {
      KeyboardBarVariant.compact => _buildCompact(context),
      KeyboardBarVariant.grid => _buildGrid(context),
    };
  }

  Widget _buildCompact(BuildContext context) {
    final sendLabel = Localizations.localeOf(context).languageCode == 'zh'
        ? '发送'
        : 'Send';

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _KeyButton(label: 'Esc', onTap: () => _sendKey(TerminalKey.escape)),
            _KeyButton(label: 'Tab', onTap: () => _sendKey(TerminalKey.tab)),
            // 显式提供 Enter，避免 iOS 输入法动作键（如“输出/发送”）
            // 在特定场景下未触发回车提交。
            _KeyButton(
              label: sendLabel,
              onTap: () => _sendKey(TerminalKey.enter),
            ),
            _ToggleKey(
              label: 'Ctrl',
              active: _ctrl,
              onTap: () => setState(() => _ctrl = !_ctrl),
            ),
            _ToggleKey(
              label: 'Alt',
              active: _alt,
              onTap: () => setState(() => _alt = !_alt),
            ),
            _ToggleKey(
              label: 'Shift',
              active: _shift,
              onTap: () => setState(() => _shift = !_shift),
            ),
            const _Separator(),
            _KeyButton(
              label: '←',
              onTap: () => _sendKey(TerminalKey.arrowLeft),
              onLongPress: () => _sendKey(TerminalKey.home),
            ),
            _KeyButton(
              label: '↑',
              onTap: () => _sendKey(TerminalKey.arrowUp),
              onLongPress: () => _sendKey(TerminalKey.pageUp),
            ),
            _KeyButton(
              label: '↓',
              onTap: () => _sendKey(TerminalKey.arrowDown),
              onLongPress: () => _sendKey(TerminalKey.pageDown),
            ),
            _KeyButton(
              label: '→',
              onTap: () => _sendKey(TerminalKey.arrowRight),
              onLongPress: () => _sendKey(TerminalKey.end),
            ),
            const _Separator(),
            _KeyButton(label: 'Home', onTap: () => _sendKey(TerminalKey.home)),
            _KeyButton(label: 'End', onTap: () => _sendKey(TerminalKey.end)),
            _KeyButton(
              label: 'PgUp',
              onTap: () => _sendKey(TerminalKey.pageUp),
            ),
            _KeyButton(
              label: 'PgDn',
              onTap: () => _sendKey(TerminalKey.pageDown),
            ),
            const _Separator(),
            _CharKey(label: '|', onTap: () => _sendKey(TerminalKey.backslash)),
            _CharKey(label: '/', onTap: () => _sendKey(TerminalKey.slash)),
            _CharKey(label: '-', onTap: () => _sendKey(TerminalKey.minus)),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _SectionButton(
                  label: 'Customize',
                  icon: Icons.settings,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SectionButton(
                  label: 'Password',
                  icon: Icons.key,
                  onTap: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _KeyGrid(
            keys: [
              _GridKey(
                label: 'shift\ntab',
                onTap: () => _sendDirectKey(TerminalKey.tab, shift: true),
              ),
              _GridKey(
                label: '?',
                onTap: () => _sendDirectKey(TerminalKey.slash, shift: true),
              ),
              _GridKey(
                label: '/',
                onTap: () => _sendDirectKey(TerminalKey.slash),
              ),
              _GridKey(
                label: '|',
                onTap: () => _sendDirectKey(TerminalKey.backslash, shift: true),
              ),
              _GridKey(
                label: 'esc',
                onTap: () => _sendDirectKey(TerminalKey.escape),
              ),
              _GridKey(
                label: 'tab',
                onTap: () => _sendDirectKey(TerminalKey.tab),
              ),
              _GridKey(
                label: 'ctrl',
                onTap: () => setState(() => _ctrl = !_ctrl),
                active: _ctrl,
              ),
              _GridKey(
                label: 'alt',
                onTap: () => setState(() => _alt = !_alt),
                active: _alt,
              ),
              _GridKey(
                label: '^C',
                onTap: () => _sendDirectKey(TerminalKey.keyC, ctrl: true),
              ),
              _GridKey(
                label: '^\\',
                onTap: () => _sendDirectKey(TerminalKey.backslash, ctrl: true),
              ),
              _GridKey(
                label: '^S',
                onTap: () => _sendDirectKey(TerminalKey.keyS, ctrl: true),
              ),
              _GridKey(
                label: '^Z',
                onTap: () => _sendDirectKey(TerminalKey.keyZ, ctrl: true),
              ),
              _GridKey(
                label: '^R',
                onTap: () => _sendDirectKey(TerminalKey.keyR, ctrl: true),
              ),
              _GridKey(
                label: '^G',
                onTap: () => _sendDirectKey(TerminalKey.keyG, ctrl: true),
              ),
              _GridKey(
                label: '^N',
                onTap: () => _sendDirectKey(TerminalKey.keyN, ctrl: true),
              ),
              _GridKey(
                label: '^P',
                onTap: () => _sendDirectKey(TerminalKey.keyP, ctrl: true),
              ),
              _GridKey(
                label: 'home',
                onTap: () => _sendDirectKey(TerminalKey.home),
              ),
              _GridKey(
                label: 'pgUp',
                onTap: () => _sendDirectKey(TerminalKey.pageUp),
              ),
              _GridKey(
                label: 'pgDn',
                onTap: () => _sendDirectKey(TerminalKey.pageDown),
              ),
              _GridKey(
                label: 'end',
                onTap: () => _sendDirectKey(TerminalKey.end),
              ),
              _GridKey(
                label: '=',
                onTap: () => _sendDirectKey(TerminalKey.equal),
              ),
              _GridKey(
                label: ':',
                onTap: () => _sendDirectKey(TerminalKey.semicolon, shift: true),
              ),
              _GridKey(
                label: ';',
                onTap: () => _sendDirectKey(TerminalKey.semicolon),
              ),
              _GridKey(
                label: '\'',
                onTap: () => _sendDirectKey(TerminalKey.quote),
              ),
              _GridKey(
                label: '.',
                onTap: () => _sendDirectKey(TerminalKey.period),
              ),
              _GridKey(
                label: '\x1B',
                onTap: () => _sendDirectKey(TerminalKey.escape),
              ),
              _GridKey(
                label: '%',
                onTap: () => _sendDirectKey(TerminalKey.digit5, shift: true),
              ),
              _GridKey(
                label: '^',
                onTap: () => _sendDirectKey(TerminalKey.digit6, shift: true),
              ),
              _GridKey(
                label: '<',
                onTap: () => _sendDirectKey(TerminalKey.comma, shift: true),
              ),
              _GridKey(
                label: '>',
                onTap: () => _sendDirectKey(TerminalKey.period, shift: true),
              ),
              _GridKey(
                label: '(',
                onTap: () => _sendDirectKey(TerminalKey.digit9, shift: true),
              ),
              _GridKey(
                label: ')',
                onTap: () => _sendDirectKey(TerminalKey.digit0, shift: true),
              ),
              _GridKey(
                label: '{',
                onTap: () =>
                    _sendDirectKey(TerminalKey.bracketLeft, shift: true),
              ),
              _GridKey(
                label: '}',
                onTap: () =>
                    _sendDirectKey(TerminalKey.bracketRight, shift: true),
              ),
              _GridKey(
                label: '[',
                onTap: () => _sendDirectKey(TerminalKey.bracketLeft),
              ),
              _GridKey(
                label: ']',
                onTap: () => _sendDirectKey(TerminalKey.bracketRight),
              ),
              _GridKey(
                label: 'paste',
                onTap: () => _sendDirectKey(TerminalKey.keyV, ctrl: true),
              ),
              _GridKey(
                label: 'del',
                onTap: () => _sendDirectKey(TerminalKey.backspace),
              ),
              _GridKey(
                label: 'ins',
                onTap: () => _sendDirectKey(TerminalKey.insert),
              ),
              _GridKey(
                label: '@',
                onTap: () => _sendDirectKey(TerminalKey.digit2, shift: true),
              ),
              _GridKey(
                label: 'F1',
                onTap: () => _sendDirectKey(TerminalKey.f1),
              ),
              _GridKey(
                label: 'F2',
                onTap: () => _sendDirectKey(TerminalKey.f2),
              ),
              _GridKey(
                label: 'F3',
                onTap: () => _sendDirectKey(TerminalKey.f3),
              ),
              _GridKey(
                label: 'F4',
                onTap: () => _sendDirectKey(TerminalKey.f4),
              ),
              _GridKey(
                label: 'F5',
                onTap: () => _sendDirectKey(TerminalKey.f5),
              ),
              _GridKey(
                label: 'F6',
                onTap: () => _sendDirectKey(TerminalKey.f6),
              ),
              _GridKey(
                label: 'F7',
                onTap: () => _sendDirectKey(TerminalKey.f7),
              ),
              _GridKey(
                label: 'F8',
                onTap: () => _sendDirectKey(TerminalKey.f8),
              ),
              _GridKey(
                label: 'F9',
                onTap: () => _sendDirectKey(TerminalKey.f9),
              ),
              _GridKey(
                label: 'F10',
                onTap: () => _sendDirectKey(TerminalKey.f10),
              ),
              _GridKey(
                label: 'F11',
                onTap: () => _sendDirectKey(TerminalKey.f11),
              ),
              _GridKey(
                label: 'F12',
                onTap: () => _sendDirectKey(TerminalKey.f12),
              ),
              _GridKey(
                label: '←',
                onTap: () => _sendDirectKey(TerminalKey.arrowLeft),
              ),
              _GridKey(
                label: '↑',
                onTap: () => _sendDirectKey(TerminalKey.arrowUp),
              ),
              _GridKey(
                label: '↓',
                onTap: () => _sendDirectKey(TerminalKey.arrowDown),
              ),
              _GridKey(
                label: '→',
                onTap: () => _sendDirectKey(TerminalKey.arrowRight),
              ),
            ],
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.only(top: AppSpacing.sm),
            color: theme.colorScheme.outlineVariant.withAlpha(100),
          ),
        ],
      ),
    );
  }
}

// ─── Key widgets ───────────────────────────────────────────────────

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _KeyButton({
    required this.label,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: AppRadius.smAll,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          onLongPress: onLongPress != null
              ? () {
                  HapticFeedback.mediumImpact();
                  onLongPress!();
                }
              : null,
          borderRadius: AppRadius.smAll,
          child: Container(
            constraints: const BoxConstraints(minWidth: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CharKey extends _KeyButton {
  const _CharKey({required super.label, required super.onTap});
}

class _ToggleKey extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleKey({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: active
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainer,
        borderRadius: AppRadius.smAll,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: AppRadius.smAll,
          child: Container(
            constraints: const BoxConstraints(minWidth: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: AppRadius.smAll,
              border: active
                  ? Border.all(color: theme.colorScheme.primary, width: 1.5)
                  : null,
            ),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: active
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _SectionButton extends StatelessWidget {
  const _SectionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: AppRadius.smAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridKey {
  const _GridKey({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;
}

class _KeyGrid extends StatelessWidget {
  const _KeyGrid({required this.keys});

  final List<_GridKey> keys;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final key in keys)
          _GridKeyButton(
            label: key.label,
            onTap: key.onTap,
            active: key.active,
          ),
      ],
    );
  }
}

class _GridKeyButton extends StatelessWidget {
  const _GridKeyButton({
    required this.label,
    required this.onTap,
    required this.active,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: active
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainer,
      borderRadius: AppRadius.smAll,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: AppRadius.smAll,
        child: SizedBox(
          width: 42,
          height: 34,
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: active
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
