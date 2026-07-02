# ulx/shared/language.lua - 多语言系统

> **路径**: `lua/ulx/shared/language.lua`
> **类型**: SHARED
> **功能**: 多语言翻译加载、切换、缓存

## 支持语言

| 代码 | 名称 | 文件 |
|------|------|------|
| zh-cn | 简体中文 | `language/zh-cn.lua` |
| en | English | `language/en.lua` |
| ru | Русский | `language/ru.lua` |
| lzh | 文言文 | `language/lzh.lua` |

## API

### `ULib.ulx_lang.T(key, ...)`
获取翻译文本。支持 `string.format` 参数。

### `ULib.ulx_lang.load(lang)`
加载指定语言文件。用 `pcall(include)` 安全加载, 失败时回退到旧数据。

### `ULib.ulx_lang.switch(lang)`
切换语言并触发 `ULXLanguageChanged` hook。

### `ULib.ulx_lang.saveClientLang(lang)` [CLIENT]
保存语言选择到 `ultra_ulx/language.txt` 和 xgui 设置。

### `ULib.ulx_lang.loadCachedLang()` [CLIENT]
从缓存文件或 xgui 设置恢复语言。

## v3.81 优化

**合并 SERVER/CLIENT 重复分支**: `L.load()` 原本有 `if SERVER...else...` 两个完全相同的 `pcall(include, ...)` 分支。合并为单一分支。

**合并 CLIENT 代码块**: 两个 `if CLIENT then` 块合并为一个。
