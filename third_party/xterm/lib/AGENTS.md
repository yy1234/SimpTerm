# third_party/xterm/lib/

`xterm` 包对外暴露 API 的入口层（re-export + facade）。

这里的目标是提供稳定的 public surface，避免上层到处依赖 `src/` 内部实现细节。

## 去哪找
- 主要入口：`third_party/xterm/lib/xterm.dart`
- 终端视图：`third_party/xterm/lib/terminal_view.dart`
- 终端实现：`third_party/xterm/lib/src/terminal.dart`

## 其他入口文件
- `third_party/xterm/lib/ui.dart`: UI 相关 re-export。
- `third_party/xterm/lib/utils.dart`: utils re-export。
- `third_party/xterm/lib/core.dart`: core re-export。
- `third_party/xterm/lib/zmodem.dart`: ZMODEM 相关 API（如果主工程用到文件传输/协议扩展，优先从这里入手）。

## 典型依赖方向
- `terminal_view.dart` 依赖 `src/terminal.dart`（终端逻辑）与渲染层。
- `xterm.dart` 作为总入口做聚合 re-export，便于上层只 import 一个文件。

## 和主工程的集成点
- 主工程通过 pubspec override 使用这里的实现：`pubspec.yaml` 的 `dependency_overrides.xterm`。
- 如果你在主工程看到奇怪的渲染/按键行为，通常需要沿 `TerminalView -> Terminal -> core/*` 路径往下查。

## 变更策略
- 先用 `third_party/xterm/example/` 复现，再改 `lib/src/`，最后回主工程验证。

## 约定
- 优先通过 `lib/*.dart` 的公开 API 使用，不要从 app 直接 import `src/` 深层路径（除非确实需要补丁）。
