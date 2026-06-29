# language.lua

> **路径**: `lua/ulx/shared/language.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: Ultra-ULX 多语言系统——加载、切换、缓存语言包

## 一、概述
本文件实现了 Ultra-ULX 的多语言系统，是 Ultra-ULX **特色功能**之一：
1. 支持 4 种语言：简体中文、English、文言文、Русский
2. 服务端通过 CVar `ulx_language` 控制语言
3. 客户端本地缓存语言选择（`ultra_ulx/language.txt`）
4. `ULib.ulx_lang.T()` 函数提供翻译字符串查找

## 二、关键内容

### 数据结构
| 字段 | 说明 |
|------|------|
| `ULib.ulx_lang.available` | 可用语言列表 `{"zh-cn", "en", "ru", "lzh"}` |
| `ULib.ulx_lang.names` | 语言显示名映射 |
| `ULib.ulx_lang.data` | 当前加载的翻译数据表（key→翻译文本） |
| `ULib.ulx_lang.current` | 当前语言代码 |

### 核心函数
| 函数 | 说明 |
|------|------|
| `L.T(key, ...)` | 翻译查找：`L.data[key]` 或返回 key 本身（fallback） |
| `L.load(lang)` | 加载语言文件，失败时回退到旧数据 |
| `L.switch(lang)` | 切换语言并触发 `ULXLanguageChanged` hook |
| `L.saveClientLang(lang)` | 客户端保存语言选择 |
| `L.loadCachedLang()` | 客户端加载缓存的语言（优先级：语言文件 → xgui 设置 → 默认 zh-cn） |

### 客户端
- 启动时自动加载缓存语言
- 注册 `ulx_lang` 控制台命令供客户端切换
- 语言缓存存储在 `ultra_ulx/language.txt`（DATA 路径）

### 服务端
- `ulx.convar("language", "zh-cn", ...)` 创建 CVar
- 监听 `ULibReplicatedCvarChanged`，仅允许 SuperAdmin 切换语言
- 切换后广播通知

## 三、与原版 ULX 的差异
- **完全新增** — 原版 ULX 没有多语言系统
- 语言文件存储在 `ulx/language/` 目录
- 服务端的 `switch` 逻辑集成在 `ulx/init.lua` 中而非此文件

## 四、优化建议
1. **翻译 fallback**：`L.T()` 在找不到翻译时返回原 key，但某些 key 是冗长的英文描述——建议返回空字符串或缩略版
2. **语言加载**：`L.load()` 中 SERVER 和 CLIENT 分支代码完全相同（都调用 `pcall(include, ...)`），可以合并
3. **错误恢复**：加载语言文件失败时回退到旧数据，但如果旧数据也为空，系统将完全无法显示文字

## 五、潜在问题
- `saveClientLang` 会同时写入两个位置（`ultra_ulx/language.txt` 和 `xgui.settings`），可能产生不一致
- 如果没有 xgui 加载，`xgui.saveClientSettings` 会出错（代码中已有 nil 检查）
