# motdmenu.lua

> **路径**: `lua/ulx/modules/cl/motdmenu.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: MOTD 客户端渲染——HTML 模板引擎 + DHTML 窗口

## 一、概述
MOTD 系统客户端实现，负责在玩家屏幕上显示欢迎页面（HTML 格式）。核心功能：
1. 接收服务端发送的 MOTD 数据（`ulx.rcvMotd`）
2. 使用 HTML 模板引擎渲染 MOTD（`ulx.generateMotdHTML`）
3. 创建 DFrame + DHTML 窗口显示

## 二、关键内容
### Motd 模式
| 模式 | 值 | 渲染方式 |
|------|-----|---------|
| FILE | "1" | 读取本地 `data/ultra_ulx/motd.txt` 并设入 HTML |
| GENERATOR | "2" | 调用 `ulx.generateMotdHTML()` 动态生成 |
| URL | "3" | 使用 `DHTML:OpenURL()` 打开网页 |

### HTML 模板引擎
内置完整的 HTML/CSS 模板系统，支持：
- `{{style.colors.*}}`、`{{style.fonts.*}}`、`{{style.borders.*}}` 变量替换
- 服务端名称 `%hostname%` 动态替换
- 多节结构（header → sections → footer）

## 三、与原版 ULX 的差异
- 基本沿用原版 XGUI MOTD 模板
- 标题使用翻译系统 `xgui_motd_title`

## 四、优化建议
- HTML 模板使用 Lua 字符串拼接，每帧渲染开销大
- 模板中的 `gsub` 调用次数多（每个变量一次），可合并为单次 `gsub` 表查找

## 五、潜在问题
- `url` 变量使用了模块级全局（不是 local），可能导致并发问题
