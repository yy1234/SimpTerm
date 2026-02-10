# third_party/xterm/example/

独立的 Flutter 示例应用，用于验证/调试 xterm 行为。

## 运行
```bash
flutter run -t third_party/xterm/example/lib/main.dart
```

## 位置
- app 入口：`third_party/xterm/example/lib/main.dart`

## 结构
```text
third_party/xterm/example/
├── lib/                      # example app code
├── test/                     # example tests（如果有）
└── android/ ios/ macos/ linux/ windows/ web/  # 平台 runner（示例自身也可独立跑）
```

## 测试（可选）
```bash
cd third_party/xterm/example && flutter test
```

## 适用场景
- 复现渲染/键盘/缓冲区 bug（比在主 App 里剥离更快）。
- 验证你在 `third_party/xterm/lib/src/` 的改动是否符合预期。

## 小提示
- 如果你只想看 xterm 行为，不想被主 App 的状态管理/主题干扰，优先用这个 example。
- 要对比主工程集成方式：去看 `lib/features/terminal/presentation/terminal_page.dart`。

## Gotchas
- 记住这是一个独立 app：它的依赖/资产/主题不等同于主工程。
