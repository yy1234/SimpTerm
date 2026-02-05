# SimpTerm i18n + Theme Switch Design

Date: 2026-02-06

## Overview
Add app localization (English + Simplified Chinese) and theme switching (Light/Dark/System) with persistence. Default language is English. Theme defaults to follow system. Use Flutter's official `gen_l10n` with ARB files and `shared_preferences` for settings persistence.

## Goals
- Support English (default) and Simplified Chinese.
- Provide theme modes: Light, Dark, System.
- Persist user selections across app restarts.
- Replace hard-coded theme colors with `ColorScheme` tokens for adaptive theming.

## Non-goals
- Dynamic runtime language detection or more locales.
- Theming of terminal output (xterm theme) beyond existing layout colors.
- Complex settings UI beyond basic controls.

## Current State
- `MaterialApp` uses only a dark theme (`AppTheme.dark()`).
- Hard-coded colors are used in multiple screens (dark-only styling).
- String literals are embedded in widgets.
- No localization or persistent settings layer.

## Proposed Architecture
### Localization
- Use Flutter `gen_l10n` with ARB files:
  - `lib/l10n/app_en.arb`
  - `lib/l10n/app_zh.arb`
- Enable generation via `l10n.yaml` and `flutter: generate: true`.
- Add `flutter_localizations` and `intl` dependencies.
- `MaterialApp` will include:
  - `localizationsDelegates`
  - `supportedLocales`
  - `locale` (from settings; default `Locale('en')`)
  - `onGenerateTitle`

### Theme
- Extend `AppTheme` with `light()` and `dark()`.
- Use `MaterialApp` `theme`, `darkTheme`, `themeMode`.
- Replace hard-coded dark colors with `colorScheme.surface`, `surfaceVariant`, `outline`, etc.

### Settings State
- Create `AppSettingsController` (Riverpod `StateNotifier`).
- Persist `themeMode` and `locale` using `shared_preferences`.
- Default values on missing or invalid stored data:
  - Theme: `ThemeMode.system`
  - Locale: `Locale('en')`

## Data Model
Stored keys in `SharedPreferences`:
- `settings.theme_mode`: `system` | `light` | `dark`
- `settings.locale`: `en` | `zh`

## UI Changes
- Settings page:
  - Theme selection: radio or segmented control for System / Light / Dark.
  - Language selection: radio or segmented control for English / 中文.
- App shell navigation labels and all user-visible strings moved to localizations.
- Replace UI hard-coded colors in:
  - Hosts list, quick connect sheet, terminal page, keyboard bar (if applicable).

## Error Handling and Fallbacks
- If stored values are missing or unrecognized, fallback to defaults.
- ARB keys must exist in both locales to avoid runtime issues.

## Testing
- Unit test:
  - `AppSettingsController` default values and encode/decode logic.
- Widget test:
  - Verify `MaterialApp` reflects selected `themeMode` and `locale` after updates.

## Rollout Notes
- Regenerate localization (`flutter gen-l10n`) via normal build pipeline.
- Verify UI contrast in light theme after replacing hard-coded colors.

## Open Questions
- None at this time.
