import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/l10n/app_localizations.dart';

void main() {
  testWidgets('localizations resolve english strings', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Text(AppLocalizations.of(context)!.settingsTitle),
        ),
      ),
    );

    expect(find.text('Settings'), findsOneWidget);
  });
}
