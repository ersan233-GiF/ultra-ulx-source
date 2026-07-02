# Ultra ULX 语言切换完整流程

> 生成日期: 2026-06-30

---

## 核心流程图

```mermaid
sequenceDiagram
    autonumber
    actor Player as 🧑 管理员
    participant Dropdown as XGUI 下拉框<br/>(client.lua)
    participant Lang as ULib.ulx_lang<br/>(language.lua)
    participant File as 本地存储<br/>language.txt
    participant Hook as GMod Hook<br/>ULXLanguageChanged
    participant Core as XGUI Core<br/>(xgui_core.lua)
    participant Panels as XGUI 面板<br/>(commands/groups/...)

    Player->>Dropdown: 点击语言下拉框<br/>选择 "English"
    Dropdown->>Dropdown: OnSelect(index, value, "en")

    Dropdown->>Lang: switch("en")
    activate Lang
    Lang->>Lang: load("en")
    Lang->>Lang: include("ulx/language/en.lua")
    Note over Lang: L.data ← en.lua 的 915 个键
    Lang->>Lang: L.current = "en"
    Lang-->>Hook: hook.Call("ULXLanguageChanged", nil, "en")
    deactivate Lang

    Dropdown->>Lang: saveClientLang("en")
    Lang->>File: file.Write("en")

    par Hook 触发链
        Hook->>Core: XGUI_CoreRefresh
        activate Core
        Core->>Core: 刷新 info 标签<br/>(版本信息)
        Core->>Core: 刷新模块 tab 名<br/>(tab_commands → "Commands")
        Core->>Core: 刷新 tab 滚动条布局
        Core->>Panels: refreshAllPanels()
        deactivate Core
    end

    Panels->>Panels: 遍历所有注册的<br/>refresh callback
    loop 每个面板模块
        Panels->>Panels: SetText(xgui.T("key"))
        Note over Panels: xgui.T → L.T → L.data["key"]
    end

    Panels-->>Player: XGUI 面板全部刷新为英文

    Note over Player: 聊天框提示: [Ultra ULX] Language: English
```

---

## 数据流详解

```
┌─────────────────────────────────────────────────────────────────┐
│                     语言切换数据流                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ① 用户点击                                                     │
│     │                                                           │
│     ▼                                                           │
│  ② L.switch("en")                                              │
│     │                                                           │
│     ├─► L.load("en") ──► include("ulx/language/en.lua")        │
│     │                      │                                    │
│     │                      └─► L.data = {                       │
│     │                           T["tab_commands"]="Commands",   │
│     │                           T["cmd_slap"]="Slap",           │
│     │                           T["help_slap"]="Slap",          │
│     │                           ...915 keys                     │
│     │                          }                                │
│     │                                                           │
│     ├─► L.current = "en"                                        │
│     │                                                           │
│     └─► hook.Call("ULXLanguageChanged", nil, "en")              │
│                                                                 │
│  ③ L.saveClientLang("en")                                       │
│     │                                                           │
│     ├─► file.Write("ultra_ulx/language.txt", "en")  ← 持久化    │
│     └─► xgui.settings.language = "en"                           │
│                                                                 │
│  ④ hook "ULXLanguageChanged" 触发                               │
│     │                                                           │
│     ├─► xgui_core.lua:                                          │
│     │   ├─► infoLabel:SetText( xgui.T("xgui_infobar") )         │
│     │   ├─► 模块 tab 名: xgui.T("tab_" .. name)                 │
│     │   │   tab_commands → "Commands"                           │
│     │   │   tab_groups → "Groups"                               │
│     │   │   tab_maps → "Maps"                                   │
│     │   │   ...                                                 │
│     │   └─► refreshAllPanels()                                  │
│     │                                                           │
│     └─► settings/client.lua:                                     │
│         └─► processModules() ── 刷新客户端设置面板标签            │
│                                                                 │
│  ⑤ refreshAllPanels() 遍历所有注册回调                           │
│     │                                                           │
│     ├─► commands.lua: cmds.buildCommandTree() ─ 重建命令树       │
│     ├─► groups.lua: 刷新用户组面板                                │
│     ├─► bans.lua: 刷新封禁面板                                    │
│     ├─► maps.lua: 刷新地图面板                                    │
│     ├─► items.lua: 刷新道具面板                                   │
│     ├─► settings/client.lua: 刷新设置标签                         │
│     └─► settings/server.lua: 刷新服务器设置标签                   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## L.T() 查找链

```
┌────────────────────────────────────────────┐
│         xgui.T("cmd_slap")                 │
│              │                             │
│              ▼                             │
│    ULib.ulx_lang.T("cmd_slap")             │
│              │                             │
│              ▼                             │
│    L.data["cmd_slap"]  ← 当前语言数据表    │
│              │                             │
│     ┌───────┴───────┐                     │
│     │ 找到?         │ 未找到?              │
│     ▼               ▼                     │
│  "扇巴掌"       "cmd_slap" ← 回退到键名!  │
│  (中文)         (英文无此键→显示原始键名)   │
│                                            │
│  ⚠️ 这就是之前 XGUI 显示                    │
│     cmd_crouchspeed 的原因!                │
└────────────────────────────────────────────┘
```

---

## 关键文件路径

| 文件 | 职责 |
|------|------|
| `lua/ulx/shared/language.lua` | 语言系统核心: L.T(), L.load(), L.switch() |
| `lua/ulx/xgui/xgui_core.lua` | XGUI 核心: refreshAllPanels(), ULXLanguageChanged hook |
| `lua/ulx/xgui/settings/client.lua` | 客户端设置面板: 语言下拉框 + processModules |
| `lua/ulx/xgui/commands.lua` | 命令面板: buildCommandTree() 用 L.T() 查找 cmd_ 键 |
| `lua/ulx/language/zh-cn.lua` | 中文语言包 (1477 键) |
| `lua/ulx/language/en.lua` | 英文语言包 (915 键) |
| `lua/ulx/language/ru.lua` | 俄语语言包 (915 键, 英文回退) |
| `lua/ulx/language/lzh.lua` | 文言文语言包 (915 键, 英文回退) |

---

## 语言切换后的影响范围

```
                    CLIENT                          │        SERVER
                                                    │
  ┌──────────────────────────────┐                  │  ┌─────────────────────┐
  │ ✅ XGUI 标签 (tab_*)         │                  │  │ ❌ 不受影响          │
  │ ✅ 命令列表名 (cmd_*)        │                  │  │ 服务器语言由          │
  │ ✅ 帮助文本 (help_*)         │                  │  │ settings/server.lua   │
  │ ✅ 分类名 (cat_*)            │                  │  │ 中的设置独立控制      │
  │ ✅ 游戏模式名 (gm_*)         │                  │  │                     │
  │ ✅ 设置面板文本 (set_*)      │                  │  │ 命令反馈用服务器语言  │
  │ ✅ 错误消息 (cmd_*)          │                  │  │ (如 !slap 后的消息)  │
  └──────────────────────────────┘                  │  └─────────────────────┘
                                                    │
  客户端语言 = 管理员自己的 XGUI 面板语言             │  服务器语言 = 全局一个
  切换不影响其他玩家的面板                            │  所有玩家看到相同反馈
```

---

## 潜在问题点

| # | 问题 | 影响 | 状态 |
|---|------|------|:--:|
| 1 | en/ru/lzh 缺少 cmd_/help_ 键 | 切换后 XGUI 显示原始键名 | ✅ 已修复 (915键) |
| 2 | `cmd_bhop_help` vs `help_bhop` 命名不一致 | 特定语言下 help 为空 | ✅ 已修复 |
| 3 | `tab_coord` 在 en/ru/lzh 缺失 | 英文模式坐标标签空白 | ✅ 已修复 |
| 4 | zh-cn 有重复键赋值 | 无效但无害 | ⚠️ 待清理 |
| 5 | ru/lzh 为英文回退 | 俄语/文言文用户看到英文 | ⚠️ 待翻译 |
| 6 | 服务器语言与客户端语言独立 | 切换客户端语言不影响服务器反馈 | ℹ️ 设计如此 |
