import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/core/theme/terminal_theme.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';
import 'package:simptem/features/terminal/application/connections_manager.dart';
import 'package:simptem/features/terminal/presentation/connections_page.dart';
import 'package:xterm/xterm.dart';

import 'test_app.dart';

class _FakeSshManager implements TerminalSessionManager {
  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    return SshSessionHandle.connected();
  }
}

class _RecoveringSshManager implements TerminalSessionManager {
  int connectCount = 0;

  @override
  Future<SshSessionHandle> connect({
    required String host,
    required int port,
    required String username,
    required SshAuth auth,
  }) async {
    connectCount += 1;
    if (connectCount == 1) {
      throw Exception('initial connect failed');
    }
    return SshSessionHandle.connected();
  }
}

void main() {
  testWidgets('connections page shows empty state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    expect(find.text('No active connections'), findsOneWidget);
  });

  testWidgets('connections page applies global terminal appearance settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.terminal_theme_id': 'dracula',
      'settings.terminal_font_size': 18.0,
      'settings.terminal_cursor_style': 'bar',
    });
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.8',
          port: 22,
          username: 'root',
          auth: const SshAuth.password('secret'),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pump();

    final terminalView = tester.widget<TerminalView>(find.byType(TerminalView));

    expect(find.byKey(const Key('terminal-command-input')), findsNothing);
    expect(find.byKey(const Key('terminal-command-send')), findsNothing);
    expect(terminalView.keyboardType, TextInputType.text);
    expect(terminalView.inputAction, TextInputAction.send);
    expect(terminalView.cursorType, TerminalCursorType.verticalBar);
    expect(terminalView.textStyle.fontSize, 18.0);
    expect(terminalView.textStyle.height, 1.0);
    expect(
      terminalView.theme.background,
      AppTerminalTheme.dracula.data.background,
    );
  });

  testWidgets('connections page prefers host-level appearance overrides', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.terminal_theme_id': 'dracula',
      'settings.terminal_font_size': 18.0,
      'settings.terminal_cursor_style': 'bar',
    });
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.9',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
          terminalThemeIdOverride: 'nord',
          terminalFontSizeOverride: 12,
          terminalCursorStyleOverride: 'underline',
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pump();

    final terminalView = tester.widget<TerminalView>(find.byType(TerminalView));

    expect(terminalView.cursorType, TerminalCursorType.underline);
    expect(terminalView.textStyle.fontSize, 12);
    expect(terminalView.textStyle.height, 1.0);
    expect(
      terminalView.theme.background,
      AppTerminalTheme.nord.data.background,
    );
  });

  testWidgets('quick picker shows current summary and recent themes first', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.terminal_theme_id': 'dracula',
      'settings.terminal_font_size': 14.0,
      'settings.terminal_cursor_style': 'block',
      'settings.terminal_recent_theme_ids': ['one_dark', 'nord'],
    });
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.20',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('terminal-theme-quick-button')));
    await tester.pumpAndSettle();

    final themeSummary = tester.widget<Text>(
      find.byKey(const Key('quick-summary-theme-value')),
    );
    final fontSummary = tester.widget<Text>(
      find.byKey(const Key('quick-summary-font-value')),
    );
    final cursorSummary = tester.widget<Text>(
      find.byKey(const Key('quick-summary-cursor-value')),
    );

    expect(themeSummary.data, contains('Dracula'));
    expect(fontSummary.data, contains('14'));
    expect(cursorSummary.data, contains('Block'));

    final oneDarkDy = tester
        .getTopLeft(
          find.byKey(
            const Key('quick-theme-option-one_dark'),
            skipOffstage: false,
          ),
        )
        .dy;
    final defaultDarkDy = tester
        .getTopLeft(
          find.byKey(
            const Key('quick-theme-option-default_dark'),
            skipOffstage: false,
          ),
        )
        .dy;

    expect(oneDarkDy, lessThan(defaultDarkDy));
  });

  testWidgets(
    'video-style controls toggle keyboard mode and open session switcher',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(connectionsManagerProvider.notifier)
          .connect(
            host: '10.0.0.10',
            port: 22,
            username: 'dev',
            auth: const SshAuth.password('secret'),
          );
      await container
          .read(connectionsManagerProvider.notifier)
          .connect(
            host: '10.0.0.11',
            port: 22,
            username: 'dev',
            auth: const SshAuth.password('secret'),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildTestApp(const ConnectionsPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('terminal-connection-chip')), findsOneWidget);
      expect(find.byKey(const Key('terminal-mode-toggle')), findsOneWidget);

      await tester.tap(find.byKey(const Key('terminal-mode-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('ABC'), findsOneWidget);

      await tester.tap(find.byKey(const Key('terminal-connection-chip')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('terminal-session-switcher-sheet')),
        findsOneWidget,
      );
      expect(find.text('dev@10.0.0.10'), findsWidgets);
      expect(find.text('dev@10.0.0.11'), findsWidgets);
    },
  );

  testWidgets('reconnect button retries failed connection', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final recoveringManager = _RecoveringSshManager();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(recoveringManager),
      ],
    );
    addTearDown(container.dispose);

    final firstOk = await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.99',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );
    expect(firstOk, isFalse);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('terminal-reconnect-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('terminal-reconnect-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(recoveringManager.connectCount, 2);
    expect(
      container.read(connectionsManagerProvider).activeConnection?.status,
      TerminalConnectionStatus.connected,
    );
  });

  testWidgets('error snackbar supports one-tap reconnect', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final recoveringManager = _RecoveringSshManager();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(recoveringManager),
      ],
    );
    addTearDown(container.dispose);

    final firstOk = await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.199',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );
    expect(firstOk, isFalse);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('initial connect failed'), findsWidgets);
    expect(find.text('Reconnect'), findsOneWidget);

    await tester.tap(find.text('Reconnect'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(recoveringManager.connectCount, 2);
    expect(
      container.read(connectionsManagerProvider).activeConnection?.status,
      TerminalConnectionStatus.connected,
    );
  });

  testWidgets('quick appearance switch updates terminal and persists to host', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.terminal_theme_id': 'dracula',
      'settings.terminal_font_size': 14.0,
      'settings.terminal_cursor_style': 'block',
    });
    final prefs = await SharedPreferences.getInstance();

    final hostRepo = InMemoryHostRepository();
    final savedHost = Host()
      ..alias = 'Ubuntu VM'
      ..hostname = '10.0.0.10'
      ..port = 22
      ..username = 'dev'
      ..authType = 'password';
    await hostRepo.upsert(savedHost);

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        hostRepositoryProvider.overrideWithValue(hostRepo),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.10',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('terminal-theme-quick-button')));
    await tester.pumpAndSettle();

    final themeNordOption = find.byKey(
      const Key('quick-theme-option-nord'),
      skipOffstage: false,
    );
    await tester.scrollUntilVisible(
      themeNordOption,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final themeNordTile = tester.widget<ListTile>(themeNordOption);
    themeNordTile.onTap!.call();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('terminal-theme-quick-button')));
    await tester.pumpAndSettle();

    final fontOption = find.byKey(
      const Key('quick-font-option-18'),
      skipOffstage: false,
    );
    await tester.scrollUntilVisible(
      fontOption,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final fontTile = tester.widget<ListTile>(fontOption);
    fontTile.onTap!.call();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('terminal-theme-quick-button')));
    await tester.pumpAndSettle();

    final cursorOption = find.byKey(
      const Key('quick-cursor-option-bar'),
      skipOffstage: false,
    );
    await tester.scrollUntilVisible(
      cursorOption,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final cursorTile = tester.widget<ListTile>(cursorOption);
    cursorTile.onTap!.call();
    await tester.pumpAndSettle();

    final terminalView = tester.widget<TerminalView>(find.byType(TerminalView));
    expect(
      terminalView.theme.background,
      AppTerminalTheme.nord.data.background,
    );
    expect(terminalView.textStyle.fontSize, 18);
    expect(terminalView.cursorType, TerminalCursorType.verticalBar);

    final hosts = await hostRepo.getAll();
    expect(hosts, isNotEmpty);
    expect(hosts.first.terminalThemeIdOverride, 'nord');
    expect(hosts.first.terminalFontSizeOverride, 18);
    expect(hosts.first.terminalCursorStyleOverride, 'bar');
  });

  testWidgets('composing text moves caret after preedit text', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.10',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const ConnectionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TerminalView));
    await tester.pump(const Duration(milliseconds: 200));

    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    const composing = '哈哈哈';
    binding.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: composing,
        selection: TextSelection.collapsed(offset: composing.length),
        composing: TextRange(start: 0, end: composing.length),
      ),
    );
    await tester.pump();

    final terminalViewState = tester.state<TerminalViewState>(
      find.byType(TerminalView),
    );
    final withComposing = terminalViewState.globalEditableCaretRect.left;

    binding.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
        composing: TextRange.empty,
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    final withoutComposing = terminalViewState.globalEditableCaretRect.left;
    expect(withComposing, greaterThan(withoutComposing));
  });
}
