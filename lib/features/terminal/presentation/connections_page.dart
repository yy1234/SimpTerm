import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/app_shell.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/settings/app_settings.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/core/theme/terminal_theme.dart';
import 'package:simptem/core/widgets/status_indicator.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';
import 'package:simptem/features/terminal/presentation/keyboard_bar.dart';
import 'package:simptem/l10n/app_localizations.dart';
import 'package:xterm/xterm.dart';

enum _TerminalInputMode { systemText, commandPad }

class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  static const List<double> _quickFontSizeOptions = [
    10,
    12,
    14,
    16,
    18,
    20,
    22,
    24,
  ];

  // 兜底命令输入栏默认隐藏，保持终端界面简洁。
  static const bool _showFallbackCommandInput = false;

  final FocusNode _terminalFocusNode = FocusNode();
  final TextEditingController _commandInputController = TextEditingController();
  final FocusNode _commandInputFocusNode = FocusNode();
  ProviderSubscription<ConnectionsState>? _connectionsSub;
  ProviderSubscription<int>? _tabSub;
  String? _lastErrorFingerprint;
  _TerminalInputMode _inputMode = _TerminalInputMode.systemText;

  @override
  void initState() {
    super.initState();

    _connectionsSub = ref.listenManual<ConnectionsState>(
      connectionsManagerProvider,
      (previous, next) {
        _handleActiveError(previous, next);

        if (next.activeConnection == null) return;
        if (ref.read(shellTabIndexProvider) != 1) return;
        _requestTerminalFocus();
      },
      fireImmediately: true,
    );

    _tabSub = ref.listenManual<int>(shellTabIndexProvider, (_, next) {
      if (next != 1) return;
      final active = ref.read(connectionsManagerProvider).activeConnection;
      if (active == null) return;
      _requestTerminalFocus();
    });
  }

  @override
  void dispose() {
    _connectionsSub?.close();
    _tabSub?.close();
    _commandInputController.dispose();
    _commandInputFocusNode.dispose();
    _terminalFocusNode.dispose();
    super.dispose();
  }

  void _requestTerminalFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _terminalFocusNode.requestFocus();
    });
  }

  void _handleActiveError(ConnectionsState? previous, ConnectionsState next) {
    final active = next.activeConnection;
    if (active == null || active.status != TerminalConnectionStatus.error) {
      return;
    }

    final previousActive = previous?.activeConnection;
    final didTransitionToError =
        previousActive == null ||
        previousActive.id != active.id ||
        previousActive.status != TerminalConnectionStatus.error ||
        previousActive.error != active.error;
    if (!didTransitionToError) return;

    final fingerprint =
        '${active.id}|${active.error}|${active.reconnectAttempt}';
    if (fingerprint == _lastErrorFingerprint) return;
    _lastErrorFingerprint = fingerprint;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loc = AppLocalizations.of(context);
      if (loc == null) return;

      final reason = _compactError(active.error);
      final message = reason == null
          ? loc.terminalReconnectFailed
          : loc.terminalReconnectFailedWithReason(reason);
      final manager = ref.read(connectionsManagerProvider.notifier);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(
              label: loc.reconnect,
              onPressed: manager.reconnectActive,
            ),
          ),
        );
    });
  }

  void _submitCommandLine(ConnectionsManager manager) {
    final raw = _commandInputController.text;
    if (raw.trim().isEmpty) return;
    manager.sendActiveCommandLine(raw);
    _commandInputController.clear();
    _requestTerminalFocus();
  }

  void _toggleInputMode() {
    setState(() {
      _inputMode = _inputMode == _TerminalInputMode.systemText
          ? _TerminalInputMode.commandPad
          : _TerminalInputMode.systemText;
    });
  }

  Future<void> _openSessionSwitcher(
    BuildContext context, {
    required ConnectionsState connState,
    required ConnectionsManager manager,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final bottomTheme = Theme.of(context);
        return SafeArea(
          child: ListView.separated(
            key: const Key('terminal-session-switcher-sheet'),
            itemCount: connState.connections.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: bottomTheme.colorScheme.outlineVariant,
            ),
            itemBuilder: (context, index) {
              final connection = connState.connections[index];
              final isActive = index == connState.activeIndex;
              return ListTile(
                key: Key('terminal-session-switcher-item-$index'),
                leading: StatusIndicator(status: _mapStatus(connection.status)),
                title: Text(connection.hostLabel),
                trailing: isActive
                    ? Icon(Icons.check, color: bottomTheme.colorScheme.primary)
                    : null,
                onTap: () {
                  manager.switchTo(index);
                  Navigator.of(context).pop();
                  _requestTerminalFocus();
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final connState = ref.watch(connectionsManagerProvider);
    final manager = ref.read(connectionsManagerProvider.notifier);
    final settings = ref.watch(appSettingsProvider);

    if (connState.isEmpty) {
      return _EmptyState(loc: loc, theme: theme);
    }

    final active = connState.activeConnection;
    final effectiveThemeId = _effectiveThemeId(active, settings);
    final effectiveFontSize = _effectiveFontSize(active, settings);
    final effectiveCursorStyle = _effectiveCursorStyle(active, settings);
    final isCommandPadMode = _inputMode == _TerminalInputMode.commandPad;
    final localeIsZh = Localizations.localeOf(context).languageCode == 'zh';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (active != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: const Key('terminal-connection-chip'),
                        borderRadius: AppRadius.mdAll,
                        onTap: () => _openSessionSwitcher(
                          context,
                          connState: connState,
                          manager: manager,
                        ),
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer.withAlpha(
                              theme.brightness == Brightness.dark ? 110 : 80,
                            ),
                            borderRadius: AppRadius.mdAll,
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.apple,
                                size: 14,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  active.hostLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Icon(
                                Icons.expand_more_rounded,
                                size: 16,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton.filledTonal(
                        key: const Key('terminal-add-session-button'),
                        tooltip: localeIsZh ? '新建连接' : 'New connection',
                        onPressed: () {
                          ref.read(shellTabIndexProvider.notifier).state = 0;
                        },
                        icon: const Icon(Icons.add, size: 18),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 44,
                      height: 36,
                      child: IconButton.filledTonal(
                        key: const Key('terminal-mode-toggle'),
                        tooltip: isCommandPadMode
                            ? (localeIsZh ? '系统键盘' : 'System keyboard')
                            : (localeIsZh ? '命令键盘' : 'Command pad'),
                        onPressed: _toggleInputMode,
                        icon: Text(
                          isCommandPadMode ? 'ABC' : '⌘',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),

            // ─── Terminal view ─────────────────────────────────
            Expanded(
              child: active != null
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _requestTerminalFocus,
                      child: TerminalView(
                        active.terminal,
                        focusNode: _terminalFocusNode,
                        autofocus: true,
                        theme: _terminalTheme(
                          effectiveThemeId,
                          theme.brightness,
                        ),
                        textStyle: TerminalStyle(
                          fontSize: effectiveFontSize,
                          height: 1.0,
                          fontFamily: 'Menlo',
                        ),
                        textScaler: const TextScaler.linear(1.0),
                        cursorType: _cursorType(effectiveCursorStyle),
                        keyboardType: isCommandPadMode
                            ? TextInputType.none
                            : TextInputType.text,
                        inputAction: TextInputAction.send,
                        deleteDetection: true,
                        keyboardAppearance: theme.brightness,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // ─── Toolbar + keyboard ───────────────────────────
            const Divider(),
            if (active != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      height: 30,
                      child: IconButton(
                        key: const Key('terminal-theme-quick-button'),
                        tooltip: loc.settingsTerminalTheme,
                        onPressed: () => _showTerminalAppearanceQuickPicker(
                          context,
                          loc: loc,
                          settings: settings,
                          active: active,
                        ),
                        icon: const Icon(Icons.palette_outlined, size: 16),
                      ),
                    ),
                    if (active.status != TerminalConnectionStatus.connected)
                      SizedBox(
                        width: 36,
                        height: 30,
                        child: IconButton(
                          key: const Key('terminal-reconnect-button'),
                          tooltip: loc.reconnect,
                          onPressed:
                              active.status ==
                                  TerminalConnectionStatus.connecting
                              ? null
                              : () => manager.reconnect(connState.activeIndex),
                          icon:
                              active.status ==
                                  TerminalConnectionStatus.connecting
                              ? const SizedBox.square(
                                  dimension: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 16),
                        ),
                      ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _statusLabel(active, loc),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_showFallbackCommandInput && active != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('terminal-command-input'),
                        controller: _commandInputController,
                        focusNode: _commandInputFocusNode,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.send,
                        minLines: 1,
                        maxLines: 1,
                        onSubmitted: (_) => _submitCommandLine(manager),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText:
                              Localizations.localeOf(context).languageCode ==
                                  'zh'
                              ? '输入命令后发送'
                              : 'Type command and send',
                          prefixIcon: const Icon(Icons.terminal, size: 18),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton.tonalIcon(
                      key: const Key('terminal-command-send'),
                      onPressed: () => _submitCommandLine(manager),
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: Text(
                        Localizations.localeOf(context).languageCode == 'zh'
                            ? '发送'
                            : 'Send',
                      ),
                    ),
                  ],
                ),
              ),
            ExcludeFocus(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: KeyboardBar(
                  variant: isCommandPadMode
                      ? KeyboardBarVariant.grid
                      : KeyboardBarVariant.compact,
                  terminalFocusNode: _terminalFocusNode,
                  onKey: active != null
                      ? (key, {ctrl = false, alt = false, shift = false}) {
                          active.terminal.keyInput(
                            key,
                            ctrl: ctrl,
                            alt: alt,
                            shift: shift,
                          );
                        }
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTerminalAppearanceQuickPicker(
    BuildContext context, {
    required AppLocalizations loc,
    required AppSettings settings,
    required TerminalConnection active,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final appBrightness = Theme.of(context).brightness;
        final globalThemeName = AppTerminalTheme.resolve(
          settings.terminalThemeId,
          appBrightness,
        ).name;
        final currentThemeId = active.terminalThemeIdOverride;
        final currentFontSize = active.terminalFontSizeOverride;
        final currentCursorStyle = active.terminalCursorStyleOverride;
        final effectiveThemeName = AppTerminalTheme.resolve(
          _effectiveThemeId(active, settings),
          appBrightness,
        ).name;
        final effectiveFontSize = _effectiveFontSize(active, settings);
        final effectiveCursorStyle = _effectiveCursorStyle(active, settings);

        final recentThemeIds = settings.terminalRecentThemeIds;
        final sortedPresets = _sortedThemePresets(recentThemeIds);

        final themeOptions = <(String?, String)>[
          (null, loc.hostTerminalFollowGlobal),
          ('system', loc.terminalThemeFollowSystem),
          ...sortedPresets.map((preset) => (preset.id, preset.name)),
        ];
        final cursorOptions = <(String?, String)>[
          (null, loc.hostTerminalFollowGlobal),
          ('block', loc.cursorStyleBlock),
          ('underline', loc.cursorStyleUnderline),
          ('bar', loc.cursorStyleBar),
        ];

        return SafeArea(
          child: ListView(
            children: [
              ListTile(
                title: Text(
                  'Current',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ListTile(
                dense: true,
                title: Text(loc.settingsTerminalTheme),
                trailing: Text(
                  effectiveThemeName,
                  key: const Key('quick-summary-theme-value'),
                ),
              ),
              ListTile(
                dense: true,
                title: Text(loc.settingsFontSize),
                trailing: Text(
                  effectiveFontSize.toStringAsFixed(0),
                  key: const Key('quick-summary-font-value'),
                ),
              ),
              ListTile(
                dense: true,
                title: Text(loc.settingsCursorStyle),
                trailing: Text(
                  _cursorStyleLabel(effectiveCursorStyle, loc),
                  key: const Key('quick-summary-cursor-value'),
                ),
              ),
              const Divider(),
              ListTile(
                title: Text(
                  loc.settingsTerminalTheme,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final option in themeOptions)
                ListTile(
                  key: Key('quick-theme-option-${option.$1 ?? 'global'}'),
                  title: Text(option.$2),
                  subtitle: option.$1 == null ? Text(globalThemeName) : null,
                  trailing: option.$1 == currentThemeId
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _applyThemeOverrideAndPersist(active, option.$1);
                  },
                ),
              const Divider(),
              ListTile(
                title: Text(
                  loc.settingsFontSize,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ListTile(
                key: const Key('quick-font-option-global'),
                title: Text(loc.hostTerminalFollowGlobal),
                subtitle: Text(settings.terminalFontSize.toStringAsFixed(0)),
                trailing: currentFontSize == null
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () async {
                  Navigator.of(context).pop();
                  await _applyFontSizeOverrideAndPersist(active, null);
                },
              ),
              for (final option in _quickFontSizeOptions)
                ListTile(
                  key: Key('quick-font-option-${option.toStringAsFixed(0)}'),
                  title: Text(option.toStringAsFixed(0)),
                  trailing: currentFontSize == option
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _applyFontSizeOverrideAndPersist(active, option);
                  },
                ),
              const Divider(),
              ListTile(
                title: Text(
                  loc.settingsCursorStyle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final option in cursorOptions)
                ListTile(
                  key: Key('quick-cursor-option-${option.$1 ?? 'global'}'),
                  title: Text(option.$2),
                  trailing: option.$1 == currentCursorStyle
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _applyCursorStyleOverrideAndPersist(
                      active,
                      option.$1,
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _applyThemeOverrideAndPersist(
    TerminalConnection active,
    String? themeId,
  ) async {
    final manager = ref.read(connectionsManagerProvider.notifier);
    manager.setActiveThemeOverride(themeId);
    await _persistHostAppearance(
      active,
      update: (host) => host.terminalThemeIdOverride = themeId,
    );
    if (themeId != null) {
      ref.read(appSettingsProvider.notifier).recordTerminalThemeUsage(themeId);
    }
  }

  Future<void> _applyFontSizeOverrideAndPersist(
    TerminalConnection active,
    double? fontSize,
  ) async {
    final manager = ref.read(connectionsManagerProvider.notifier);
    manager.setActiveFontSizeOverride(fontSize);
    await _persistHostAppearance(
      active,
      update: (host) => host.terminalFontSizeOverride = fontSize,
    );
  }

  Future<void> _applyCursorStyleOverrideAndPersist(
    TerminalConnection active,
    String? style,
  ) async {
    final manager = ref.read(connectionsManagerProvider.notifier);
    manager.setActiveCursorStyleOverride(style);
    await _persistHostAppearance(
      active,
      update: (host) => host.terminalCursorStyleOverride = style,
    );
  }

  Future<void> _persistHostAppearance(
    TerminalConnection active, {
    required void Function(Host host) update,
  }) async {
    final repo = ref.read(hostRepositoryProvider);
    final hosts = await repo.getAll();
    final savedHost = _findSavedHost(hosts, active);
    if (savedHost == null) return;

    update(savedHost);
    await repo.upsert(savedHost);
  }

  Host? _findSavedHost(List<Host> hosts, TerminalConnection active) {
    for (final host in hosts) {
      if (host.hostname == active.host &&
          host.port == active.port &&
          host.username == active.username) {
        return host;
      }
    }
    return null;
  }

  String _effectiveThemeId(TerminalConnection? active, AppSettings settings) {
    final override = active?.terminalThemeIdOverride;
    if (override != null && override.trim().isNotEmpty) {
      return override;
    }
    return settings.terminalThemeId;
  }

  double _effectiveFontSize(TerminalConnection? active, AppSettings settings) {
    final override = active?.terminalFontSizeOverride;
    return _normalizeFontSize(override ?? settings.terminalFontSize);
  }

  String _effectiveCursorStyle(
    TerminalConnection? active,
    AppSettings settings,
  ) {
    final override = active?.terminalCursorStyleOverride;
    return _normalizeCursorStyle(override ?? settings.terminalCursorStyle);
  }

  double _normalizeFontSize(double? value) {
    final safe = value ?? AppSettings.defaultTerminalFontSize;
    return safe.clamp(10.0, 24.0).toDouble();
  }

  String _normalizeCursorStyle(String? style) {
    return switch (style) {
      'underline' => 'underline',
      'bar' => 'bar',
      _ => 'block',
    };
  }

  String _cursorStyleLabel(String style, AppLocalizations loc) {
    return switch (style) {
      'underline' => loc.cursorStyleUnderline,
      'bar' => loc.cursorStyleBar,
      _ => loc.cursorStyleBlock,
    };
  }

  List<AppTerminalTheme> _sortedThemePresets(List<String> recentThemeIds) {
    final seen = <String>{};
    final sorted = <AppTerminalTheme>[];

    for (final id in recentThemeIds) {
      final theme = AppTerminalTheme.byId(id);
      if (theme == null) continue;
      if (!seen.add(theme.id)) continue;
      sorted.add(theme);
    }

    for (final theme in AppTerminalTheme.presets) {
      if (!seen.add(theme.id)) continue;
      sorted.add(theme);
    }

    return sorted;
  }

  TerminalTheme _terminalTheme(String themeId, Brightness brightness) {
    return AppTerminalTheme.resolve(themeId, brightness).data;
  }

  TerminalCursorType _cursorType(String style) {
    return switch (style) {
      'underline' => TerminalCursorType.underline,
      'bar' => TerminalCursorType.verticalBar,
      _ => TerminalCursorType.block,
    };
  }

  ConnectionStatus _mapStatus(TerminalConnectionStatus s) => switch (s) {
    TerminalConnectionStatus.connected => ConnectionStatus.connected,
    TerminalConnectionStatus.connecting => ConnectionStatus.connecting,
    TerminalConnectionStatus.error => ConnectionStatus.error,
    TerminalConnectionStatus.disconnected => ConnectionStatus.disconnected,
  };

  String _statusLabel(TerminalConnection connection, AppLocalizations loc) {
    if (connection.status == TerminalConnectionStatus.connecting &&
        connection.reconnectAttempt > 0) {
      return '${loc.reconnect} ${connection.reconnectAttempt}/'
          '${connection.reconnectMaxAttempts}';
    }

    if (connection.status == TerminalConnectionStatus.error) {
      final details = _compactError(connection.error);
      if (details != null) {
        return loc.terminalStatusErrorWithDetails(details);
      }
      return loc.terminalStatusError;
    }

    return switch (connection.status) {
      TerminalConnectionStatus.connected => loc.terminalStatusConnected,
      TerminalConnectionStatus.connecting => loc.terminalStatusConnecting,
      TerminalConnectionStatus.error => loc.terminalStatusError,
      TerminalConnectionStatus.disconnected => loc.terminalStatusDisconnected,
    };
  }

  String? _compactError(String? raw) {
    if (raw == null) return null;

    var text = raw.trim();
    if (text.isEmpty) return null;

    const prefixes = [
      'Exception:',
      'SocketException:',
      'HandshakeException:',
      'FormatException:',
    ];

    for (final prefix in prefixes) {
      if (text.startsWith(prefix)) {
        text = text.substring(prefix.length).trim();
      }
    }

    if (text.length > 48) {
      text = '${text.substring(0, 48)}…';
    }

    return text.isEmpty ? null : text;
  }
}

class _EmptyState extends StatelessWidget {
  final AppLocalizations loc;
  final ThemeData theme;

  const _EmptyState({required this.loc, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: AppRadius.xlAll,
            ),
            child: Icon(
              Icons.terminal_rounded,
              size: 36,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(loc.connectionsEmptyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            loc.connectionsEmptySubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
