# lib/core/

跨 feature 的基础设施层。这里的东西一般不依赖具体业务页面；业务通过 Provider 注入使用。

## 结构
```text
lib/core/
├── di/                     # providers + 可测试 override
├── settings/               # theme/locale 等持久化
├── security/               # 加密/凭据存储
├── analytics/              # 埋点 + activation metrics
├── theme/                  # design tokens + ThemeData
└── widgets/                # 通用 UI 组件
```

## 去哪找
| 主题 | 位置 | 备注 |
|---|---|---|
| DI / providers | `lib/core/di/` | 连接/设置/安全等 provider 定义 |
| Settings（ThemeMode/Locale） | `lib/core/settings/app_settings.dart` | `SharedPreferences` 持久化 |
| Theme tokens | `lib/core/theme/design_tokens.dart` | spacing/radius/duration/insets |
| ThemeData | `lib/core/theme/app_theme.dart` | M3 + ColorScheme；字体受测试配置影响 |
| 安全/加密/凭据 | `lib/core/security/` | 加密与存储抽象 |
| 埋点/指标 | `lib/core/analytics/` | failures 不阻塞主流程 |
| 通用组件 | `lib/core/widgets/` | AppCard/TextField/StatusIndicator |

## 关键约定
- 埋点：优先用 `AnalyticsEventType`（避免散落字符串事件名），`HttpAppAnalytics` 明确吞异常。
- 指标：`ActivationMetrics` 在 `FLUTTER_TEST` 下走内存实现（不依赖 prefs）。
- 主题字体：`AppTheme` 会根据 `GoogleFonts.config.allowRuntimeFetching` 决定是否启用 IBM Plex Sans。

## 高频改动点
- 新增 provider：放在 `lib/core/di/*_providers.dart`，并在 `lib/core/di/providers.dart` 里 re-export。
- 新增 settings 字段：改 `lib/core/settings/app_settings.dart` 的 state + prefs key，并补对应测试。

## 环境变量（可选）
- `SIMPTERM_ANALYTICS_ENDPOINT`: 非空且可解析为带 scheme 的 URI 才会启用 HTTP sender。
- `SIMPTERM_ANALYTICS_API_KEY`: 可选 Bearer token。

## 约定
- `analysis_options.yaml` 排除 `third_party/**`，但 `core/` 必须保持 `flutter analyze` 干净。
- 测试环境对字体有特殊配置（见 `test/flutter_test_config.dart`）。
