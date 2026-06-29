# init.lua (服务端入口)

> **路径**: `lua/ulx/init.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: Ultra ULX 服务端入口——按序加载所有服务端模块

## 加载顺序

```
ulx4_ext → defines → misc → util → hook → tables → player → (服务端 player) → bans → messages → commands → concommand → ...
```

## 初始化流程

1. `file.CreateDir("ulib")` + `file.CreateDir("ultra_ulx")` — 确保数据目录存在
2. `Msg("// Ultra ULX ... Loading... //")` — 启动标记
3. 后续文件逐步注册命令、加载用户数据、初始化 XGUI 等
