# Ultra ULX — 开发心得与踩坑记录

> 私有开发文档 · 最后更新 2026-10-07
> 适用版本：v2.98.52（ULX 3.81 / ULib 2.72 基准）
> 配套仓库：[ultra-ulx-devkit](https://github.com/ersan233-GiF/ultra-ulx-devkit)（GLuaLS 配置 / VS Code 工作区 / 发布工具）

本文是**开发侧**文档。公开仓库 `Ultra-ULX` 已按"去开发化"原则精简，
此处保留架构要点、开发规范与踩过的大坑，供后续开发与换机复用。

---

## 一、项目定位

在保留原版 ULX 全部功能的基础上做深度增强：完全中文化 + 150+ 新命令 + 4 语言
（zh-cn / en / ru / lzh）+ SQLite 持久化惩罚 + BHOP 自动连跳 + 坐标 HUD + 智能道具。
**与服务器上的原版 ULX 共存，删除即恢复**（零侵入设计）。

---

## 二、架构要点（开发必读）

- **6 层加载顺序**：`autorun` → ULib 共享库 → ULX 服务端 → 模块 → 道具 → XGUI → 语言。
- **自定义 hook 系统**（`shared/hook.lua`）：5 级优先级
  （`HOOK_MONITOR_HIGH=-2` … `HOOK_MONITOR_LOW=2`），替换全局 `hook.Call`，
  但**保留原生回退**处理实体钩子与游戏模式函数。
- **模块清单**：`lua/ulx/init.lua` 与 `lua/ulx/cl_init.lua` 各有一份
  `disabledModules` / 模块清单，**改动必须同步两份**（XGUI 命令列表是客户端渲染的）。
  客户端 `cl`/`sh` 模块由 `file.Find("ulx/modules/cl/*.lua")` 自动加载 ——
  **新增一个 `modules/cl/*.lua` 文件即自动生效，无需改清单**；
  但 `xgui/*.lua` 面板需自己在文件末尾调用 `xgui.addModule()` 注册。
- **独立数据目录**：配置统一存 `data/ultra_ulx/`，不污染原版 ULib 数据。
- **共存机制**：`InitPostEntity` 后重注册命令（`UltraULX_ReloadModules`），覆盖原版同名命令。
- **版本号唯一来源**：`lua/ulx/shared/defines.lua` 的 `ulx.VERSION`（及 `VERSION_STR`、`BUILD`），
  须与 `addon.json`、README、CHANGELOG 保持一致。**不要在别处另设版本变量。**

---

## 三、开发规范

### 新增一条命令

1. 在对应模块（`modules/sh/*.lua`）定义 `function ulx.xxx(calling_ply, ...)`
2. `local cmd = ulx.command(CATEGORY, "ulx xxx", ulx.xxx, "!xxx")` + `addParam` + `defaultAccess` + `help`
3. 如需反向命令：`cmd:setOpposite("ulx unxxx", {_, _, true}, "!unxxx")`
   —— **注意 opposite 参数索引从 1 开始含 CallingPlayerArg，且只传 truthy 值**
   （`false`/`0` 不会生效，见大坑 3）
4. **同步 4 种语言**：`ulx/language/{zh-cn,en,ru,lzh}.lua` 都要加对应键，
   否则其他语言显示裸键名。改完跑 `node scripts/check_langs.js` 核对键完整性。

### 模块命名

- `sh_` = 共享（服务端+客户端） / `cl_` = 客户端 / `sv_` = 服务端
- 模块放 `modules/sh|cl|sv/`；`xgui/server/*` 放面板服务端桥接，
  `xgui/*.lua` 放客户端面板本体。

### 提交前必跑

```bash
bash scripts/validate.sh        # 语法/守卫/旧版本号/英文残留
node scripts/check_langs.js     # 4 语言键完整性
bash scripts/check_commands.sh  # 命令回调（如存在）
```

---

## 四、踩过的大坑（v2.72.0 已修复，务必别重蹈）

1. **hook 双重执行（P0）**
   曾在 `hook.Call` 回退原生后又把历史钩子导入 ULib 表，导致所有早于本插件注册的钩子
   **执行两次**，且 `PlayerAuthSpawn` 迁移失效。
   修复：**不再导入历史钩子**，历史钩子由原生系统执行一次。

2. **SQL 转义双重引号（P1）**
   `sql.SQLStr(s)` 默认已带引号，再包一层 `'...'` 变成 `''...''`，
   导致限时禁言 / 警告 / 举报 / 封禁**全部静默写入失败**（不报错，最难查）。
   修复：`"'" .. sql.SQLStr(s, true) .. "'"`。

3. **`setOpposite` 的 falsy 参数失效**
   `setOpposite(..., {false})` / `{_,_,0}` 中的 falsy 值不会覆盖参数，
   导致 `!endmaintenance` 反而开启维护、`!unwhip` 反而重新开扇。
   修复：用独立 `BoolArg` + 传 `true`。

4. **限时/常规语义颠倒**
   `!tmute`（禁言）与 `!mute`、`!tgag`（禁聊）与 `!gag` 语义相反且共享变量冲突。
   修复：统一为 `mute = 禁文字、gag = 禁语音`。

5. **重复定义**
   `community.lua` 与 `admin_ext.lua` 都定义 `ulx.warn`，按加载顺序互相覆盖、行为不一。
   修复：删 community 版，保留数据库持久化版。

6. **PowerShell 中文路径（发布侧）**
   `strip_comments.ps1` 因"发布包"中文路径被 PowerShell 5.1 按 GBK 误读。
   修复：改用 Python `strip_comments.py`（UTF-8 安全）。**发布链路一律走 Python。**

7. **Lua 5.1 无 `continue`**
   GMod 的 Lua 5.1 不支持 `continue` 语句，需用 `goto` 标签或改写条件。
   本地曾出现该不兼容写法。

8. **`x:method and x:method()` 是语法错误**
   方法调用不能用这种短路写法，需显式 `if x.method then x:method() end`。

9. **`file.Write` 不能写 `.jsonl`**
   以及引擎 convar 只能 `RunConsoleCommand`，自建 convar 才可 `SetString`。

10. **引擎跳跃是边沿触发**
    `IN_JUMP` 只有 0→1 才算一次新按压，自动连跳必须处理按住不放的情况。

---

## 五、已知的"文档与实现不符"（待补）

- CHANGELOG 的 v2.98.51 条目写有「客户端文件同步（CRC 比对 + 按需下载）」，
  但截至 v2.98.52 主线**并未实现该机制**（代码中无对应网络消息）。
  → 2026-10-07 已补上**客户端版本自动同步**
  （`modules/cl/version_sync.lua` + `ucl.lua` 的 `clReady` 下发 `ulx.VERSION`），
  机制为"版本不一致则删本地旧 Lua + retry 重连"，与 CRC 按需下载不同，CHANGELOG 描述宜更新。
- 历史上有个 `ulx_bhop_xgui` 网络接收器被当作"死接收器"删除；
  2026-10-07 补齐 BHop 面板时改用三个新消息名（`ulx_bhop_apply` / `ulx_bhop_query` /
  `ulx_bhop_panel_state`），**未复活旧名**，避免与 CHANGELOG 记录冲突。

---

## 六、发布流程（换机后可复用）

1. 改 `lua/ulx/shared/defines.lua` 的 `ulx.VERSION` / `VERSION_STR` / `BUILD`
   + 更新 `CHANGELOG.md` 与 README
2. 开发版 lua → 发布包（`python scripts/strip_comments.py <发布包路径>/lua` 去注释）
3. 打包 zip（内含 `Ultra ULX/` 文件夹）
4. push GitHub + 打 tag + 创建 Release + 上传 zip 附件（公开仓库 `Ultra-ULX`）
5. 私有源库 `ultra-ulx-source` 同步提交源码

---

## 七、下一步规划

- [ ] 继续完善 XGUI 面板（地图投票、设置项）
- [ ] 更多社区命令（投稿/签到等）
- [ ] 数据备份工具（UCL SQLite → 导出）
- [ ] 把 `check_langs.js` 扩展为 i18n 测试脚本（检查 4 语言键完整性之外，
      还能检测未使用的孤儿键与格式占位符 `#i/#A/#T` 是否匹配）
- [ ] CHANGELOG 的"客户端文件同步"描述按实际实现修正

---

## 八、关联仓库

| 仓库 | 用途 |
|------|------|
| `Ultra-ULX`（公开） | 发布包 + 官网 + 面向用户文档 |
| `ultra-ulx-source`（私有，本仓库） | 带注释开发源码 |
| `ultra-ulx-devkit`（私有） | GLuaLS 配置 / VS Code 工作区 / 去注释工具 |
| `ulx-html`（公开） | 下一代管理面板 HTML 布局设计稿 |
