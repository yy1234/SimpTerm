import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';
import 'package:simptem/features/settings/presentation/settings_page.dart';
import 'package:simptem/features/terminal/presentation/connections_page.dart';
import 'package:simptem/l10n/app_localizations.dart';

/// Provider that tracks the current bottom-nav tab index so other pages
/// (e.g. hosts list after connecting) can programmatically switch tabs.
final shellTabIndexProvider = StateProvider<int>((ref) => 0);

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final tabIndex = ref.watch(shellTabIndexProvider);
    final connectionCount = ref.watch(
      connectionsManagerProvider.select((s) => s.count),
    );

    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: const [HostsListPage(), ConnectionsPage(), SettingsPage()],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: ClipRRect(
          key: const Key('shell-floating-nav'),
          borderRadius: AppRadius.fullAll,
          child: BackdropFilter(
            key: const Key('shell-floating-nav-blur'),
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: AppRadius.fullAll,
                color: theme.brightness == Brightness.dark
                    ? const Color(0xCC151E35)
                    : Colors.white.withAlpha(230),
                border: Border.all(
                  color: theme.brightness == Brightness.dark
                      ? Colors.white.withAlpha(30)
                      : theme.colorScheme.outlineVariant,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(
                      theme.brightness == Brightness.dark ? 40 : 12,
                    ),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: tabIndex,
                height: 66,
                backgroundColor: Colors.transparent,
                elevation: 0,
                indicatorColor: theme.colorScheme.primary.withAlpha(44),
                onDestinationSelected: (i) {
                  ref.read(shellTabIndexProvider.notifier).state = i;
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.dns_outlined),
                    selectedIcon: const Icon(Icons.dns),
                    label: loc.navHosts,
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: connectionCount > 0,
                      label: Text('$connectionCount'),
                      child: const Icon(Icons.terminal_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: connectionCount > 0,
                      label: Text('$connectionCount'),
                      child: const Icon(Icons.terminal),
                    ),
                    label: loc.navConnections,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: loc.navSettings,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
