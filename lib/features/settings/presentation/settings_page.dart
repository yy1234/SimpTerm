import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/l10n/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(loc.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(loc.settingsThemeLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(value: ThemeMode.system, label: Text(loc.themeSystem)),
              ButtonSegment(value: ThemeMode.light, label: Text(loc.themeLight)),
              ButtonSegment(value: ThemeMode.dark, label: Text(loc.themeDark)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (value) {
              controller.setThemeMode(value.first);
            },
          ),
          const SizedBox(height: 24),
          Text(loc.settingsLanguageLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Locale>(
            segments: [
              ButtonSegment(value: const Locale('en'), label: Text(loc.languageEnglish)),
              ButtonSegment(value: const Locale('zh'), label: Text(loc.languageChinese)),
            ],
            selected: {settings.locale},
            onSelectionChanged: (value) {
              controller.setLocale(value.first);
            },
          ),
        ],
      ),
    );
  }
}
