import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/theme/app_theme.dart';
import 'package:simptem/l10n/app_localizations.dart';

/// Wraps a widget with MaterialApp + l10n + theme + ProviderScope for tests.
Widget buildTestApp(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.system,
  ThemeData? theme,
  ThemeData? darkTheme,
  List<Override> overrides = const [],
}) {
  final app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    theme: theme ?? AppTheme.light(),
    darkTheme: darkTheme ?? AppTheme.dark(),
    themeMode: themeMode,
    home: child,
  );

  if (overrides.isNotEmpty) {
    return ProviderScope(overrides: overrides, child: app);
  }
  return app;
}
