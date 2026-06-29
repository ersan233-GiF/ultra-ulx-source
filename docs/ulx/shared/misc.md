# misc.lua

> **路径**: `lua/ulx/shared/misc.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 通用工具函数——字符串分割、注释去除、模式安全化、端口解析

## 一、概述
本文件提供 ULib 的非 HL2 特定通用工具函数（区别于 `util.lua` 中的 HL2 特定函数）。

## 二、关键内容

### 函数清单
| 函数 | 说明 |
|------|------|
| `ULib.explode(separator, str, limit)` | 按分隔符分割字符串返回表 |
| `ULib.stripComments(str, comment, blockcommentbeg, blockcommentend)` | 去除代码注释（支持行注释和块注释） |
| `ULib.makePatternSafe(str)` | 转义 Lua 模式特殊字符 |
| `ULib.stripQuotes(s)` | 去除字符串首尾引号和空白 |
| `ULib.unescapeBackslash(s)` | 将 `\\` 转换为 `\` |
| `ULib.splitPort(ipAndPort)` | 分离 IP:Port 格式字符串 |

## 三、与原版 ULX 的差异
- 完全沿用 ULib 原版实现，未做改动

## 四、优化建议
- `stripComments` 中的块注释处理逻辑复杂且有多个 `gsub` 调用，可能在某些边缘情况下（如嵌套注释）行为不正确
- `makePatternSafe` 对所有正则元字符都转义，但 `stripComments` 中却用它来处理用户输入的注释符号——这是安全的做法

## 五、潜在问题
- 无已知 bug，这是经过长期测试的成熟工具代码
