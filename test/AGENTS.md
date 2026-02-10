# test/

全部测试都在 `test/`，以 `*_test.dart` 命名。

## 关键文件
- `test/flutter_test_config.dart`: 全局测试入口；`GoogleFonts.config.allowRuntimeFetching = false`（避免网络/不确定性）。
- `test/test_app.dart`: `buildTestApp(...)`，统一包装 `MaterialApp` + l10n + theme +（可选）Provider overrides。

## 常见测试习惯
- 涉及 `SharedPreferences`：用 `SharedPreferences.setMockInitialValues({})` + override `sharedPreferencesProvider`。
- 涉及连接：优先 override `sshSessionManagerProvider`，避免真实网络。
- Widget 包装：优先用 `buildTestApp(child, overrides: [...])`，不要手写 `MaterialApp`/delegate 列表。

## 常用命令
```bash
flutter test
flutter test test/app_smoke_test.dart -v
flutter test test/quick_connect_controller_test.dart -v
flutter test --coverage
```

## 约定
- widget test 里默认 locale 固定 `en`，否则字符串断言会不稳定。

## 常见入口用例
- Shell/导航：`test/app_shell_test.dart`
- Quick Connect：`test/quick_connect_*_test.dart`
- Hosts UI：`test/hosts_*_test.dart`
- Terminal：`test/terminal_page_test.dart` / `test/connections_page_test.dart`

## Gotchas
- `buildTestApp` 在 `overrides` 为空时不会包 `ProviderScope`：如果你的 widget 依赖 provider，记得传 overrides。
