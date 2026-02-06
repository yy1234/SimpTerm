# i18n + Theme Switch Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add English/Chinese localization and Light/Dark/System theme switching with persistence, defaulting to English and System theme.

**Architecture:** Use Flutter gen_l10n (ARB) for localization, and a Riverpod `StateNotifier` backed by `SharedPreferences` for theme/locale settings. UI reads settings via provider and maps all user-facing strings through `AppLocalizations`. Theme colors come from `ColorScheme` to support both light and dark.

**Tech Stack:** Flutter 3+, Riverpod, shared_preferences, Flutter gen_l10n.

## Skills
- @flutter-expert

---

### Task 1: Settings state + persistence

**Files:**
- Create: `lib/core/settings/app_settings.dart`
- Create: `lib/core/di/settings_providers.dart`
- Modify: `lib/core/di/providers.dart`
- Test: `test/app_settings_controller_test.dart`

**Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/settings/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to system theme and english locale', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    expect(controller.state.themeMode, ThemeMode.system);
    expect(controller.state.locale, const Locale('en'));
  });

  test('persists updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    controller.setThemeMode(ThemeMode.dark);
    controller.setLocale(const Locale('zh'));

    expect(prefs.getString('settings.theme_mode'), 'dark');
    expect(prefs.getString('settings.locale'), 'zh');
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/app_settings_controller_test.dart`
Expected: FAIL with missing `AppSettingsController` (or import error).

**Step 3: Write minimal implementation**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'settings.theme_mode';
const _localeKey = 'settings.locale';

class AppSettings {
  final ThemeMode themeMode;
  final Locale locale;

  const AppSettings({required this.themeMode, required this.locale});

  AppSettings copyWith({ThemeMode? themeMode, Locale? locale}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }

  static const AppSettings defaults = AppSettings(
    themeMode: ThemeMode.system,
    locale: Locale('en'),
  );
}

class AppSettingsController extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;

  AppSettingsController(this._prefs) : super(AppSettings.defaults) {
    state = _readSettings();
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setString(_themeKey, mode.name);
  }

  void setLocale(Locale locale) {
    state = state.copyWith(locale: locale);
    _prefs.setString(_localeKey, locale.languageCode);
  }

  AppSettings _readSettings() {
    final rawTheme = _prefs.getString(_themeKey);
    final rawLocale = _prefs.getString(_localeKey);

    return AppSettings(
      themeMode: _parseThemeMode(rawTheme) ?? ThemeMode.system,
      locale: _parseLocale(rawLocale) ?? const Locale('en'),
    );
  }

  ThemeMode? _parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
  }

  Locale? _parseLocale(String? value) {
    return switch (value) {
      'en' => const Locale('en'),
      'zh' => const Locale('zh'),
      _ => null,
    };
  }
}
```

`lib/core/di/settings_providers.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/settings/app_settings.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((_) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final appSettingsProvider = StateNotifierProvider<AppSettingsController, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppSettingsController(prefs);
});
```

Update `lib/core/di/providers.dart` to export `settings_providers.dart`.

**Step 4: Run test to verify it passes**

Run: `flutter test test/app_settings_controller_test.dart`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/core/settings/app_settings.dart lib/core/di/settings_providers.dart lib/core/di/providers.dart test/app_settings_controller_test.dart
git commit -m "feat: add app settings persistence"
```

---

### Task 2: Localization scaffolding (gen_l10n)

**Files:**
- Create: `l10n.yaml`
- Create: `lib/l10n/app_en.arb`
- Create: `lib/l10n/app_zh.arb`
- Modify: `pubspec.yaml`
- Test: `test/localization_smoke_test.dart`

**Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/localization_smoke_test.dart`
Expected: FAIL (missing generated l10n import).

**Step 3: Write minimal implementation**

`pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: any
  shared_preferences: ^2.2.3
```

`flutter` section:
```yaml
flutter:
  generate: true
  uses-material-design: true
```

`l10n.yaml`:
```yaml
arb-dir: lib/l10n
output-dir: lib/gen
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
synthetic-package: false
```

`lib/l10n/app_en.arb` (partial):
```json
{
  "appTitle": "SimpTerm",
  "navHosts": "Hosts",
  "navTerminal": "Terminal",
  "navSettings": "Settings",
  "settingsTitle": "Settings",
  "settingsThemeLabel": "Theme",
  "settingsLanguageLabel": "Language",
  "themeSystem": "System",
  "themeLight": "Light",
  "themeDark": "Dark",
  "languageEnglish": "English",
  "languageChinese": "Chinese",
  "hostsTitle": "Hosts",
  "hostsSearchHint": "Search hosts",
  "hostsEmptyTitle": "No hosts yet",
  "hostsEmptySubtitle": "Tap + to connect quickly",
  "hostsLoadFailed": "Load failed: {error}",
  "quickConnectTitle": "Quick Connect",
  "quickConnectImport": "Import",
  "quickConnectPassword": "Password",
  "quickConnectPrivateKey": "Private Key",
  "quickConnectHostLabel": "Host / IP",
  "quickConnectHostHint": "192.168.0.10",
  "quickConnectUsername": "Username",
  "quickConnectUsernameHint": "root",
  "quickConnectPasswordHint": "Required",
  "quickConnectPrivateKeyHint": "Paste or import private key",
  "quickConnectImportKeyFile": "Import key file",
  "quickConnectPasteKey": "Paste key",
  "quickConnectPassphrase": "Passphrase (optional)",
  "quickConnectPort": "Port",
  "quickConnectSave": "Save",
  "quickConnectConnect": "Connect",
  "quickConnectEnterField": "Enter {label}",
  "terminalTitle": "Terminal",
  "terminalStatusConnected": "Connected",
  "terminalStatusConnecting": "Connecting",
  "terminalStatusError": "Error",
  "terminalStatusDisconnected": "Disconnected",
  "errorClipboardEmpty": "Clipboard is empty",
  "errorInvalidSshCommand": "Invalid SSH command",
  "errorReadKeyFailed": "Failed to read private key",
  "errorIncompleteForm": "Please complete connection info",
  "errorConnectFailed": "Connection failed",
  "errorMissingCredentials": "Missing credentials. Reconnect and enable Save.",
  "errorCorruptCredentials": "Credentials are corrupted. Reconnect.",
  "errorConnectionFailedWithDetails": "Connection failed: {details}"
}
```

`lib/l10n/app_zh.arb` mirrors keys with Chinese values.

**Step 4: Run test to verify it passes**

Run: `flutter test test/localization_smoke_test.dart`
Expected: PASS

**Step 5: Commit**

```bash
git add pubspec.yaml l10n.yaml lib/l10n/app_en.arb lib/l10n/app_zh.arb test/localization_smoke_test.dart
git commit -m "feat: add l10n scaffolding"
```

---

### Task 3: App integration (theme + locale)

**Files:**
- Modify: `lib/main.dart`
- Modify: `lib/app.dart`
- Modify: `lib/core/theme/app_theme.dart`
- Test: `test/app_theme_locale_test.dart`

**Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/app.dart';
import 'package:simptem/core/di/settings_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app uses settings locale and theme', (tester) async {
    SharedPreferences.setMockInitialValues({
      'settings.theme_mode': 'dark',
      'settings.locale': 'zh',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      SimpTermApp(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      ),
    );

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('zh'));
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/app_theme_locale_test.dart`
Expected: FAIL (no overrides support / locale not wired).

**Step 3: Write minimal implementation**

`lib/main.dart`:
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    SimpTermApp(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    ),
  );
}
```

`lib/app.dart`:
```dart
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
```

`lib/core/theme/app_theme.dart`:
- Add `light()` theme with `ColorScheme.fromSeed` and light surface tokens.
- Ensure dark theme uses `surface`, `surfaceVariant`, `outline` tokens to replace hard-coded dark colors.

**Step 4: Run test to verify it passes**

Run: `flutter test test/app_theme_locale_test.dart`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/main.dart lib/app.dart lib/core/theme/app_theme.dart test/app_theme_locale_test.dart
git commit -m "feat: wire settings into app theme and locale"
```

---

### Task 4: Settings UI (theme + language)

**Files:**
- Modify: `lib/features/settings/presentation/settings_page.dart`
- Test: `test/settings_page_test.dart`

**Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/features/settings/presentation/settings_page.dart';

void main() {
  testWidgets('settings shows theme and language controls', (tester) async {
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

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });
}
```

**Step 2: Run test to verify it fails**

Run: `flutter test test/settings_page_test.dart`
Expected: FAIL (UI not updated).

**Step 3: Write minimal implementation**

- Replace `SettingsPage` with a `ConsumerWidget` that renders:
  - Title and section headers using `AppLocalizations`.
  - `SegmentedButton<ThemeMode>` for System/Light/Dark.
  - `SegmentedButton<Locale>` for English/Chinese.
- Wire to `appSettingsProvider` with `setThemeMode` and `setLocale`.

**Step 4: Run test to verify it passes**

Run: `flutter test test/settings_page_test.dart`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/settings/presentation/settings_page.dart test/settings_page_test.dart
git commit -m "feat: add settings controls for theme and language"
```

---

### Task 5: Localize strings + theme token cleanup

**Files:**
- Modify: `lib/app_shell.dart`
- Modify: `lib/features/hosts/presentation/hosts_list_page.dart`
- Modify: `lib/features/hosts/presentation/quick_connect_sheet.dart`
- Modify: `lib/features/hosts/presentation/widgets/host_card.dart`
- Modify: `lib/features/terminal/presentation/terminal_page.dart`
- Modify: `lib/features/terminal/presentation/keyboard_bar.dart`
- Modify: `lib/features/hosts/application/quick_connect_controller.dart`
- Modify: `lib/features/terminal/application/terminal_session_controller.dart`
- Tests: update any of
  - `test/app_shell_test.dart`
  - `test/hosts_list_test.dart`
  - `test/hosts_ui_test.dart`
  - `test/hosts_search_field_style_test.dart`
  - `test/quick_connect_*_test.dart`
  - `test/terminal_page_test.dart`
  - `test/theme_text_color_test.dart`

**Step 1: Write the failing test**

- Add a shared test helper `test/test_app.dart` that wraps widgets with localizations and theme:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

Widget buildTestApp(Widget child, {Locale? locale, ThemeMode? themeMode}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale ?? const Locale('en'),
    theme: ThemeData.light(),
    darkTheme: ThemeData.dark(),
    themeMode: themeMode ?? ThemeMode.system,
    home: child,
  );
}
```

- Update `test/app_shell_test.dart` to use `buildTestApp` and still expect English labels.

**Step 2: Run test to verify it fails**

Run: `flutter test test/app_shell_test.dart`
Expected: FAIL until labels are localized and tests use l10n.

**Step 3: Write minimal implementation**

- Replace user-facing strings with `AppLocalizations` in each UI file.
- Change hard-coded colors to `Theme.of(context).colorScheme` tokens (surface, surfaceVariant, outline, onSurface, primary).
- Refactor error messaging:
  - Introduce `enum QuickConnectError` in `quick_connect_controller.dart` and store error code instead of raw text.
  - Map error code to localized message in `QuickConnectSheet` using `AppLocalizations`.
  - In `TerminalSessionController`, keep raw error details but use a localized fallback message in UI (`errorConnectionFailedWithDetails`).
- Update tests to wrap widgets with `buildTestApp` and assert English strings.

**Step 4: Run test to verify it passes**

Run: `flutter test`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/app_shell.dart lib/features/hosts/presentation/hosts_list_page.dart lib/features/hosts/presentation/quick_connect_sheet.dart lib/features/hosts/presentation/widgets/host_card.dart lib/features/terminal/presentation/terminal_page.dart lib/features/terminal/presentation/keyboard_bar.dart lib/features/hosts/application/quick_connect_controller.dart lib/features/terminal/application/terminal_session_controller.dart test/test_app.dart test/app_shell_test.dart test/hosts_list_test.dart test/hosts_ui_test.dart test/hosts_search_field_style_test.dart test/quick_connect_*_test.dart test/terminal_page_test.dart test/theme_text_color_test.dart
git commit -m "feat: localize UI and align colors with theme"
```

---

## Final verification
Run: `flutter test`
Expected: PASS

## Notes
- If any tests reference specific English strings, keep locale forced to `Locale('en')` in test helpers.
- Keep ARB keys consistent across locales to avoid build failures.
