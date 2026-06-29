# vote.lua

> **路径**: `lua/ulx/modules/sh/vote.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 投票系统——通用投票、投票地图、投票踢人、投票封禁、否决系统

## 一、概述
ULX 完整投票系统实现。支持：
1. **通用投票**（`ulx vote`）
2. **投票换图**（`ulx votemap` / `ulx votemap2`）
3. **投票踢人**（`ulx votekick`）
4. **投票封禁**（`ulx voteban`）
5. **投票否决**（`ulx veto`）
6. **停止投票**（`ulx stopvote`）

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx vote` | admin | `<标题> <选项1> <选项2> ...` | 发起通用投票（2-10 选项） |
| `ulx stopvote` | superadmin | — | 停止当前投票 |
| `ulx votemap` | all | `[地图]` | 发起换图投票 |
| `ulx votemap2` | all | — | 发起换图投票（模式 2） |
| `ulx votekick` | all | `<player> [原因]` | 发起踢人投票 |
| `ulx voteban` | all | `<player> [原因]` | 发起封禁投票 |
| `ulx veto` | admin | — | 否决当前投票结果 |

### CVars
| CVar | 默认值 | 说明 |
|------|--------|------|
| `ulx_votemapSuccessratio` | 0.4 | 换图投票通过比率 |
| `ulx_votemapMinvotes` | 3 | 最小投票数 |
| `ulx_votekickSuccessratio` | 0.6 | 踢人投票通过比率 |
| `ulx_votebanSuccessratio` | 0.7 | 封禁投票通过比率 |
| `ulx_voteEcho` | 0 | 是否回显每个投票 |

## 三、关键实现
### 投票流程
1. `ulx.doVote()` 启动投票（标题、选项、回调、超时）
2. 客户端收到 `ulx_vote` net 消息，渲染投票 UI（数字键选择）
3. 玩家按数字键 → `ulx_vote` concommand → `ulx.voteCallback`
4. 所有选民投票完毕或超时 → `ulx.voteDone()` → 回调

### 安全机制
- 每人只能投一票（`ply.ulxVoted` 标志）
- 超时自动结束
- 投票结果按多数原则

## 四、与原版 ULX 的差异
- 新增 `ulx votekick` 和 `ulx voteban`（原版仅 votemap）
- 新增 `ulx veto` 否决系统
- 客户端投票 UI 为 Ultra-ULX 新增（使用数字键绑定）
- `votemap2` 是 Ultra-ULX 新增的改良投票模式

## 五、优化建议
1. `votekick`/`voteban` 的比率和最小票数应是独立 CVar
2. `ulx.voteInProgress` 是全局单例，不支持同时多个投票（设计如此）
3. 客户端投票 UI 硬编码 `slot1`~`slot10` 键位绑定

## 六、潜在问题
- 玩家断线后 `ply.ulxVoted` 不会被清除，但新投票开始时全局清除
- `votemap2` 结果使用 `voteMapDone2` 回调，其中 `shouldChange` 逻辑仅当选项 1 有票时触发
