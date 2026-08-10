# Ultra ULX - 代码文档总览

> **项目**: Ultra ULX v2.98.50 (基于 ULX 3.81 + ULib 2.72)
> **平台**: Garry's Mod
> **修复日期**: 2026-06-29

## 修复摘要

### 🔴 严重修复 (7项)
| # | 文件 | 问题 | 修复方案 |
|---|------|------|---------|
| 1 | `init.lua` | 版本号硬编码为旧版本 | 改用 `ulx.VERSION` / `ulx.BASE_ULX` / `ULib.VERSION` |
| 2 | `autorun/` | ulx_merged_init.lua 重复入口 | 删除重复文件，保留 init_ulx.lua |
| 3 | `server/log.lua` | 日期字符串比较跨年 Bug | 添加 `dateToNum()` 数字比较函数 |
| 4 | `server/log.lua` | logEcho=1(匿名)与=2(完整)相同 | 匿名模式隐藏管理员昵称，有权限者可见 |
| 5 | `shared/ulx4_ext.lua` | UTF-8 中文时间解析失败 | 改用 `gmatch` 模式匹配，支持多字节字符 |
| 6 | `cl_init.lua` | 文件同步删除客户端文件+强制重连 | 改为仅警告模式，列出不一致文件 |
| 7 | `server/bans.lua` | ULib.ban 不传递 admin 参数 | 添加 `admin or ply` 参数传递 |

### 🟡 中等修复 (6项)
| # | 文件 | 问题 | 修复方案 |
|---|------|------|---------|
| 8 | `shared/defines.lua` | LOW_ARGS 英文提示 | 改为中文提示 |
| 9 | `shared/ulx_base.lua` | ulx help 无参数英文提示 | 改为中文提示 |
| 10 | `modules/sh/community.lua` | ulx url 无限制(钓鱼风险) | 添加 URL 域名白名单 |
| 11 | `client/cl_util.lua` | RPC 无函数白名单 | 添加 RPC_WHITELIST 安全限制 |
| 12 | `server/ulx_command.lua` | CVar 写配置无去抖 | 添加 2 秒 debounce timer |
| 13 | `modules/sh/fun.lua` | "is frozen!" 英文提示 | 改为中文 "已被冻结！" |

### 🟢 轻微修复 (2项)
| # | 文件 | 问题 | 修复方案 |
|---|------|------|---------|
| 14 | `modules/sh/rcon.lua` | "Result:" 英文提示 | 改为中文 "结果:" |
| 15 | `addon.json` | 元数据版本与代码版本不一致 | 统一为 2.98.50 |

## 文件架构

```
lua/
├── autorun/
│   ├── init_ulx.lua          # 自动加载入口 (服务端/客户端分发)
│   ├── ulib_init.lua         # ULib 路径兼容入口
│   └── sh_rngfix.lua         # RNG 修复子模块
└── ulx/
    ├── init.lua              # [SERVER] 主初始化脚本
    ├── cl_init.lua           # [CLIENT] 客户端初始化脚本
    ├── client/               # 客户端专用
    │   ├── cl_commands.lua   # 客户端命令
    │   ├── cl_util.lua       # 客户端工具 (RPC接收/VCMod)
    │   ├── draw.lua          # 客户端绘制
    │   └── ulx_cl_lib.lua    # 客户端 ULX 库
    ├── items/                # 道具系统 (9类70+预设)
    │   ├── init.lua          # 道具系统入口
    │   ├── ammo.lua          # 弹药
    │   ├── props.lua         # 道具
    │   ├── scanner.lua       # 扫描器
    │   ├── seats.lua         # 座椅
    │   ├── tools.lua         # 工具
    │   ├── vehicles.lua      # 载具
    │   ├── weapons_admin.lua # 管理员武器
    │   ├── weapons_css.lua   # CS:S 武器
    │   └── weapons_hl2.lua   # HL2 武器
    ├── language/             # 多语言文件
    │   ├── en.lua            # English
    │   ├── lzh.lua           # 文言文
    │   ├── ru.lua            # Русский
    │   └── zh-cn.lua         # 简体中文
    ├── modules/
    │   ├── cl/               # 客户端模块
    │   │   ├── motdmenu.lua  # MOTD 菜单
    │   │   ├── uteam.lua     # UTeam 客户端
    │   │   ├── xgui_client.lua # XGUI 客户端
    │   │   ├── xgui_helpers.lua # XGUI 助手
    │   │   └── xlib.lua      # XLib 控件库
    │   ├── sh/               # 共享模块 (核心功能)
    │   │   ├── admin_ext.lua # 管理员扩展 (限时惩罚/警告/维护)
    │   │   ├── bhop.lua      # 自动连跳
    │   │   ├── chat.lua      # 聊天命令
    │   │   ├── community.lua # 社区娱乐命令
    │   │   ├── coord.lua     # 坐标显示系统
    │   │   ├── crouchjump.lua # 蹲跳增强
    │   │   ├── extras.lua    # 额外功能
    │   │   ├── fun.lua       # 娱乐命令
    │   │   ├── menus.lua     # 菜单系统
    │   │   ├── rcon.lua      # 远程控制命令 (危险!)
    │   │   ├── teleport.lua  # 传送命令
    │   │   ├── user.lua      # 用户管理
    │   │   ├── userhelp.lua  # 用户帮助
    │   │   ├── util.lua      # 工具命令
    │   │   └── vote.lua      # 投票系统
    │   └── sv/               # 服务端模块
    │       ├── slots.lua     # 槽位管理
    │       ├── uteam.lua     # UTeam 服务端
    │       ├── votemap.lua   # 投票换图
    │       └── xgui_server.lua # XGUI 服务端
    ├── server/               # 服务端专用
    │   ├── bans.lua          # 封禁系统 (SQLite)
    │   ├── concommand.lua    # 控制台命令
    │   ├── data.lua          # 数据/配置管理
    │   ├── end.lua           # 加载完成
    │   ├── entity_ext.lua    # 实体扩展
    │   ├── log.lua           # 日志系统
    │   ├── phys.lua          # 物理
    │   ├── player.lua        # 玩家工具函数
    │   ├── player_ext.lua    # 玩家扩展
    │   ├── srv_util.lua      # 服务端工具
    │   ├── ucl.lua           # UCL 服务端 (SQLite用户存储)
    │   ├── ulx_command.lua   # ULX 命令/CVar 系统
    │   └── ulx_lib.lua       # ULX 库函数
    ├── shared/               # 共享代码
    │   ├── cami_global.lua   # CAMI 全局
    │   ├── cami_ulib.lua     # CAMI-ULib 桥接
    │   ├── commands.lua      # 命令参数类型系统
    │   ├── defines.lua       # ULib 核心定义 + Hooks
    │   ├── hook.lua          # Hook 系统增强
    │   ├── language.lua      # 多语言系统
    │   ├── messages.lua      # 消息/tsay 系统
    │   ├── misc.lua          # 杂项工具函数
    │   ├── player.lua        # 玩家共享函数
    │   ├── plugin.lua        # 插件系统
    │   ├── sh_ucl.lua        # 共享 UCL 权限检查
    │   ├── tables.lua        # 表操作
    │   ├── ulx_base.lua      # ULX 命令工厂/帮助系统
    │   ├── ulx4_ext.lua      # ULX4 扩展层 (时间解析/表操作)
    │   └── util.lua          # HL2 工具函数
    └── xgui/                 # XGUI 图形界面
```

## 安全模型

### 权限层级
```
user → operator → admin → superadmin
(全员)   (协管)    (管理员)  (超级管理员)
```

### 关键安全机制
1. **UCL 权限查询**: `ULib.ucl.query(ply, access)` 逐级检查 allow/deny
2. **RPC 白名单**: 客户端仅接受预定义函数调用
3. **URL 白名单**: `ulx url` 仅允许受信任域名
4. **命令日志**: 所有管理员操作记录到日志文件
5. **CAMI 互操作**: 通过 CAMI 标准与其它插件交互

### 危险命令清单
| 命令 | 风险等级 | 默认权限 | 说明 |
|------|:---:|------|------|
| `ulx luarun` | 🔴 RCE | superadmin | 执行任意 Lua 代码，无沙箱 |
| `ulx rcon` | 🔴 RCE | superadmin | 执行任意控制台命令 |
| `ulx cexec` | 🟠 高危 | superadmin | 在客户端执行命令 |
| `ulx ent` | 🟠 中危 | superadmin | 生成任意实体 |
| `ulx url` | 🟡 受控 | superadmin | 打开网页(已添加白名单) |

## 依赖关系图

```mermaid
graph TD
    A[autorun/init_ulx.lua] --> B[ulx/init.lua SERVER]
    A --> C[ulx/cl_init.lua CLIENT]
    B --> D[shared/ulx4_ext.lua]
    B --> E[shared/defines.lua]
    B --> F[shared/commands.lua]
    B --> G[shared/sh_ucl.lua]
    B --> H[server/bans.lua]
    B --> I[server/log.lua]
    B --> J[server/ucl.lua]
    B --> K[shared/ulx_base.lua]
    B --> L[modules/sh/*]
    C --> E
    C --> F
    C --> G
    C --> M[client/cl_util.lua]
    C --> L
```
