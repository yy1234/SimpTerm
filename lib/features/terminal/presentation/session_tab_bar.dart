import 'package:flutter/material.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/core/theme/terminal_theme.dart';
import 'package:simptem/core/widgets/status_indicator.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';

class SessionTabBar extends StatelessWidget {
  final List<TerminalConnection> connections;
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onClose;

  const SessionTabBar({
    super.key,
    required this.connections,
    required this.activeIndex,
    required this.onSelect,
    required this.onClose,
  });

  ConnectionStatus _mapStatus(TerminalConnectionStatus s) => switch (s) {
    TerminalConnectionStatus.connected => ConnectionStatus.connected,
    TerminalConnectionStatus.connecting => ConnectionStatus.connecting,
    TerminalConnectionStatus.error => ConnectionStatus.error,
    TerminalConnectionStatus.disconnected => ConnectionStatus.disconnected,
  };

  String? _themeLabel(TerminalConnection conn) {
    final themeId = conn.terminalThemeIdOverride;
    if (themeId == null || themeId.trim().isEmpty) return null;
    if (themeId == 'system') return 'Auto';
    return AppTerminalTheme.byId(themeId)?.name ?? themeId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: connections.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final conn = connections[index];
          final isActive = index == activeIndex;
          final themeLabel = _themeLabel(conn);

          return Material(
            color: isActive
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainer,
            borderRadius: AppRadius.smAll,
            child: InkWell(
              onTap: () => onSelect(index),
              borderRadius: AppRadius.smAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusIndicator(status: _mapStatus(conn.status), size: 8),
                    const SizedBox(width: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 132),
                      child: Text(
                        conn.hostLabel,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isActive
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onSurface,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (themeLabel != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Tooltip(
                        message: themeLabel,
                        child: Icon(
                          Icons.palette_outlined,
                          key: Key('session-theme-icon-$index'),
                          size: 13,
                          color: isActive
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(width: AppSpacing.xs),
                    InkResponse(
                      onTap: () => onClose(index),
                      radius: 18,
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: isActive
                            ? theme.colorScheme.onPrimaryContainer
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
