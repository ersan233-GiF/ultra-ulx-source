# rcon.lua

> **路径**: `lua/ulx/modules/sh/rcon.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: 远程控制命令——rcon、Lua 执行、配置文件执行、cexec、实体生成

## 一、概述
⚠️ **安全敏感模块**。提供服务器级别的远程控制能力，所有命令默认仅 **superadmin** 可用。

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 | 风险 |
|------|---------|------|------|:--:|
| `ulx rcon` | superadmin | `<服务器命令>` | 执行服务器控制台命令 | 🔴 |
| `ulx luarun` | superadmin | `<Lua代码>` | **执行任意 Lua 代码** | 🔴🔴 |
| `ulx exec` | superadmin | `<cfg文件>` | 执行 cfg 配置文件 | 🟡 |
| `ulx cexec` | superadmin | `<players> <客户端命令>` | 在目标客户端执行命令 | 🔴 |
| `ulx ent` | superadmin | `<实体类名> [键值对]` | 生成实体（支持 undo） | 🟡 |

## 三、关键实现
- **`ulx luarun`**：使用 `RunString(command)` 无沙箱执行，`=` 前缀可获取返回值
- **`ulx ent`**：键值对格式 `key:value|key2:value2`，自动创建 undo 条目

## 四、与原版 ULX 的差异
- 基本沿用原版实现
- ent 命令的 undo 标签使用了 `language.Add("Undone_ulx_ent", "已撤销 ulx ent 命令")` 中文化

## 五、优化建议
🔴 **高优先级**：
1. `luarun` 应添加沙箱环境（屏蔽 `os.*`、`file.*`、`sql.*` 等）
2. `luarun` 应添加执行确认（"确定要执行这段代码吗？"）
3. `rcon` 应禁止 `quit`、`exit`、`_restart` 等危险命令

## 六、潜在问题
- `luarun` 的 `tmp_var` 是全局变量，多次连续执行可能残留旧值
- `cexec` 可在客户端执行任意命令（包括 `bind`、`quit` 等），风险极高
