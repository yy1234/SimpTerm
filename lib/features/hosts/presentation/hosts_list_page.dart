import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/group_providers.dart';
import 'package:simptem/core/di/tag_providers.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/models/tag.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';
import 'package:simptem/features/hosts/presentation/host_form_page.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/presentation/widgets/host_card.dart';
import 'package:simptem/features/terminal/application/terminal_session_controller.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';
import 'package:simptem/l10n/app_localizations.dart';

class HostsListPage extends ConsumerWidget {
  const HostsListPage({super.key});

  Future<void> _connectFromHistory(BuildContext context, WidgetRef ref, Host host) async {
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
    if (!context.mounted) return;
    if (raw == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.errorMissingCredentials)),
      );
      return;
    }

    HostCredentialPayload payload;
    try {
      payload = decodeCredentialPayload(raw);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.errorCorruptCredentials)),
      );
      return;
    }

    final auth = payload.authType == 'password'
        ? SshAuth.password(payload.password ?? '')
        : SshAuth.key(
            privateKey: payload.privateKey ?? '',
            passphrase: payload.passphrase?.trim().isEmpty == true ? null : payload.passphrase,
          );

    final controller = ref.read(terminalSessionControllerProvider.notifier);
    await controller.connect(
      TerminalConnectRequest(
        host: host.hostname,
        port: host.port,
        username: host.username,
        auth: auth,
      ),
    );

    final state = ref.read(terminalSessionControllerProvider);
    if (!context.mounted) return;
    if (state.status == TerminalStatus.connected) {
      host.lastUsedAt = DateTime.now();
      await repo.upsert(host);
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TerminalPage()),
      );
    } else {
      final message = state.error != null && state.error!.trim().isNotEmpty
          ? loc.errorConnectionFailedWithDetails(state.error!)
          : loc.errorConnectFailed;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Host host) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete host?'),
          content: Text(host.alias.isNotEmpty ? host.alias : host.hostname),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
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
  Widget build(BuildContext context, WidgetRef ref) {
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
            backgroundColor: theme.colorScheme.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => const QuickConnectSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(loc.hostsTitle, style: theme.textTheme.headlineSmall),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.tune),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                cursorColor: theme.colorScheme.onSurface,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: loc.hostsSearchHint,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceVariant,
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: theme.colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: hostsAsync.when(
                  data: (hosts) {
                    if (hosts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceVariant,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: theme.colorScheme.outline),
                              ),
                              child: Icon(Icons.terminal, color: theme.colorScheme.primary),
                            ),
                            const SizedBox(height: 12),
                            Text(loc.hostsEmptyTitle, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 6),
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

                    final items = [...hosts];
                    items.sort((a, b) {
                      final aTime = a.lastUsedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
                      final bTime = b.lastUsedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
                      return bTime.compareTo(aTime);
                    });

                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final host = items[index];
                        return Slidable(
                          key: ValueKey('host-${host.id}'),
                          startActionPane: ActionPane(
                            motion: const DrawerMotion(),
                            children: [
                              SlidableAction(
                                key: Key('host-action-connect-${host.id}'),
                                onPressed: (_) => _connectFromHistory(context, ref, host),
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: theme.colorScheme.onPrimary,
                                icon: Icons.play_arrow_rounded,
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
                              ),
                              SlidableAction(
                                key: Key('host-action-delete-${host.id}'),
                                onPressed: (_) => _confirmDelete(context, ref, host),
                                backgroundColor: theme.colorScheme.error,
                                foregroundColor: theme.colorScheme.onError,
                                icon: Icons.delete,
                              ),
                            ],
                          ),
                          child: GestureDetector(
                            onTap: () => _connectFromHistory(context, ref, host),
                            child: HostCard(
                              alias: host.alias,
                              host: host.hostname,
                              username: host.username,
                              icon: Icons.lan_outlined,
                              groupLabel: host.groupId != null ? groupMap[host.groupId] : null,
                              tagLabels: [
                                for (final tagId in host.tagIds)
                                  if (tagMap[tagId] != null) tagMap[tagId]!,
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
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
}
