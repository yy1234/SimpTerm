# Quick Connect + Terminal MVP Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 实现 Termius 风格的 Hosts UI + Quick Connect 底部表单 + 密码 SSH 连接到用户电脑，并在 Terminal 页显示会话。

**Architecture:** 保持 Clean Architecture/Feature‑first；UI 通过 Riverpod providers；Quick Connect 控制器负责校验与连接动作；SSH 连接走 dartssh2，终端渲染用 xterm。

**Tech Stack:** Flutter (stable), Dart, Riverpod (codegen), go_router, dartssh2, xterm, google_fonts.

---

## Task 0: 依赖与主题基线

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/core/theme/app_theme.dart`
- Modify: `lib/app.dart`
- Test: `test/theme_test.dart`

**Step 1: 写失败测试**

```dart
// test/theme_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/theme/app_theme.dart';

void main() {
  test('app dark theme primary color', () {
    final theme = AppTheme.dark();
    expect(theme.colorScheme.primary, const Color(0xFF3B82F6));
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/theme_test.dart -v`
Expected: FAIL (AppTheme 未定义)

**Step 3: 最小实现**

```dart
// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData dark() {
    const seed = Color(0xFF3B82F6);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      background: const Color(0xFF0F172A),
      surface: const Color(0xFF111827),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      textTheme: GoogleFonts.ibmPlexSansTextTheme(),
    );
  }
}
```

并在 `lib/app.dart` 中引入主题：

```dart
return MaterialApp(
  theme: AppTheme.dark(),
  home: const AppShell(),
);
```

**Step 4: 运行测试，确认通过**

Run: `flutter test test/theme_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add pubspec.yaml lib/core/theme/app_theme.dart lib/app.dart test/theme_test.dart
git commit -m "feat: add app dark theme"
```

---

## Task 1: 底部导航 AppShell

**Files:**
- Create: `lib/app_shell.dart`
- Modify: `lib/app.dart`
- Test: `test/app_shell_test.dart`

**Step 1: 写失败测试**

```dart
// test/app_shell_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/app_shell.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('bottom nav has Hosts/Terminal/Settings', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppShell()));
    expect(find.text('Hosts'), findsOneWidget);
    expect(find.text('Terminal'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/app_shell_test.dart -v`
Expected: FAIL (AppShell 未定义)

**Step 3: 最小实现**

```dart
// lib/app_shell.dart
import 'package:flutter/material.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';
import 'package:simptem/features/settings/presentation/settings_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final _pages = const [
    HostsListPage(),
    TerminalPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storage), label: 'Hosts'),
          NavigationDestination(icon: Icon(Icons.terminal), label: 'Terminal'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
```

**Step 4: 运行测试，确认通过**

Run: `flutter test test/app_shell_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/app_shell.dart lib/app.dart test/app_shell_test.dart
git commit -m "feat: add app shell with bottom nav"
```

---

## Task 2: Hosts 主页精美 UI + FAB

**Files:**
- Modify: `lib/features/hosts/presentation/hosts_list_page.dart`
- Create: `lib/features/hosts/presentation/widgets/host_card.dart`
- Test: `test/hosts_ui_test.dart`

**Step 1: 写失败测试**

```dart
// test/hosts_ui_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

void main() {
  testWidgets('hosts page shows search and FAB', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HostsListPage()));
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/hosts_ui_test.dart -v`
Expected: FAIL

**Step 3: 最小实现**

- 添加搜索框、空态说明、FAB。
- Host 卡片使用暗色卡片 + 细边框。

**Step 4: 运行测试，确认通过**

Run: `flutter test test/hosts_ui_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/presentation/hosts_list_page.dart lib/features/hosts/presentation/widgets/host_card.dart test/hosts_ui_test.dart
git commit -m "feat: style hosts list and fab"
```

---

## Task 3: Quick Connect 底部表单 UI

**Files:**
- Create: `lib/features/hosts/presentation/quick_connect_sheet.dart`
- Modify: `lib/features/hosts/presentation/hosts_list_page.dart`
- Test: `test/quick_connect_sheet_test.dart`

**Step 1: 写失败测试**

```dart
// test/quick_connect_sheet_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/quick_connect_sheet.dart';

void main() {
  testWidgets('quick connect sheet has fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: QuickConnectSheet()));
    expect(find.text('Host / IP'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/quick_connect_sheet_test.dart -v`
Expected: FAIL

**Step 3: 最小实现**

- 底部表单带 Host/IP、Username、Password、Port、保存开关。
- 按钮与输入框样式符合暗色主题。
- FAB 点击打开 sheet。

**Step 4: 运行测试，确认通过**

Run: `flutter test test/quick_connect_sheet_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/presentation/quick_connect_sheet.dart lib/features/hosts/presentation/hosts_list_page.dart test/quick_connect_sheet_test.dart
git commit -m "feat: add quick connect bottom sheet"
```

---

## Task 4: Riverpod Quick Connect Controller

**Files:**
- Create: `lib/features/hosts/application/quick_connect_controller.dart`
- Create: `lib/core/di/providers.dart` (补充 providers)
- Test: `test/quick_connect_controller_test.dart`

**Step 1: 写失败测试**

```dart
// test/quick_connect_controller_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';

void main() {
  test('validation fails without host', () {
    final state = QuickConnectState(host: '', username: 'u', password: 'p');
    expect(state.isValid, false);
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/quick_connect_controller_test.dart -v`
Expected: FAIL

**Step 3: 最小实现**

- 定义 `QuickConnectState`（host/username/password/port/saveHost/ error）。
- `isValid` 简单校验。
- 预留 `connect()` 调用入口。

**Step 4: 运行测试，确认通过**

Run: `flutter test test/quick_connect_controller_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/application/quick_connect_controller.dart lib/core/di/providers.dart test/quick_connect_controller_test.dart
git commit -m "feat: add quick connect controller"
```

---

## Task 5: SSH 连接实现（密码认证）

**Files:**
- Modify: `pubspec.yaml`
- Modify: `lib/features/terminal/data/ssh_session_manager.dart`
- Create: `lib/features/terminal/application/terminal_session_controller.dart`
- Test: `test/terminal_session_state_test.dart`

**Step 1: 写失败测试**

```dart
// test/terminal_session_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/application/terminal_session_controller.dart';

void main() {
  test('initial state is disconnected', () {
    const state = TerminalSessionState.disconnected();
    expect(state.isConnected, false);
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/terminal_session_state_test.dart -v`
Expected: FAIL

**Step 3: 最小实现**

- `SshSessionManager.connectPassword(host, username, password, port)` 使用 dartssh2。
- `TerminalSessionController` 管理 `connecting/connected/error` 状态。

**Step 4: 运行测试，确认通过**

Run: `flutter test test/terminal_session_state_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/terminal/data/ssh_session_manager.dart lib/features/terminal/application/terminal_session_controller.dart test/terminal_session_state_test.dart
 git commit -m "feat: add ssh connect state"
```

---

## Task 6: Terminal UI + xterm 绑定

**Files:**
- Modify: `lib/features/terminal/presentation/terminal_page.dart`
- Create: `lib/features/terminal/presentation/terminal_view.dart`
- Test: `test/terminal_ui_test.dart`

**Step 1: 写失败测试**

```dart
// test/terminal_ui_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

void main() {
  testWidgets('terminal page shows status bar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TerminalPage()));
    expect(find.text('Connecting'), findsOneWidget);
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/terminal_ui_test.dart -v`
Expected: FAIL

**Step 3: 最小实现**

- 页面顶部显示连接状态条。
- xterm 视图占满剩余空间。

**Step 4: 运行测试，确认通过**

Run: `flutter test test/terminal_ui_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/terminal/presentation/terminal_page.dart lib/features/terminal/presentation/terminal_view.dart test/terminal_ui_test.dart
 git commit -m "feat: add terminal view"
```

---

## Task 7: Quick Connect → Terminal 连接串联

**Files:**
- Modify: `lib/features/hosts/presentation/quick_connect_sheet.dart`
- Modify: `lib/features/terminal/presentation/terminal_page.dart`
- Test: `test/quick_connect_flow_test.dart`

**Step 1: 写失败测试**

```dart
// test/quick_connect_flow_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';

void main() {
  test('connect sets loading state', () async {
    final c = QuickConnectController();
    final future = c.connect();
    expect(c.state.isLoading, true);
    await future;
  });
}
```

**Step 2: 运行测试，确认失败**

Run: `flutter test test/quick_connect_flow_test.dart -v`
Expected: FAIL

**Step 3: 最小实现**

- Sheet 点击 Connect 调用 controller → 触发 terminalSessionController 连接。
- 失败时在表单内显示错误。

**Step 4: 运行测试，确认通过**

Run: `flutter test test/quick_connect_flow_test.dart -v`
Expected: PASS

**Step 5: Commit**

```bash
git add lib/features/hosts/presentation/quick_connect_sheet.dart lib/features/terminal/presentation/terminal_page.dart test/quick_connect_flow_test.dart
 git commit -m "feat: wire quick connect to terminal"
```

---

## Task 8: 运行与视觉确认

**Step 1:** `flutter run -d "iPhone 17 Pro"`
**Step 2:** 截图确认 Hosts UI、Quick Connect Sheet、Terminal 状态条可见
**Step 3:** Commit (如果有视觉微调)

