# phys.lua

> **路径**: `lua/ulx/server/phys.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: 物理辅助函数——加速度/力应用、slap 物理效果

## 一、概述
本文件提供了一组物理辅助函数，用于对实体施加加速度或力。被 slap、bhop 等模块调用。

## 二、关键内容

### 函数清单
| 函数 | 说明 |
|------|------|
| `ULib.applyAccel(ent, magnitude, direction, dTime)` | 施加加速度：VPHYSICS 实体转为力，其他实体直接设速度 |
| `ULib.applyForce(ent, magnitude, direction, dTime)` | 施力：VPHYSICS 直接用 `ApplyForceCenter`，其他先算质量再转加速度 |
| `ULib.applyAccelInCurDirection(ent, magnitude, dTime)` | 沿当前速度方向施加加速度 |
| `ULib.applyForceInCurDirection(ent, magnitude, dTime)` | 沿当前速度方向施力 |

## 三、与原版 ULX 的差异
- 完全沿用 ULib 原版物理函数，未做改动

## 四、优化建议
- `applyForce` 中非 VPHYSICS 实体使用 `ent:GetPhysicsObject()` 获取质量，若物理对象无效则默认 mass=1，可能导致表现不一致
- 所有函数在执行前都调用 `IsValid(ent)` 检查，但 `applyForceInCurDirection` / `applyAccelInCurDirection` 中未检查 `ent:GetVelocity()` 返回是否有效

## 五、潜在问题
- 无重大 bug，这是经过长期测试的成熟物理辅助代码
