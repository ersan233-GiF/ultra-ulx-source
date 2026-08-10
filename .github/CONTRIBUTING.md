# 贡献指南

感谢你愿意为 **Ultra ULX** 贡献代码、翻译或建议！请花两分钟阅读本指南。

## 快速导航

- [开发环境](#开发环境)
- [代码风格](#代码风格)
- [新增一条命令](#新增一条命令)
- [多语言同步（重要）](#多语言同步重要)
- [Realm 边界](#realm-边界)
- [提交与校验](#提交与校验)
- [Pull Request 流程](#pull-request-流程)

---

## 开发环境

- **游戏**：Garry's Mod（服务端 + 客户端）
- **语言**：GLua（Lua 5.1 / LuaJIT + GMod API）
- **推荐编辑器**：VS Code + [GLuaLS](https://marketplace.visualstudio.com/items?itemName=pollux.gmod-glua-ls) 扩展（提供 IntelliSense 与诊断）

仓库结构：

```
lua/
├── autorun/   入口
├── ulib/      内置 ULib 核心（一般无需修改）
├── ulx/
│   ├── shared/   共享代码
│   ├── server/   服务端代码
│   ├── client/   客户端代码
│   ├── modules/  功能模块（sh/cl/sv）
│   ├── items/    道具系统
│   ├── xgui/     XGUI 面板
│   └── language/ 4 种语言包
```

## 代码风格

- **Tab 缩进**，保留 ULX 传统风格
- 不做无关的现代化/格式化改造（不重排大段已有代码）
- 小步修改，围绕目标行为打补丁

## 新增一条命令

```lua
-- 1. 定义命令函数
function ulx.mycommand( calling_ply, target )
    -- 实现逻辑
    ulx.fancyLogAdmin( calling_ply, "#A 对 #T 执行了示例命令", target )
end

-- 2. 注册命令
local mycommand = ulx.command( "工具", "ulx mycommand", ulx.mycommand, "!mycommand" )

-- 3. 配置参数与权限
mycommand:addParam{ type = ULib.cmds.PlayerArg, target = "!target" }
mycommand:defaultAccess( ULib.ACCESS_ADMIN )
mycommand:help( "示例命令说明" )
```

## 多语言同步（重要）

> **新增任何用户可见文案，必须同步 4 种语言文件**，否则其他语言会显示原始键名。

```
lua/ulx/language/zh-cn.lua   简体中文
lua/ulx/language/en.lua      English
lua/ulx/language/ru.lua      Русский
lua/ulx/language/lzh.lua     文言文
```

格式：`T["键名"] = "文本"`。使用 `L.T( "键名", 参数... )` 引用，支持 ULX 格式符（`#A`/`#T`/`#s`/`#i`）。

校验：`node scripts/check_langs.js`（CI 也会自动检查 4 语言键是否对齐）。

## Realm 边界

- **共享代码**（`shared/`、`modules/sh/`）不得直接调用客户端/服务端专属 API
- 需要时用 `if CLIENT` / `if SERVER` 守卫包裹
- 客户端与服务端之间的数据传递走 `net` 消息，且必须成对注册 `net.Start`/`net.Receive`

## 提交与校验

提交前运行（CI 会再跑一遍）：

```bash
node scripts/check_langs.js   # 语言键对齐检查
bash scripts/validate.sh      # Lua 语法/注释/旧版本号检查
```

## Pull Request 流程

1. Fork 本仓库，创建特性分支（如 `feat/xxx`）
2. 完成修改并运行校验
3. 提交 PR，说明改动内容与验证结果
4. 保持 PR 聚焦：一个 PR 解决一个问题

> 若你的改动涉及 **非商业使用限制**（本项目基于 CC BY-NC-SA 3.0），请确认符合许可条款。
