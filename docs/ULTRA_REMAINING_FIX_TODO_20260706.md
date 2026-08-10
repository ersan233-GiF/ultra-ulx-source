# Ultra ULX Remaining Fix TODO - 2026-07-06

基准：

- ULX: `D:\下载\github下载\ulx`，commit `2278df2`
- ULib: `D:\下载\github下载\ulib`，commit `147657e`

## 本轮已完成

1. 语言 key 补齐：补入 20 个代码直接引用但缺失的 key，覆盖 `zh-cn`、`en`、`ru`、`lzh`。
2. 语言文件去重：保留每个 key 最后一次赋值，四种语言均为 1645 个 key，内部无重复赋值。
3. 开发校验模式：`ULib.RELEASE = false`，恢复开发期 `fancyLogKeyed()` 参数校验。
4. 版本口径统一：`ulx.VERSION = "2.98.50"`，`ulx.BASE_ULX = "3.81"`，`ulx.BASE_ULIB = "2.72"`，`addon.json` 与代码版本一致。
5. `ulx version` 修复：命令现在显示 Ultra 版本与 ULX/ULib 基准版本，不再把兼容层 `ulx.version` 当作 Ultra 版本。
6. 构建号恢复：根目录补回 `ulx.build`、`ulib.build`，并在 `addon.json` ignore 中排除。
7. 许可证恢复：根目录补回官方 `LICENSE.md`。
8. ULib 路径兼容 shim：新增 `lua/autorun/ulib_init.lua`、`lua/ulib/init.lua`、`lua/ulib/cl_init.lua`，并补齐官方 `lua/ulib/shared`、`lua/ulib/server`、`lua/ulib/client` 路径的安全 no-op/入口加载转发文件。
9. Windows 校验链：新增 `scripts/validate.ps1`，覆盖 JSON、版本/build/license、语言 key/重复、代码语言引用、literal include/AddCSLuaFile 路径。
10. 文档口径清理：修正 README、addon 元数据文档、XGUI/defines/util 相关文档中的旧版本号、旧 shared 定义文件名、旧 addon 元数据描述。
11. Bash/Node 校验链恢复：`bash`、`node`、`npm` 可用；`scripts/validate.sh` 与 `scripts/check_langs.js` 已可正常运行。
12. 用户可见英文残留清理：XGUI 加载进度、votemap 输出、改名限制提示、debugdump 输出已迁移到语言表。

## 当前校验结果

命令：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\validate.ps1
```

结果：

- JSON: `addon.json`、`.gluarc.json` 均可解析。
- 版本/build/license: 通过。
- 语言表：`zh-cn`、`en`、`ru`、`lzh` 均为 1645 key，缺失 0，重复 0。
- literal include/AddCSLuaFile 路径：缺失 0。
- 总结：0 error，0 warning。
- `node scripts\check_langs.js`：四种语言完整对齐。
- `bash scripts/validate.sh`：0 error，0 warning。

## 剩余待办

1. 运行真实 GLua 语法/运行时验证。
   当前机器仍缺少 `lua`、`luacheck`，静态校验不能替代 Garry's Mod 内部加载测试。下一步需要在本地 GMod 服务端加载一次，重点看启动期 `ErrorNoHalt`、语言 key 参数校验、XGUI 初始化、ULib shim 是否与第三方 addon include 路径兼容。

2. 可选：正式发布文档重写。
   当前已修正会误导开发的明显旧口径；历史优化报告、更新日志中保留旧版本章节属于历史记录。如果要作为公开发布文档，需要另开一轮按读者视角重写。

## 已确认不列为问题

- `lua/ulx/shared/commands.lua` 已包含官方近期的 `_u` 路由修复和 `HOOK_POST_TRANSLATED_COMMAND` 的 `callResult` 参数。
- `lua/ulx/server/srv_util.lua` 已包含官方 ULib 的复制 cvar 压缩分片同步方案。
- `lua/ulx/shared/cami_global.lua` 与官方 CAMI 逻辑一致，主要差异是注释/空行减少。
- `lua/ulx/server/log.lua` 已修正官方原版的字符串日期比较问题，当前使用 `dateToNum()` 比较。
