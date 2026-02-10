import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:simptem/app_shell.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/group_providers.dart';
import 'package:simptem/core/di/tag_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/core/theme/terminal_theme.dart';
import 'package:simptem/core/widgets/status_indicator.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/models/tag.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';
import 'package:simptem/features/hosts/presentation/host_form_page.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/presentation/widgets/host_card.dart';
import 'package:simptem/features/terminal/application/connect_host_use_case.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:simptem/l10n/app_localizations.dart';

class HostsListPage extends ConsumerStatefulWidget {
  const HostsListPage({super.key});

  @override
  ConsumerState<HostsListPage> createState() => _HostsListPageState();
}

class _HostsListPageState extends ConsumerState<HostsListPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ─── Connect from saved host ───────────────────────────────────
  Future<void> _connectHost(Host host) async {
    final loc = AppLocalizations.of(context)!;
    final vault = ref.read(credentialVaultProvider);
    final repo = ref.read(hostRepositoryProvider);

    final raw = await vault.read(
      credentialId(
        host: host.hostname,
        port: host.port,
        username: host.username,
        authType: host.authType,
      ),
    );
    if (!mounted) return;
    if (raw == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.errorMissingCredentials)));
      return;
    }

    HostCredentialPayload payload;
    try {
      payload = decodeCredentialPayload(raw);
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.errorCorruptCredentials)));
      return;
    }

    final auth = payload.authType == 'password'
        ? SshAuth.password(payload.password ?? '')
        : SshAuth.key(
            privateKey: payload.privateKey ?? '',
            passphrase: payload.passphrase?.trim().isEmpty == true
                ? null
                : payload.passphrase,
          );
    final useCase = ref.read(connectHostUseCaseProvider);
    final result = await useCase.execute(
      request: ConnectHostRequest(
        host: host.hostname,
        port: host.port,
        username: host.username,
        auth: auth,
        label: host.alias.isNotEmpty ? host.alias : null,
        analyticsSource: ConnectSource.savedHost,
        analyticsAuthType: ConnectAuthType.fromRaw(payload.authType),
        terminalThemeIdOverride: host.terminalThemeIdOverride,
        terminalFontSizeOverride: host.terminalFontSizeOverride,
        terminalCursorStyleOverride: host.terminalCursorStyleOverride,
      ),
    );

    if (!mounted) return;

    if (!result.ok) {
      final details = result.errorDetails;
      final message = details != null && details.trim().isNotEmpty
          ? loc.errorConnectionFailedWithDetails(details)
          : loc.errorConnectFailed;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    host.lastUsedAt = DateTime.now();
    await repo.upsert(host);

    // Switch to Connections tab.
    ref.read(shellTabIndexProvider.notifier).state = 1;
  }

  Future<void> _confirmDelete(Host host) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(loc.deleteHostTitle),
          content: Text(host.alias.isNotEmpty ? host.alias : host.hostname),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(loc.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(loc.delete),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(hostRepositoryProvider).delete(host.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final hostsAsync = ref.watch(hostsStreamProvider);
    final groupsAsync = ref.watch(groupsStreamProvider);
    final tagsAsync = ref.watch(tagsStreamProvider);

    final groups = groupsAsync.valueOrNull ?? const <Group>[];
    final tags = tagsAsync.valueOrNull ?? const <Tag>[];
    final groupMap = {for (final group in groups) group.id: group.name};
    final tagMap = {for (final tag in tags) tag.id: tag.name};

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const QuickConnectSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Header ──────────────────────────────────
              Row(
                children: [
                  Text(
                    loc.hostsTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: loc.addHost,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const HostFormPage()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // ─── Search ──────────────────────────────────
              TextField(
                controller: _searchController,
                onChanged: (v) =>
                    setState(() => _searchQuery = v.toLowerCase()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: loc.hostsSearchHint,
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ─── Host list ───────────────────────────────
              Expanded(
                child: hostsAsync.when(
                  data: (hosts) => _buildHostList(
                    context,
                    hosts,
                    groups,
                    groupMap,
                    tagMap,
                    loc,
                    theme,
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text(
                      loc.hostsLoadFailed(error.toString()),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _terminalAppearanceLabel(Host host, AppLocalizations loc) {
    final hasAnyOverride =
        host.terminalThemeIdOverride != null ||
        host.terminalFontSizeOverride != null ||
        host.terminalCursorStyleOverride != null;
    if (!hasAnyOverride) return null;

    final themeId = host.terminalThemeIdOverride;
    if (themeId == null || themeId.trim().isEmpty) {
      return loc.sectionTerminal;
    }

    if (themeId == 'system') {
      return loc.terminalThemeFollowSystem;
    }

    return AppTerminalTheme.byId(themeId)?.name ?? themeId;
  }

  Widget _buildHostList(
    BuildContext context,
    List<Host> allHosts,
    List<Group> groups,
    Map<int, String> groupMap,
    Map<int, String> tagMap,
    AppLocalizations loc,
    ThemeData theme,
  ) {
    // Filter by search.
    final hosts = _searchQuery.isEmpty
        ? allHosts
        : allHosts.where((h) {
            final query = _searchQuery;
            return h.alias.toLowerCase().contains(query) ||
                h.hostname.toLowerCase().contains(query) ||
                h.username.toLowerCase().contains(query);
          }).toList();

    if (hosts.isEmpty && allHosts.isEmpty) {
      return _EmptyState(loc: loc, theme: theme);
    }

    if (hosts.isEmpty) {
      return Center(
        child: Text(
          loc.hostsSearchNoResults,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    // Group hosts.
    final grouped = <int?, List<Host>>{};
    for (final host in hosts) {
      grouped.putIfAbsent(host.groupId, () => []).add(host);
    }

    // Sort each group by lastUsedAt desc.
    for (final list in grouped.values) {
      list.sort((a, b) {
        final aTime = a.lastUsedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastUsedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
    }

    // Order groups: named groups first (by name), then ungrouped last.
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        if (a == null) return 1;
        if (b == null) return -1;
        final nameA = groupMap[a] ?? '';
        final nameB = groupMap[b] ?? '';
        return nameA.compareTo(nameB);
      });

    final items = <Widget>[];
    for (final groupId in sortedKeys) {
      final groupHosts = grouped[groupId]!;
      final groupName = groupId != null ? groupMap[groupId] : null;

      // Section header.
      if (sortedKeys.length > 1 || groupName != null) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.lg,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              groupName ?? loc.ungrouped,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }

      for (final host in groupHosts) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Slidable(
              key: ValueKey('host-${host.id}'),
              startActionPane: ActionPane(
                motion: const DrawerMotion(),
                extentRatio: 0.6,
                children: [
                  SlidableAction(
                    key: Key('host-action-connect-${host.id}'),
                    onPressed: (_) => _connectHost(host),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    icon: Icons.play_arrow_rounded,
                    label: loc.quickConnectConnect,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(AppRadius.lg),
                    ),
                  ),
                  SlidableAction(
                    key: Key('host-action-edit-${host.id}'),
                    onPressed: (_) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HostFormPage(initialHost: host),
                        ),
                      );
                    },
                    backgroundColor: theme.colorScheme.secondary,
                    foregroundColor: theme.colorScheme.onSecondary,
                    icon: Icons.edit,
                    label: loc.edit,
                  ),
                  SlidableAction(
                    key: Key('host-action-delete-${host.id}'),
                    onPressed: (_) => _confirmDelete(host),
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                    icon: Icons.delete,
                    label: loc.delete,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(AppRadius.lg),
                    ),
                  ),
                ],
              ),
              child: HostCard(
                alias: host.alias,
                host: host.hostname,
                username: host.username,
                icon: Icons.dns_outlined,
                status: ConnectionStatus.idle,
                onTap: () => _connectHost(host),
                groupLabel: host.groupId != null
                    ? groupMap[host.groupId]
                    : null,
                tagLabels: [
                  for (final tagId in host.tagIds)
                    if (tagMap[tagId] != null) tagMap[tagId]!,
                ],
                terminalAppearanceLabel: _terminalAppearanceLabel(host, loc),
              ),
            ),
          ),
        );
      }
    }

    return ListView(children: items);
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
              Icons.dns_outlined,
              size: 36,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(loc.hostsEmptyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            loc.hostsEmptySubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
