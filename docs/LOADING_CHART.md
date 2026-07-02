# Ultra ULX v3.81 — 完整加载图表

> 生成日期: 2026-07-01

---

## 一、SERVER 端启动流程

```mermaid
flowchart TD
    A["🚀 GMod 服务器启动"] --> B["autorun/init_ulx.lua"]
    B --> C["include('ulx/init.lua')"]
    C --> D{"ulx._ultra 已存在?"}
    D -->|是| SKIP["跳过 (重复加载保护)"]
    D -->|否| E["ULib={} / ulx={}"]

    E --> F["🔧 Phase 1: 核心基础设施"]
    F --> F1["shared/ulx4_ext.lua"]
    F --> F2["shared/defines.lua"]
    F --> F3["shared/misc.lua"]
    F --> F4["shared/util.lua"]
    F --> F5["shared/hook.lua (替换原生hook表)"]
    F --> F6["shared/tables.lua"]
    F --> F7["shared/player.lua"]
    F --> F8["server/player.lua"]
    F --> F9["server/bans.lua"]

    E --> G["💬 Phase 2: 消息+命令系统"]
    G --> G1["shared/messages.lua"]
    G --> G2["shared/commands.lua (T()回退包装)"]
    G --> G3["server/concommand.lua"]
    G --> G4["server/srv_util.lua"]

    E --> H["🔐 Phase 3: 权限系统"]
    H --> H1["shared/sh_ucl.lua"]
    H --> H2["server/ucl.lua"]
    H --> H3["server/phys.lua"]
    H --> H4["server/player_ext.lua"]
    H --> H5["server/entity_ext.lua"]

    E --> I["🌍 Phase 4: 语言系统"]
    I --> I1["shared/language.lua (L.T/L.load/L.switch)"]
    I --> I2["AddCSLuaFile 4语言包"]
    I --> I3["L.switch('zh-cn') ★ 默认中文"]

    E --> J["📦 Phase 5: 服务端核心"]
    J --> J1["server/data.lua"]
    J --> J2["server/ulx_lib.lua"]
    J --> J3["server/ulx_command.lua"]
    J --> J4["shared/ulx_base.lua"]
    J --> J5["server/log.lua"]

    E --> K["🎯 Phase 6: 道具系统"]
    K --> K1["items/init.lua (热检测引擎)"]
    K --> K2["items/weapons_hl2.lua"]
    K --> K3["items/weapons_css.lua"]
    K --> K4["items/tools.lua"]
    K --> K5["items/ammo.lua"]
    K --> K6["items/props.lua"]
    K --> K7["items/seats.lua"]
    K --> K8["items/vehicles.lua"]
    K --> K9["items/auto_discover.lua ★ 自动发现MOD武器"]

    E --> L["📋 Phase 7: 核心模块 (safeInclude)"]
    L --> L1["sv: slots, uteam, votemap, xgui_server"]
    L --> L2["sh: chat, teleport, user, userhelp, util, vote, menus, rcon"]
    L --> L3["server/end.lua"]

    L --> M["✅ 已就绪!"]
    M --> N["AddCSLuaFile 下发客户端文件"]
    N --> O["InitPostEntity → 延迟模块"]
    O --> O1["sh: community, extras, fun, bhop, crouchjump, coord, dev_debug"]

    O --> P["🎉 服务器完全就绪"]

    style A fill:#1a1a2e,color:#fff
    style M fill:#0a5,color:#fff
    style P fill:#0a5,color:#fff
    style I3 fill:#f80,color:#fff
    style K9 fill:#08f,color:#fff
    style O1 fill:#f80,color:#fff
```

---

## 二、CLIENT 端启动流程

```mermaid
flowchart TD
    CA["🖥️ 玩家加入服务器"] --> CB["autorun/init_ulx.lua (CLIENT)"]
    CB --> CC["include('ulx/cl_init.lua')"]
    CC --> CD{"ulx._ultra 已存在?"}
    CD -->|是| CSKIP["跳过"]
    CD -->|否| CE["Phase 1: 共享核心 (同服务端顺序)"]

    CE --> CF["Phase 2: 客户端专属"]
    CF --> CF1["client/cl_util.lua"]
    CF --> CF2["client/draw.lua"]
    CF --> CF3["shared/commands.lua"]

    CE --> CG["Phase 3: 语言系统"]
    CG --> CG1["shared/language.lua"]
    CG --> CG2["client/ulx_cl_lib.lua"]
    CG --> CG3["L.loadCachedLang() → 优先读缓存 → 回退zh-cn"]

    CE --> CH["Phase 4: 道具系统 (客户端)"]
    CH --> CH1["items/init.lua"]
    CH --> CH2["items/*.lua (同服务端)"]
    CH --> CH3["auto_discover.lua → ulx.autoDiscoverItems()"]

    CE --> CI["Phase 5: 模块加载 (safeInclude)"]
    CI --> CI1["cl: motdmenu, uteam, xgui_client, xgui_helpers, xlib"]
    CI --> CI2["sh: 全部15个模块"]

    CI --> CJ["✅ 客户端就绪"]

    CJ --> CK["InitPostEntity 触发"]
    CK --> CK1["XGUI 框架加载"]
    CK1 --> CK2["framework/init.lua + layout.lua"]
    CK2 --> CK3["主模块: bans, commands, groups, items, maps, settings, xgui_core"]
    CK3 --> CK4["设置模块: client.lua, server.lua"]
    CK4 --> CK5["游戏模式模块: sandbox.lua"]
    CK5 --> CK6["服务端模块: sv_*.lua"]

    CK6 --> CL["🎨 XGUI 面板渲染"]
    CL --> CL1["commands: buildCommandTree() → 左侧分类+命令列表"]
    CL --> CL2["items: refresh() → 道具面板 (含自动发现)"]
    CL --> CL3["groups/bans/maps/settings → 各自面板"]

    CL1 --> CM["🎉 客户端完全就绪"]

    style CA fill:#1a1a2e,color:#fff
    style CM fill:#0a5,color:#fff
    style CG3 fill:#f80,color:#fff
    style CH3 fill:#08f,color:#fff
```

---

## 三、语言切换流程 (运行时)

```mermaid
sequenceDiagram
    autonumber
    actor Player as 🧑 管理员
    participant Dropdown as XGUI 语言下拉框<br/>client.lua
    participant Lang as ULib.ulx_lang<br/>language.lua
    participant File as language.txt
    participant Hook as ULXLanguageChanged
    participant Core as xgui_core.lua
    participant Panels as 全部面板 refreshCallbacks

    Player->>Dropdown: 点击选择语言
    Dropdown->>Lang: L.switch("en")
    Lang->>Lang: L.load("en")
    Lang->>Lang: include("ulx/language/en.lua")
    Note over Lang: L.data ← 915 键
    Lang->>Hook: hook.Call("ULXLanguageChanged")

    Dropdown->>File: saveClientLang("en")
    Note over File: 持久化到 data/ultra_ulx/language.txt

    Hook->>Core: XGUI_CoreRefresh
    Core->>Core: 更新 info 标签
    Core->>Core: 更新模块 tab 名<br/>(tab_commands → "Commands")
    Core->>Core: 刷新 tab 滚动条布局
    Core->>Panels: refreshAllPanels()

    Panels->>Panels: cmds.refreshTexts()
    Note over Panels: translateCategory("Fun") → "娱乐"
    Panels->>Panels: maps refresh
    Panels->>Panels: groups refresh
    Panels->>Panels: items refresh
    Panels->>Panels: settings refresh
    Panels-->>Player: ✅ 全部面板显示英文
```

---

## 四、数据流总览

```
┌─────────────────── SERVER ───────────────────┐  ┌──────── CLIENT ─────────┐
│                                               │  │                         │
│  init.lua                                     │  │  cl_init.lua             │
│  ┌──────────────────────────────────┐         │  │  ┌────────────────────┐  │
│  │ 1. 核心 (hook/defines/misc/util) │         │  │  │ 1. 共享核心        │  │
│  │ 2. 消息+命令 (messages/commands) │         │  │  │ 2. 客户端专属      │  │
│  │ 3. 权限 (ucl/phys/player_ext)   │         │  │  │ 3. 语言+缓存读取   │  │
│  │ 4. 语言 (L.switch("zh-cn"))     │───SKIP──│  │  │ 4. 道具+自动发现   │  │
│  │ 5. 服务端核心 (log/data)        │         │  │  │ 5. 模块加载        │  │
│  │ 6. 道具 (热检测+注册)           │         │  │  │ 6. XGUI框架        │  │
│  │ 7. 模块 (15sh + 4sv)           │         │  │  └────────────────────┘  │
│  │ 8. AddCSLuaFile → 下发文件     │─────────│──→ 所有文件到达客户端       │
│  └──────────────────────────────────┘         │  ┌────────────────────┐  │
│                                               │  │ L.loadCachedLang()  │  │
│  L.data = zh-cn (1477键)                      │  │ → zh-cn 或 缓存     │  │
│  ↓ 命令反馈用此语言                            │  │ ↓ XGUI用此语言      │  │
│                                               │  │                     │  │
│  hook system (pcall保护)                      │  │ XGUI.refreshAll →   │  │
│  ↓ 每帧 SetupMove / PlayerSay 等              │  │ 全部面板 SetText()  │  │
│                                               │  └────────────────────┘  │
└───────────────────────────────────────────────┘  └─────────────────────────┘

语言隔离:
  Server L.data → 命令反馈/日志 → 全局一种语言 (ulx_language convar)
  Client L.data → XGUI面板/客户端消息 → 每个玩家独立 (language.txt)
```

---

## 五、模块加载保护机制

```
safeInclude(dir, file)
  │
  ├─ pcall(include, "ulx/modules/" .. dir .. "/" .. file)
  │   │
  │   ├─ ✅ 成功 → 模块正常加载
  │   │
  │   └─ ❌ 失败 → ErrorNoHalt("[ULX] Module load failed: ...")
  │                 └─ 只打印错误，不影响后续模块
  │
  └─ 单个模块崩溃 ≠ 整个插件崩溃

hook system:
  每个 hook 回调独立 pcall 包裹
  ├─ ✅ 成功 → 正常执行
  └─ ❌ 崩溃 → 自动移除该 hook + 彩色日志 + 继续执行其他 hook
```

---

## 六、关键时序点

| 时序 | SERVER | CLIENT |
|:--:|--------|--------|
| T+0 | `autorun/init_ulx.lua` | `autorun/init_ulx.lua` |
| T+1 | `include("ulx/init.lua")` | `include("ulx/cl_init.lua")` |
| T+2 | 语言 `L.switch("zh-cn")` | 语言 `L.loadCachedLang()` |
| T+3 | 道具注册 + MOD自动发现 | 道具注册 + MOD自动发现 |
| T+4 | 核心模块 (8sh + 4sv) | XGUI 框架初始化 |
| T+5 | `已就绪!` | XGUI 面板渲染 |
| T+6 | `InitPostEntity` → 延迟模块 (7sh) | `InitPostEntity` → 完全就绪 |
| T+7 | 玩家加入 → UCL 认证 | 加入服务器 → 接收 net 消息 |
