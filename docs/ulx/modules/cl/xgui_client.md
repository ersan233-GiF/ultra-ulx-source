# xgui_client.lua

> **路径**: `lua/ulx/modules/cl/xgui_client.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI 客户端核心——模块系统、数据管理、离线模式

## 一、概述
XGUI 管理面板的客户端核心框架。管理所有 XGUI 模块（tab/setting/submodule）的注册、初始化、数据流和 UI 渲染。

## 二、关键内容
### 模块系统
| 函数 | 说明 |
|------|------|
| `xgui.addModule(name, panel, icon, access, tooltip)` | 注册主标签页模块 |
| `xgui.addSettingModule(name, panel, icon, access, tooltip)` | 注册设置标签页模块 |
| `xgui.addSubModule(name, panel, access, mtype)` | 注册子模块 |
| `xgui.checkModuleExists(name, table)` | 检查模块是否已存在 |
| `xgui.processModules()` | 处理所有模块（构建标签页） |

### 数据系统
| 函数 | 说明 |
|------|------|
| `xgui.prepareDataType(dtype, location)` | 注册数据类型（带 hook） |
| `xgui.hookEvent(dtype, event, func, name)` | 注册数据事件回调 |
| `xgui.saveClientSettings()` | 保存客户端设置到 `data/ultra_ulx/xgui_settings.txt` |

### 初始化流程
1. `xgui.init(ply)` — 本地玩家就绪后触发
2. 加载客户端设置
3. 构建基础窗口框架
4. 加载所有 XGUI 模块
5. 请求服务端数据（`_xgui getInstalled`）
6. 定时重试（2 秒后）

### 离线模式
- 如果服务端 XGUI 未正确初始化，弹出离线模式警告
- 允许"重试"或"离线模式"继续（部分功能受限）

## 三、与原版 ULX 的差异
- 基本沿用原版 XGUI 客户端
- 设置路径从 `data/ulx/` 改为 `data/ultra_ulx/`

## 四、优化建议
- `checkNotInstalled` 中的离线警告框代码冗长（约 60 行），可抽取为独立函数
- 模块注册的去重使用遍历+移除+重新插入，效率 O(n)

## 五、潜在问题
- `xgui.saveClientSettings` 使用 `ULib.makeKeyValues` 序列化，但嵌套表可能不完整
