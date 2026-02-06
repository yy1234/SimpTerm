import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/app_shell.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/theme/app_theme.dart';
import 'package:simptem/l10n/app_localizations.dart';

class SimpTermApp extends StatelessWidget {
  final List<Override> overrides;

  const SimpTermApp({super.key, this.overrides = const []});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(appSettingsProvider);
          return MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
