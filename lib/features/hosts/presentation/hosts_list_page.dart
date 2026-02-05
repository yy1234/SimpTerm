import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';
import 'package:simptem/features/hosts/presentation/widgets/host_card.dart';

class HostsListPage extends ConsumerWidget {
  const HostsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hostsAsync = ref.watch(hostsStreamProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: const Color(0xFF0B1220),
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
                  Text('Hosts', style: theme.textTheme.headlineSmall),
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
                  hintText: 'Search hosts',
                  filled: true,
                  fillColor: const Color(0xFF0B1220),
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF1E293B)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF1E293B)),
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
                                color: const Color(0xFF0B1220),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFF1E293B)),
                              ),
                              child: Icon(Icons.terminal, color: theme.colorScheme.primary),
                            ),
                            const SizedBox(height: 12),
                            Text('No hosts yet', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(
                              'Tap + to connect quickly',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF94A3B8),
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
                        return HostCard(
                          alias: host.alias,
                          host: host.hostname,
                          username: host.username,
                          icon: Icons.lan_outlined,
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text(
                      '加载失败: $error',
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
