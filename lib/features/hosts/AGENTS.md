# lib/features/hosts/

主机管理（保存主机 + Quick Connect + 分组/标签）是目前最大模块之一。

## 分层
- `application/`: controller/use-case（含 codegen 的 `*.g.dart`）。
- `data/`: repository + Isar models（`data/models/*.dart` + `*.g.dart`）。
- `presentation/`: 列表页、表单页、卡片、Quick Connect sheet。

## 去哪找
| 场景 | 位置 |
|---|---|
| Host 模型/字段 | `lib/features/hosts/data/models/host.dart` |
| Host 仓储 | `lib/features/hosts/data/host_repository.dart` |
| Quick Connect 状态/校验 | `lib/features/hosts/application/quick_connect_controller.dart` |
| Host 列表 UI | `lib/features/hosts/presentation/hosts_list_page.dart` |
| Host 表单 UI | `lib/features/hosts/presentation/host_form_page.dart` |
| Host 卡片 UI | `lib/features/hosts/presentation/widgets/host_card.dart` |

## 关键交互点
- 列表：支持 Slidable 动作（快速连接/编辑/删除），删除前有确认弹窗。
- 表单：支持选择 Group + 多选 Tags，并可在弹窗里新增。

## 相关测试（常用切入点）
- `test/hosts_slidable_actions_test.dart`
- `test/hosts_list_group_tags_test.dart`
- `test/host_form_group_tags_test.dart`
- `test/host_form_controller_test.dart`
- `test/quick_connect_controller_test.dart`

## 反模式
- 改 `.g.dart`（例如 `host.g.dart`）：必须改源文件/注解后跑 build_runner。
