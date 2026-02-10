# lib/

Flutter 应用主体代码。总体是 feature-first：`core/` 放基础设施，`features/` 放业务域。

## 关键入口
- `lib/main.dart`: 初始化 `SharedPreferences`，用 overrides 注入到 `SimpTermApp`。
- `lib/app.dart`: `MaterialApp` + `AppTheme.light/dark` + `AppLocalizations` + `AppShell`。
- `lib/app_shell.dart`: 底部导航壳；`shellTabIndexProvider` 驱动当前 tab。

## 结构
```text
lib/
├── core/                    # 基础设施（DI/settings/security/analytics/theme/widgets）
├── features/                # 业务域（hosts/terminal/...）
├── l10n/                    # ARB + AppLocalizations 生成物
├── main.dart                # app entrypoint
├── app.dart                 # ProviderScope + MaterialApp
└── app_shell.dart           # bottom nav shell
```

## 目录边界
- `lib/core/`: DI、settings、security、analytics、theme、通用 widgets。
- `lib/features/`: hosts/terminal/settings/sftp/snippets/... 各自 `application/data/presentation`（不是每个模块都齐）。
- `lib/l10n/`: ARB + `AppLocalizations` 相关生成物。

## 去哪找
| 主题 | 位置 | 备注 |
|---|---|---|
| Provider 聚合导出 | `lib/core/di/providers.dart` | 尽量只 import 这个 barrel |
| 多语言 key/文案 | `lib/l10n/app_en.arb` + `lib/l10n/app_zh.arb` | 生成物在 `lib/l10n/app_localizations*.dart` |
| Design tokens | `lib/core/theme/design_tokens.dart` | spacing/radius/duration |
| Terminal UI | `lib/features/terminal/presentation/` | 连接页/终端页/键盘栏 |
| Hosts UI | `lib/features/hosts/presentation/` | 列表/表单/卡片/Quick Connect |

## 约定
- 优先从 `lib/core/di/providers.dart` 引入 Provider/Controller（barrel export）。
- `.g.dart` 一律由 `build_runner` 生成；改 model/provider 注解后再生成。
- UI 文案优先走 `AppLocalizations`（已有 `AppShell` 覆盖）。

## 现状提示
- `pubspec.yaml` 里有 `go_router` 依赖，但 `lib/router/` 当前为空；路由目前用 `MaterialApp.home`。
- `bin/` 当前为空；如果你看到 docs 里提到脚本，优先去 `docs/` 或 `third_party/xterm/bin/`。
