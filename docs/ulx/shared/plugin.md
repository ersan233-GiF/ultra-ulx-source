# plugin.lua

> **路径**: `lua/ulx/shared/plugin.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 插件系统——插件注册、版本检测、更新检查

## 一、概述
本文件实现 ULib 的插件元数据系统：
1. 插件注册（`ULib.registerPlugin`）
2. 版本字符串生成（`ULib.pluginVersionStr`）
3. 远程更新检查（`ULib.updateCheck`、HTTP fetch）
4. ULib 自身作为插件注册

## 二、关键内容

### 插件数据结构
```lua
ULib.plugins[name] = {
    Name, Version, IsRelease, Author, URL, WorkshopID,
    BuildNumLocal, BuildHidden, BuildNumRemoteURL,
    BuildNumRemoteReceivedCallback,
    WorkshopMounted (自动), BuildNumRemote (自动)
}
```

### 核心函数
| 函数 | 说明 |
|------|------|
| `ULib.registerPlugin(pluginData)` | 注册/合并插件数据，向客户端同步 |
| `ULib.pluginVersionStr(name)` | 生成版本字符串（w=Workshop, d=开发版） |
| `ULib.updateCheck(name, url)` | HTTP 异步检查更新 |

### ULib 自身注册
```lua
ULib.registerPlugin{
    Name = "ULib", Version = "2.72", WorkshopID = 557962238,
    BuildNumRemoteURL = "https://raw.githubusercontent.com/..."
}
```

### 更新检查流程
1. 第一个玩家连接时触发 `PlayerConnect` → `ULibPluginUpdateChecker`
2. 遍历所有已注册插件，对未检查过的发起 HTTP fetch
3. 结果缓存在 `plugin.BuildNumRemote`
4. 每个插件仅检查一次（`if plugin.BuildNumRemote then return nil end`）

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现
- Workshop ID 和 URL 可能实际不同（原版 557962238）

## 四、优化建议
1. **更新检查去重**：每个插件只检查一次，如果网络故障导致 fetch 失败则永远不会重试
2. **HTTP 超时**：未设置 HTTP 超时，网络不可用时可能长时间挂起
3. **客户端同步**：服务端将在 `PlayerInitialSpawn` 向客户端发送所有注册插件

## 五、潜在问题
- 插件更新检查依赖 GitHub raw URL，国内服务器可能无法访问
- `BuildNumLocal = tonumber(ULib.fileRead("ulib.build"))` 如果 `ulib.build` 文件不存在则为 nil
