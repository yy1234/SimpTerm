import 'package:flutter/material.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';
import 'package:simptem/features/settings/presentation/settings_page.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';
import 'package:simptem/l10n/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final _pages = const [
    HostsListPage(),
    TerminalPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.storage), label: loc.navHosts),
          NavigationDestination(icon: const Icon(Icons.terminal), label: loc.navTerminal),
          NavigationDestination(icon: const Icon(Icons.settings), label: loc.navSettings),
        ],
      ),
    );
  }
}
