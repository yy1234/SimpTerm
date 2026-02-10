import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/features/settings/presentation/settings_page.dart';
import 'package:simptem/l10n/app_localizations.dart';

void main() {
  testWidgets('profile page shows key visual blocks', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const SettingsPage(),
        ),
      ),
    );

    expect(find.byKey(const Key('profile-gradient-bg')), findsOneWidget);
    expect(find.byKey(const Key('profile-account-tile')), findsOneWidget);
    expect(find.byKey(const Key('profile-promo-card')), findsOneWidget);
    expect(find.byKey(const Key('profile-promo-button')), findsOneWidget);
  });

  testWidgets('profile page routes to secondary settings page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const SettingsPage(),
        ),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('SSH.id'), findsOneWidget);
    expect(find.text('Help & Feedback'), findsOneWidget);
    expect(find.text('Snippets'), findsOneWidget);
    expect(find.text('SFTP Files'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Terminal Theme'), findsOneWidget);
    expect(find.text('Cursor Style'), findsOneWidget);
    expect(
      find.text('Reconnect Attempts', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Reconnect Delay', skipOffstage: false), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });
}
