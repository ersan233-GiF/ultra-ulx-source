# uteam.lua (server)

> **路径**: `lua/ulx/modules/sv/uteam.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: UTeam 服务端——团队创建、组-团队关联、数据同步

## 一、概述
UTeam 系统服务端实现。基于用户组自动分配团队（颜色、模型、属性），并在玩家加入时自动切换。

## 二、关键实现
- **团队编号**：从 21 开始分配（避免与 GMod 内置团队冲突）
- **团队属性**：支持 `name`、`color`、`model`、`hp`、`armor`、`speed` 等
- **自动分配**：`assignTeam()` 在玩家认证后执行

## 三、函数
| 函数 | 说明 |
|------|------|
| `ulx.saveTeams()` | 将团队数据回写到 `ULib.ucl.groups` 并保存 |
| `ulx.refreshTeams()` | 从组配置重建团队列表 |
| `sendDataTo(ply)` | 向客户端发送团队数据 |

## 四、与原版 ULX 的差异
- 基本沿用原版
- `assignTeam` 中增加了 `SetModel` 和应用团队属性的逻辑

## 五、优化建议
- 团队属性应用使用字符串拼接方式调用 Set 函数（如 `ply["Set" .. key]`），如果组配置包含意外 key 可能调用错误函数

## 六、潜在问题
- `assignTeam` 中 `candidate_function` 的检测仅检查 `type(value) == "number"`，但 `SetModel` 需要 string——已在前面单独处理
