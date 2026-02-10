# lib/features/settings/

设置页目前集中在单文件：`settings_page.dart`（体量较大）。

## 结构
```text
lib/features/settings/
└── presentation/
    └── settings_page.dart
```

## 去哪找
- UI：`lib/features/settings/presentation/settings_page.dart`
- 状态：`lib/core/settings/app_settings.dart`
- Provider：`lib/core/di/settings_providers.dart`

## 覆盖范围（当前实现）
- Theme：System / Light / Dark（持久化）。
- Language：en / zh（持久化）。
- 字体：family + size（受测试环境 GoogleFonts 配置影响）。
- Terminal：cursor style / terminal theme（具体选项看页面实现）。

## 相关测试
- `test/settings_page_test.dart`
- `test/app_theme_locale_test.dart`

## 常见改动点
- 新增一个设置项：一般会同时改 `AppSettings`（state + prefs key）+ `settings_page.dart`（UI）+ 测试。
- 如果 UI 里需要文案：先加 ARB key（`lib/l10n/app_en.arb` / `lib/l10n/app_zh.arb`），再跑 `flutter gen-l10n`。

## Gotchas
- 测试环境禁用 GoogleFonts 运行时拉取：不要写依赖真实字体族的断言（见 `test/flutter_test_config.dart`）。
- 文案断言默认用英文 locale（见 `test/test_app.dart` 的默认参数）。

## 关注点
- `MaterialApp.themeMode/locale` 来自 `appSettingsProvider`（见 `lib/app.dart`）。
- 文案使用 `AppLocalizations`（见 `lib/l10n/`）。
