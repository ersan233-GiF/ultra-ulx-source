# ulx4_ext.lua

> **路径**: `lua/ulx/shared/ulx4_ext.lua`
> **运行端**: 共享 (SERVER + CLIENT)，但服务端先加载
> **职责**: Ultra-ULX 扩展层——增强 ULib 基础函数（中文时间解析、表操作）

## 一、概述
这是 **Ultra-ULX 独有的扩展层**，在 ULib 原版基础上增强了多个核心函数。此文件在 `ulx/init.lua` 中最先被加载（甚至在 `defines.lua` 之前），确保后续代码使用增强版函数。

## 二、关键内容

### 增强函数
| 函数 | 增强内容 |
|------|---------|
| `ULib.parseTime(str)` | **重写** — 支持中文时间单位：秒、分、小时/时、天、周、月、永久/perm |
| `ULib.table.DeepCopy(t, seen)` | 增强 — 处理循环引用（seen 参数） |
| `ULib.table.Count(t)` | 新增 — 计数表元素 |
| `ULib.table.Merge(t1, t2)` | 新增 — 合并表 |
| `ULib.table.Union(t1, t2)` | 新增 — 并集 |
| `ULib.table.Difference(t1, t2)` | 新增 — 差集 |
| `ULib.table.Intersection(t1, t2)` | 新增 — 交集 |
| `ULib.table.FirstKey(t)` | 新增 — 获取第一个键 |
| `ULib.table.Keys(t)` | 新增 — 获取所有键 |

### 中文时间解析
`parseTime` 支持的中文单位：
- `秒` / `s` — 秒
- `分` / `m` — 分钟 (*60)
- `小`/`时` / `h` — 小时 (*3600)
- `天` / `d` — 天 (*86400)
- `周` / `w` — 周 (*604800)
- `月` / `mo` — 月 (*2592000)
- `永久` / `permanent` / `perm` — 永久（返回 0）

## 三、与原版 ULX 的差异
- **完全新增** — 原版 ULib 没有 `ulx4_ext.lua` 文件
- `parseTime` 是社区改版的常见增强项（Exsto, ULX Custom 等都有类似改动）
- `ULib.table.*` 新增函数填补了原版 ULib 缺失的常用表操作

## 四、优化建议
1. **中文匹配脆弱**：`parseTime` 中的字符匹配 `[a-z%E2%80%8B%E5%88%86%E9%92%9F%E5%B0%8F%E6%97%B6%E5%A4%A9%E5%91%A8%E6%9C%88]` 极不可靠——中文字符是多字节 UTF-8 序列，单字节匹配会出问题。应用 `utf8` 库或改用子串匹配
2. **默认单位不一致**：无单位的纯数字默认按分钟计算，但英文惯例是秒，这可能导致混淆
3. **月定义不精确**：2592000 秒 = 30 天，不符合实际月份长度

## 五、潜在问题
- `parseTime` 中 `if c:match("[a-z%E2%80%8B%E5%88%86%E9%92%9F%E5%B0%8F%E6%97%B6%E5%A4%A9%E5%91%A8%E6%9C%88]")` 使用了零宽空格 `%E2%80%8B`、以及中文 "分"=E5 88 86、"钟"=E9 92 9F 等字符的**单字节**匹配，这在 Lua 的模式匹配中可能产生意外行为。正确做法是用 `string.find` 或子串比较
- `DeepCopy` 的循环引用处理使用了 `seen` 表，但 `ULib.table.DeepCopy(k, seen)` 对 key 也做深拷贝可能改变表结构
