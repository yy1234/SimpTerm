import 'package:flutter/material.dart';
import 'package:simptem/l10n/app_localizations.dart';

Widget buildTestApp(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.system,
  ThemeData? theme,
  ThemeData? darkTheme,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    theme: theme ?? ThemeData.light(),
    darkTheme: darkTheme ?? ThemeData.dark(),
    themeMode: themeMode,
    home: child,
  );
}
