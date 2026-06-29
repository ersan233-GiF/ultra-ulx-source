# votemap.lua

> **路径**: `lua/ulx/modules/sv/votemap.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: 换图投票系统服务端——地图列表管理、投票逻辑、否决机制

## 一、概述
换图投票系统服务端完整实现。管理投票地图池、投票流程和否决倒计时。

## 二、CVars
| CVar | 默认值 | 说明 |
|------|--------|------|
| `ulx_votemapEnabled` | 1 | 是否启用换图投票 |
| `ulx_votemapMintime` | 10 | 换图后 N 分钟内禁止投票 |
| `ulx_votemapWaittime` | 5 | 更改投票需等待 N 分钟 |
| `ulx_votemapVetotime` | 30 | 管理员否决倒计时（秒） |
| `ulx_votemapMapmode` | 1 | 1=全部地图, 2=仅指定地图 |

## 三、关键实现
### 地图池模式
- **模式 1**：扫描 `maps/*.bsp`，排除 `votemaps.txt` 中指定的地图
- **模式 2**：仅使用 `votemaps.txt` 中列出的地图

### 投票流程
1. 玩家 `ulx votemap <id/name>` 发起投票
2. 检查时间限制（换图后冷却、改票冷却）
3. 计票系统（`mapvotes`）
4. 达到比率和最小票数后触发换图倒计时
5. 30 秒否决窗口期（管理员 `ulx veto`）
6. 到期自动换图

### 否决机制
- 设置 `ulx.timedVeto` 定时器
- `ULXVetoChanged` hook 通知监听者

## 四、与原版 ULX 的差异
- 基本沿用原版
- 中文错误提示

## 五、潜在问题
- `string.FormattedTime` 函数名拼写 — GMod 实际 API 是 `string.FormattedTime` 还是 `string.NiceTime`？需验证
