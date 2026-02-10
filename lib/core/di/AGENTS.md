# lib/core/di/

Provider 定义与“可测试 override”是这里的核心价值。

## 核心文件
- `lib/core/di/providers.dart`: barrel export（连接/设置/安全/埋点等都从这里集中导出）。
- `lib/core/di/settings_providers.dart`: `sharedPreferencesProvider` 必须 override；`appSettingsProvider` 从 prefs 读取。
- `lib/core/di/terminal_providers.dart`: 所有连接链路依赖 `sshSessionManagerProvider`，便于统一 override。

## 同目录其他 provider
- `lib/core/di/hosts_providers.dart`: hosts 相关仓储/provider。
- `lib/core/di/group_providers.dart` + `lib/core/di/tag_providers.dart`: group/tag 仓储/provider。
- `lib/core/di/security_providers.dart`: crypto/vault 等安全相关注入。

## 测试里怎么 override（最常见）
```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';

// 1) prefs
overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]

// 2) ssh manager（用 fake/stub）
overrides: [sshSessionManagerProvider.overrideWithValue(fakeManager)]
```

## 反模式
- 直接在业务层 new `SharedPreferences`：会绕过 override，测试变难。
- 连接相关 provider 不经 `sshSessionManagerProvider`：会破坏可测试性。
- 在 feature 内部到处 import `*_providers.dart`：更推荐统一从 `lib/core/di/providers.dart` 进。
