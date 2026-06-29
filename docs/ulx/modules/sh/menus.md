# menus.lua

> **路径**: `lua/ulx/modules/sh/menus.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: MOTD（每日消息）系统——文件/生成器/URL 三种模式，XGUI 集成

## 一、概述
ULX MOTD 系统实现。支持三种显示模式：
1. **FILE** — 显示 `ulx_motdfile` 指定的文本文件
2. **GENERATOR** — 使用 XGUI MOTD 生成器（动态生成欢迎页面）
3. **URL** — 显示 `ulx_motdurl` 指定的网页

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx motd` | all | — | 显示 MOTD |

### CVars
| CVar | 默认值 | 说明 |
|------|--------|------|
| `ulx_showMotd` | 2 | 模式 0=关 1=文件 2=生成器 3=URL |
| `ulx_motdfile` | `ulx_motd.txt` | 文件路径 |
| `ulx_motdurl` | `ulyssesmod.net` | URL 地址 |
| `ulx_motdDisabledMessage` | 1 | 禁用时是否提示 |

## 三、关键实现
### MOTD 生成器（模式 2）
- 收集所有 mount 的 addon 信息（JSON/txt 格式）
- 收集所有 gamemode 信息
- 收集管理员列表
- 通过 `ULib.clientRPC` 发送到客户端渲染

### 缓存机制
- `ulx.motdSettings` 缓存生成的数据
- `ulxHasMotd` 标志避免重复发送
- `ULibReplicatedCvarChanged` 监听配置变化清除缓存

## 四、与原版 ULX 的差异
- MOTD 生成器中的中文提示
- 增加了 `/me` 格式的消息解析
- `populateMotdData` 中 addon 信息收集逻辑较原版更完善

## 五、优化建议
- `populateMotdData` 中遍历 `gamemodes/*` 目录和 `file.Find("addons/*")` 的开销较大，应在后台执行
- addon 信息收集未处理 `addon.json` 解析失败的情况（虽然 `util.JSONToTable` 可能返回 nil）

## 六、潜在问题
- `file.Find("addons/*", "GAME")` 返回的目录名可能不是真正的 addon 名
