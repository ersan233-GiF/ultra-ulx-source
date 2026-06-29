# cl_init.lua

> **路径**: `lua/ulx/cl_init.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: ULX 客户端入口——按序加载客户端所需模块

## 加载顺序

```
defines → misc → util → hook → tables → cl_commands → messages → player → cl_util → draw → commands → sh_ucl → plugin → cami_global → cami_ulib → language
```

其中 `plugin.lua` 会进一步触发 XGUI 和 items 子模块的自动发现加载。
