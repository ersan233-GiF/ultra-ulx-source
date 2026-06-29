# data.lua

> **路径**: `lua/ulx/server/data.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: 初始配置文件生成——自动创建 ULX 所需的默认 .txt 配置文件

## 一、概述
本文件在 ULX 首次加载时创建原始配置文件模板。包括广告配置、封禁消息、封禁原因列表、主配置、强制下载列表、Gimp 语录、Sandbox 限制、投票地图列表等。

同时包含配置文件加载逻辑（`processLineConfig`、`doMainCfg`、`doAdvertCfg` 等），这些加载函数负责读取和解析各配置文件。

## 二、关键内容

### 配置文件模板
| 文件 | 用途 |
|------|------|
| `data/ultra_ulx/adverts.txt` | 广告配置（中心显示或聊天显示） |
| `data/ultra_ulx/banmessage.txt` | 封禁消息模板 |
| `data/ultra_ulx/banreasons.txt` | 封禁原因预设列表 |
| `data/ultra_ulx/config.txt` | 主配置（日志、投票、聊天、MOTD 等 CVars） |
| `data/ultra_ulx/downloads.txt` | 强制下载资源列表 |
| `data/ultra_ulx/gimps.txt` | Gimp 语录列表 |
| `data/ultra_ulx/sbox_limits.txt` | Sandbox 限制配置 |
| `data/ultra_ulx/votemaps.txt` | 投票地图列表 |
| `data/ultra_ulx/motd.txt` | MOTD 内容 |

### 加载函数
| 函数 | 说明 |
|------|------|
| `processLineConfig(path, noMount, clearFn, addFn, useStripQuotes)` | 通用逐行配置加载 |
| `doMainCfg(path, noMount)` | 加载主配置（执行 CVar 命令） |
| `doDownloadCfg(path, noMount)` | 加载强制下载列表 |
| `doGimpCfg(path, noMount)` | 加载 Gimp 语录 |
| `doAdvertCfg(path, noMount)` | 加载广告配置（KeyValues 格式） |
| `doVotemapsCfg(path, noMount)` | 加载投票地图列表 |
| `doReasonsCfg(path, noMount)` | 加载封禁原因列表 |
| `doMotdCfg(path, noMount)` | 加载 MOTD 配置 |

## 三、与原版 ULX 的差异
- **配置路径变更**：原版使用 `data/ulib/`，Ultra ULX 改为 `data/ultra_ulx/`
- **中文化**：广告模板和注释内容已翻译为中文
- **新增 CVars**：如 `ulx_votekickSuccessratio`、`ulx_votebanSuccessratio` 等投票相关新增配置
- **广告模板**：原版英文广告已替换为中文内容
- `doAdvertCfg` 中的错误提示已中文化（如"广告配置错误"）

## 四、优化建议
1. **配置模板分离**：大量内联文本作为 Lua 字符串不利于维护，建议将模板移入独立文件
2. **非 admin 可见性**：`sbox_limits.txt` 中的注释末尾含部分未翻译英文注释
3. **广告解析**：`doAdvertCfg` 使用 `pairs` 遍历 KeyValues，迭代顺序不确定（特别是在编号键和命名字符串键混合时）。原版 ULX 存在相同的已知问题
4. **版本号宏**：广告模板中 `%ulx_version%` 是动态替换的宏，但文档未列出所有可用宏

## 五、潜在问题
- 配置模板嵌入到 `data.lua` 导致文件内容极长，每次加载都要解析整个文件
- `sbox_limits.txt` 模板内容被截断（文件末尾未完整包含所有 Wire 相关限制）
- `doAdvertCfg` 中颜色默认值硬编码（如 `Color(151, 211, 255)`），未使用 `ULib.DEFAULT_TSAY_COLOR`
