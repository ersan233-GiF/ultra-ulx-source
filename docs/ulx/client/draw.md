# draw.lua

> **路径**: `lua/ulx/client/draw.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: 客户端画面绘制——屏幕中央消息（csay）渲染

## 一、概述
实现 `ULib.csayDraw()` 函数，在屏幕中央绘制带淡入淡出效果的文本消息。

## 二、关键内容

### 核心函数
| 函数 | 说明 |
|------|------|
| `ULib.csayDraw(msg, color, duration, fade)` | 在屏幕中央绘制消息（通过 HUDPaint hook） |
| `csayDrawToScreen()` | HUDPaint 回调，计算 alpha 渐变动画并渲染 |

### 动画效果
- **淡入**：前 `fade` 秒 alpha 从 0 渐变到 255
- **保持**：中间显示完整文字
- **淡出**：最后 `fade` 秒 alpha 从 255 渐变到 0
- **渲染**：使用 `TargetID` 字体，屏幕水平居中、上方 25% 处

### 状态管理
- `csayState` 表存储当前消息状态
- 消息过期后自动移除 `HUDPaint` hook

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版 csay 渲染实现

## 四、优化建议
- 无需优化，功能简单可靠

## 五、潜在问题
- 使用 `TargetID` 字体，在部分自定义 HUD 中可能与 TargetID 显示冲突
- 中央消息不支持换行（`\n`）
