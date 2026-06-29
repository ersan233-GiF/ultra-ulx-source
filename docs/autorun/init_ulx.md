# autorun/init_ulx.lua

> **路径**: `lua/autorun/init_ulx.lua`
> **运行端**: 自动判断 (SERVER/CLIENT)
> **职责**: ULX 入口点——路由到服务端或客户端初始化

## 概述
GMod `autorun` 目录下的 ULX 加载入口。检测运行端后加载对应的初始化文件：
- `SERVER` → `include("ulx/init.lua")`
- `CLIENT` → `include("ulx/cl_init.lua")`

⚠️ 与 `autorun/ulx_merged_init.lua` 完全重复。
