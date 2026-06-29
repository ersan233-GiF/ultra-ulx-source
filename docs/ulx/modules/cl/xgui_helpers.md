# xgui_helpers.lua

> **路径**: `lua/ulx/modules/cl/xgui_helpers.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI 辅助函数——窗口动画、位置管理、数据分块进度条

## 一、概述
XGUI 主窗口的创建、定位和动画系统。包含 5 种入场/出场动画和窗口位置管理系统。

## 二、关键内容
### 动画系统
| 动画类型 | 值 | 效果 |
|---------|-----|------|
| Fade | 1 | 淡入淡出（默认） |
| Slide from Top | 2 | 从顶部滑入 |
| Slide from Left | 3 | 从左侧滑入 |
| Slide from Bottom | 4 | 从底部滑入 |
| Slide from Right | 5 | 从右侧滑入 |

### 窗口定位
9 宫格定位系统 + x/y 偏移。`xgui.SetPos(pos, xoff, yoff)` 自动计算窗口在屏幕上的位置。

### 数据分块进度
`xgui.chunkbox` — 进度条显示数据接收状态（如 "Getting data: bans - 75%"）。

### 其他
- 键盘焦点管理（`OnTextEntryGetFocus/LoseFocus`）
- 标签页切换动画（fade）

## 三、与原版 ULX 的差异
- 基本沿用原版 XGUI

## 四、优化建议
- 动画队列 `xlib.animQueue_start` 的实现细节在其他文件中，耦合度高
- 位置计算中有大量硬编码数值（610、430 等），与窗口尺寸绑定

## 五、潜在问题
- `SetPos` 中的位置边界检查使用魔数，修改窗口尺寸后需要同步修改
