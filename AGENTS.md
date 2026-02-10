# SimpTerm Knowledge Base

本仓库是 Flutter (Dart) 跨平台应用：SSH 连接 + xterm 终端渲染 + 主机/分组/标签管理，附带 SFTP、Snippet、Pro 状态等模块。

Generated: 2026-02-09 (local)

## 结构速览
```text
./
├── lib/                         # App 源码（feature-first）
│   ├── main.dart                # 入口：初始化 SharedPreferences 并注入 Provider overrides
│   ├── app.dart                 # MaterialApp + 主题/本地化/设置
│   ├── app_shell.dart           # 底部导航壳（Hosts / Connections / Settings）
│   ├── core/                    # 基础设施：DI/analytics/security/settings/theme/widgets
│   ├── features/                # 业务域：hosts/terminal/settings/sftp/snippets/...
│   └── l10n/                    # ARB + 生成的本地化代码（AppLocalizations）
├── test/                        # flutter_test；大量 widget/unit tests
├── docs/                        # 实现记录/计划（常含可执行的验证命令）
├── third_party/xterm/            # vendored xterm 包（pubspec dependency_overrides 指向这里）
├── android/ ios/ macos/ linux/ windows/ web/  # 平台 runner
├── pubspec.yaml                 # 依赖与 codegen（Riverpod/Isar）
├── analysis_options.yaml         # flutter_lints；排除 third_party/**
└── l10n.yaml                    # gen-l10n 配置（lib/l10n/*.arb -> AppLocalizations）
```

## 去哪找（按任务）
| 你要做什么 | 位置 | 备注 |
|---|---|---|
| App 启动/注入依赖 | `lib/main.dart` | 覆盖 `sharedPreferencesProvider` |
| App 主题/本地化/设置接入 | `lib/app.dart` | `MaterialApp(themeMode/locale)` 来自 `appSettingsProvider` |
| 主界面导航与 Tab 状态 | `lib/app_shell.dart` | `shellTabIndexProvider` + `IndexedStack` |
| Provider/DI 总入口 | `lib/core/di/providers.dart` | barrel export（别到处乱 import provider 文件） |
| Settings 持久化 | `lib/core/settings/app_settings.dart` + `lib/core/di/settings_providers.dart` | `SharedPreferences` 驱动 |
| Hosts（CRUD/表单/列表） | `lib/features/hosts/` | Isar model 在 `data/models`，有 `.g.dart` |
| Terminal（连接/会话/UI） | `lib/features/terminal/` | SSH 在 `data/ssh_session_manager.dart`；多会话状态在 `application` |
| 安全/加密/凭据 | `lib/core/security/` | 结合 `flutter_secure_storage` 与 `cryptography` |
| 埋点/激活指标 | `lib/core/analytics/` | failures 不应阻塞主流程 |
| 本地化资源 | `lib/l10n/*.arb` + `l10n.yaml` | 生成物在 `lib/l10n/app_localizations*.dart` |
| 测试封装/全局测试配置 | `test/test_app.dart` + `test/flutter_test_config.dart` | 禁止 GoogleFonts 运行时拉取 |

## 项目约定（只列偏离“默认 Flutter”之处）
- `analysis_options.yaml` 排除 `third_party/**`：`flutter analyze` 不会 lint vendored 代码。
- Riverpod/Isar 大量 codegen：`.g.dart` 由 `build_runner` 生成。
- `sharedPreferencesProvider` 设计为“必须 override”（否则抛 `UnimplementedError`）。
- 字体：`AppTheme` 在允许时使用 GoogleFonts 的 IBM Plex Sans；测试环境全局禁用运行时 fetching。
- `pubspec.yaml` 使用 `dependency_overrides` 把 `xterm` 指到 `third_party/xterm`。

## 反模式（本项目明确踩雷点）
- 修改任何 `*.g.dart`：文件头有 `GENERATED CODE - DO NOT MODIFY BY HAND`。
- 在测试里依赖真实 `SharedPreferences` 初始化：优先用 mock/override（见 `test/*` 与 `ActivationMetrics` 的内存实现）。
- 连接相关 provider 绕过 `sshSessionManagerProvider`：会让测试 override 变困难（见 `lib/core/di/terminal_providers.dart`）。
- 让埋点失败影响主链路：`HttpAppAnalytics.track` 明确吞异常（见 `lib/core/analytics/app_analytics.dart`）。

## 常用命令
```bash
flutter pub get

# codegen（Isar / Riverpod）
dart run build_runner build --delete-conflicting-outputs

# i18n 生成（也可能被 build/run 隐式触发）
flutter gen-l10n

flutter analyze
flutter test
flutter run
```

## 子 AGENTS
- `lib/AGENTS.md`
- `lib/core/AGENTS.md`
- `lib/core/di/AGENTS.md`
- `lib/features/AGENTS.md`
- `lib/features/hosts/AGENTS.md`
- `lib/features/terminal/AGENTS.md`
- `lib/features/settings/AGENTS.md`
- `test/AGENTS.md`
- `third_party/xterm/AGENTS.md`
- `third_party/xterm/lib/AGENTS.md`
- `third_party/xterm/example/AGENTS.md`
