# end.lua

> **路径**: `lua/ulx/server/end.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: ULX 加载收尾——触发 `ULXDoneLoading` hook 并执行初始配置

## 一、概述
本文件在 `ulx/init.lua` 的最后被加载（`include("ulx/server/end.lua")`），标志着 ULX 所有核心模块加载完成。其主要工作是：
1. 触发 `ULXDoneLoading` hook（通知其他模块 ULX 已就绪）
2. 检查并创建初始配置文件
3. 执行 `data/ultra_ulx/config.txt` 中的配置命令

## 二、关键内容

### 流程
1. 调用 `hook.Call(ulx.HOOK_ULXDONELOADING)` 通知所有监听者
2. 检测每个配置文件是否存在，不存在则用 `data.lua` 中的模板创建
3. 执行所有配置文件（主配置、地图/模式特定配置）
4. 输出加载完成日志

### Hook
- `ULXDoneLoading` — 自定义 hook，在 ULX 就绪后触发

## 三、与原版 ULX 的差异
- 配置文件路径从 `data/ulib/` 改为 `data/ultra_ulx/`
- 增加了按地图和按游戏模式加载配置的支持

## 四、优化建议
1. **错误恢复**：配置文件解析失败时应降级到默认配置而非崩溃
2. **性能**：`doMainCfg` 使用 `ULib.execStringULib` 逐行执行，每行可能触发多次 net 同步，建议批量执行
3. **日志**：配置文件加载失败时建议输出更明确的错误信息

## 五、潜在问题
- 如果 `doMainCfg` 执行时某些模块尚未初始化，可能导致配置不生效
- 配置文件被破坏时可能导致 ULX 完全无法工作
