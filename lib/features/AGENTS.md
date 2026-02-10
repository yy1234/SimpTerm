# lib/features/

业务域模块集合，整体按“application/data/presentation”分层。

## 结构
```text
lib/features/
└── <feature>/
    ├── application/        # controller/use-case（常含 Riverpod codegen）
    ├── data/               # repository / models（Isar: *.g.dart）
    └── presentation/       # pages/widgets
```

## 模块速览
- `hosts/`: 保存主机、分组/标签、Quick Connect、表单与列表 UI。
- `terminal/`: SSH 会话管理、多连接状态、终端 UI（xterm view）。
- `settings/`: 设置页 UI（当前集中在单个大文件）。
- `sftp/`: SFTP 页面与 gateway。
- `snippets/`: snippet repository + 页面。
- `groups/` + `tags/`: 分组/标签数据模型与仓储。
- `pro/`: IAP/Pro 状态（目前体量很小）。

## 去哪找
| 主题 | 位置 |
|---|---|
| 快速连接流程 | `lib/features/hosts/presentation/quick_connect_sheet.dart` |
| 连接列表/会话切换 | `lib/features/terminal/presentation/connections_page.dart` + `session_tab_bar.dart` |
| SSH 适配层 | `lib/features/terminal/data/ssh_session_manager.dart` |
| SFTP | `lib/features/sftp/presentation/sftp_page.dart` |
| Snippets | `lib/features/snippets/presentation/snippet_page.dart` |

## 约定
- 如果涉及 Isar / Riverpod 注解变更：同步更新/生成 `.g.dart`。
- UI 文案尽量走 `AppLocalizations`；测试里默认 locale 固定为 `en`（见 `test/test_app.dart`）。
