# xlib.lua

> **路径**: `lua/ulx/modules/cl/xlib.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI 控件库——VGUI 创建工厂函数集合

## 一、概述
XGUI 的底层 VGUI 控件工厂库，提供简化的控件创建接口。所有 XGUI UI 面板都通过 xlib 构建控件。

## 二、控件工厂
| 函数 | 创建的 VGUI 控件 | 关键特性 |
|------|-----------------|---------|
| `xlib.makecheckbox(t)` | `DCheckBoxLabel` | 支持 repconvar（复制 CVar 双向绑定） |
| `xlib.makelabel(t)` | `DLabel` | 自动换行、tooltip 支持 |
| `xlib.makelistlayout(t)` | `DListLayout` | 可滚动列表布局 |
| `xlib.makebutton(t)` | `DButton` | icon 支持、close 样式、tooltip |
| `xlib.makeframe(t)` | `DFrame` | 居中、标题、皮肤 |
| `xlib.makepropertysheet(t)` | `DPropertySheet` | 标签页面板、Clear 方法 |
| `xlib.maketextbox(t)` | `DTextEntry` | CVar 绑定、多行、tooltip |
| `xlib.makecombobox(t)` | `DComboBox` | 下拉选择框 |
| `xlib.makeslider(t)` | `DSlider` | 数值滑块 |
| `xlib.makeprogressbar(t)` | `DProgressBar` | 进度条 |
| `xlib.makeXpanel(t)` | `DPanel` | 基础面板 |
| `xlib.makecategory(t)` | `DCollapsibleCategory` | 可折叠分类面板 |

## 三、关键特性
- **统一参数表接口**：所有工厂函数接受单一 table 参数 `t`
- **repconvar 双向绑定**：`makecheckbox` 和 `makeslider` 支持与复制 CVar 自动同步
- **tooltip 支持**：所有控件支持 tooltip，自动换行
- **disabled 状态**：统一禁用样式（Alpha 128）

## 四、与原版 ULX 的差异
- 基本沿用原版 XGUI xlib

## 五、优化建议
- 文件长度 ~500+ 行，可拆分为每个控件一个文件
- `repconvar` 绑定逻辑在 `makecheckbox` 中内嵌，代码重复（`makeslider` 也有类似逻辑）

## 六、潜在问题
- `makecheckbox` 中 `SetParent` 被覆盖用于恢复 disabled 状态——如果第三方代码也覆盖 `SetParent` 会冲突
