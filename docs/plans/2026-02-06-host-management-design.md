# Host Management (A1-A3) Design

**Goal**
交付主机管理 MVP：新增/编辑主机、列表滑动操作（连接/编辑/删除）、分组单选 + 标签多选，并保持与 Quick Connect 并存的体验。

**Scope**
- A1: HostFormPage（新增/编辑）
- A2: HostsListPage 滑动操作（Connect/Edit/Delete）
- A3: Group/Tag 选择（分组单选、标签多选）

**Non-Goals**
- SFTP、Snippets
- 账号/云同步
- 高级权限/复杂导入

## UX / Flow
1. Hosts 列表：卡片展示 alias、user@host:port、分组胶囊、标签 chips。
2. 点击卡片：优先走“快速连接”（已有实现）。
3. 右滑卡片：Connect / Edit / Delete（三个动作，Delete 二次确认）。
4. FAB：进入 HostFormPage 新增主机。
5. Quick Connect：保留，仍用于临时连接与保存凭据。

## HostFormPage
- 标题：新增主机 / 编辑主机
- 基础字段：Host/IP、Username
- 高级字段（展开）：Port、Alias、AuthType（仅保存类型，不保存凭据）
- 导入：解析剪贴板 `ssh user@ip` 自动填充
- 分组：单选下拉；空状态显示“暂无分组 + 新建”
- 标签：多选 Chips；支持“+ 新建标签”

> 说明：凭据（密码/私钥）仅通过 Quick Connect 保存，HostFormPage 不存密文。

## Data Model
- Host: id, alias, hostname, port, username, authType, tagIds, groupId, lastUsedAt, osType
- Tag: id, name, color
- Group: id, name, sortOrder

## Data Layer
- IsarService 注册 HostSchema / TagSchema / GroupSchema
- HostRepository: upsert / delete / watchAll / getAll
- TagRepository / GroupRepository: watchAll / upsert / delete

## Error Handling
- 保存/删除失败：SnackBar 提示
- 连接失败：沿用现有错误提示

## Tests
- HostFormPage 渲染必填字段与保存流程
- 滑动操作出现 3 个 action
- 删除后列表更新
- IsarService 能打开新增 schema
- 解析 `ssh user@ip` 仍可用

## Risks
- Isar schema 变更需要重新生成代码
- 滑动操作交互与快速点击冲突（需测试）
