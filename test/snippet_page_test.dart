import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/snippets/presentation/snippet_page.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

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

class _SpySnippetCommandSender extends SnippetCommandSender {
  String? lastCommand;

  @override
  void send(String command) {
    lastCommand = command;
  }
}

void main() {
  testWidgets('snippet page shows empty state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const SnippetPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('snippet-empty')), findsOneWidget);
  });

  testWidgets('snippet page supports category and search filtering', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final sender = _SpySnippetCommandSender();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sshSessionManagerProvider.overrideWithValue(_FakeSshManager()),
        snippetCommandSenderProvider.overrideWithValue(sender),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(connectionsManagerProvider.notifier)
        .connect(
          host: '10.0.0.30',
          port: 22,
          username: 'dev',
          auth: const SshAuth.password('secret'),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildTestApp(const SnippetPage()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> addSnippet({
      required String name,
      required String command,
      required String category,
    }) async {
      await tester.tap(find.byKey(const Key('snippet-add-button')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('snippet-form-name')), name);
      await tester.enterText(
        find.byKey(const Key('snippet-form-command')),
        command,
      );
      await tester.enterText(
        find.byKey(const Key('snippet-form-category')),
        category,
      );
      await tester.tap(find.byKey(const Key('snippet-form-save')));
      await tester.pumpAndSettle();
    }

    await addSnippet(name: 'List files', command: 'ls -la', category: 'ops');
    await addSnippet(name: 'Print pwd', command: 'pwd', category: 'basic');

    expect(find.text('List files'), findsOneWidget);
    expect(find.text('Print pwd'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('snippet-search-input')),
      'pwd',
    );
    await tester.pumpAndSettle();

    expect(find.text('Print pwd'), findsOneWidget);
    expect(find.text('List files'), findsNothing);

    await tester.enterText(find.byKey(const Key('snippet-search-input')), '');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('snippet-category-filter-ops')));
    await tester.pumpAndSettle();

    expect(find.text('List files'), findsOneWidget);
    expect(find.text('Print pwd'), findsNothing);

    await tester.tap(find.byKey(const Key('snippet-run-button')));
    await tester.pumpAndSettle();

    expect(sender.lastCommand, 'ls -la');
  });
}
