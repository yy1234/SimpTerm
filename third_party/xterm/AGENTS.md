# third_party/xterm/

本仓库 vendored 的 `xterm` 包：`pubspec.yaml` 通过 `dependency_overrides` 指向这里。

## 你需要知道的点
- `analysis_options.yaml` 把 `third_party/**` 排除在 analyzer 外：改这里不会被 `flutter analyze` 兜底。
- 这里更像“上游源码镜像 + 本地补丁”：改动要谨慎、尽量小，避免和上游彻底分叉。

## 和主 App 的关系
- 主工程依赖 `xterm: ^4.0.0`，但实际解析到本地路径 `third_party/xterm`。
- 终端渲染/键盘输入/缓冲区等底层问题，很多时候需要在这里定位。

## 入口与用法
- Bench：`third_party/xterm/bin/xterm_bench.dart`
- Dump：`third_party/xterm/bin/xterm_dump.dart`
- Example App：`third_party/xterm/example/lib/main.dart`

## 常用命令
```bash
dart run third_party/xterm/bin/xterm_bench.dart
dart run third_party/xterm/bin/xterm_dump.dart
flutter run -t third_party/xterm/example/lib/main.dart
```

## 测试/校验（可选）
```bash
# 在包目录下跑（更贴合 Dart package 预期）
cd third_party/xterm && dart test
```

## 代码重心
- 核心解析/缓冲区/输入：`third_party/xterm/lib/src/core/`
- 渲染：`third_party/xterm/lib/src/ui/`
- 工具：`third_party/xterm/lib/src/utils/`
