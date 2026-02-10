import 'package:flutter/material.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/core/widgets/status_indicator.dart';

class HostCard extends StatelessWidget {
  final String alias;
  final String host;
  final String username;
  final IconData icon;
  final ConnectionStatus status;
  final String? groupLabel;
  final List<String> tagLabels;

  /// 终端外观覆盖标签（例如主题名）。为空则不展示。
  final String? terminalAppearanceLabel;

  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;

  const HostCard({
    super.key,
    required this.alias,
    required this.host,
    required this.username,
    required this.icon,
    this.status = ConnectionStatus.idle,
    this.groupLabel,
    this.tagLabels = const [],
    this.terminalAppearanceLabel,
    this.onTap,
    this.onMorePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: AppRadius.lgAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Container(
          padding: AppInsets.card,
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              // ─── Icon container ──────────────────────────
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(icon, color: theme.colorScheme.primary, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),

              // ─── Content ─────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alias.isNotEmpty ? alias : host,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$username@$host',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_hasTags) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (groupLabel != null && groupLabel!.isNotEmpty)
                            _TagChip(label: groupLabel!, isPrimary: true),
                          for (final tag in tagLabels) _TagChip(label: tag),
                          if (terminalAppearanceLabel != null &&
                              terminalAppearanceLabel!.isNotEmpty)
                            _TagChip(
                              label: terminalAppearanceLabel!,
                              icon: Icons.palette_outlined,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // ─── Trailing ────────────────────────────────
              const SizedBox(width: AppSpacing.sm),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusIndicator(status: status),
                  if (onMorePressed != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    GestureDetector(
                      onTap: onMorePressed,
                      child: Icon(
                        Icons.more_vert,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _hasTags =>
      (groupLabel != null && groupLabel!.isNotEmpty) ||
      tagLabels.isNotEmpty ||
      (terminalAppearanceLabel != null && terminalAppearanceLabel!.isNotEmpty);
}

class _TagChip extends StatelessWidget {
  final String label;
  final bool isPrimary;
  final IconData? icon;

  const _TagChip({required this.label, this.isPrimary = false, this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = isPrimary
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainer;
    final fg = isPrimary
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.smAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
