# lib/features/terminal/

SSH 会话 + 多连接管理 + 终端 UI。

## 结构
```text
lib/features/terminal/
├── application/              # connections state machine
├── data/                     # SSH adapter + models
└── presentation/             # connections/terminal UI
```

## 去哪找
| 场景 | 位置 | 备注 |
|---|---|---|
| SSH 连接器/环境变量 | `lib/features/terminal/data/ssh_session_manager.dart` | 默认声明 UTF-8 locale + TERM |
| 会话模型 | `lib/features/terminal/data/ssh_session_models.dart` | auth 与 handle 抽象 |
| 多连接状态管理 | `lib/features/terminal/application/connections_manager.dart` | provider 在 `lib/core/di/terminal_providers.dart` |
| 连接页/终端页 UI | `lib/features/terminal/presentation/` | `connections_page.dart`, `terminal_page.dart` |

## UI 组件
- `lib/features/terminal/presentation/session_tab_bar.dart`: 多会话 tab。
- `lib/features/terminal/presentation/keyboard_bar.dart`: 常用按键栏。

## 相关测试
- `test/ssh_session_manager_test.dart`
- `test/connections_manager_test.dart`
- `test/connections_page_test.dart`
- `test/terminal_page_test.dart`

## Gotchas
- `SshSessionManager` 支持注入 `SshConnector`：写单测时别走真实 socket。
- 默认 shell 环境会注入 `LANG/LC_*` 与 `TERM=xterm-256color`：如果远端表现异常，先从这里排查。

## 相关 Provider
- `sshSessionManagerProvider`: `lib/core/di/terminal_providers.dart`
- `connectionsManagerProvider`: `lib/core/di/terminal_providers.dart`

## 约定
- UI 侧尽量不直连底层 SSH：走 `connectionsManagerProvider`。
- 测试 override：从 `sshSessionManagerProvider` 下手最省事。
