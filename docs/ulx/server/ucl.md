# ucl.lua

> **路径**: `lua/ulx/server/ucl.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: UCL (ULib Access Control List) 权限系统——用户/组管理、权限查询、SQLite 持久化

## 一、概述
本文件实现 ULib 的权限控制列表（UCL）系统，是整个 ULX 权限体系的核心：
1. 用户权限存储（SQLite `ulib_users` 表）和组权限（`data/ultra_ulx/groups.txt`）
2. 权限继承链（`inherit_from`）和权限查询（`ucl.query`）
3. 用户/组数据保存和备份

## 二、关键内容

### 默认权限组
```
user → (无继承)
operator → (继承 user)
admin → (继承 operator)
superadmin → (继承 admin)
```

### SQLite 表结构
```sql
ulib_users (steamid TEXT PRIMARY KEY, name TEXT, usergroup TEXT DEFAULT "user", allow TEXT, deny TEXT)
```
- `allow` / `deny` 以 JSON 字符串存储

### Groups.txt 格式
```
"groupname" {
    "allow" { "ulx kick" ... }
    "inherit_from" "parentgroup"
    "can_target" "!%admin"
}
```

### 核心函数
| 函数 | 说明 |
|------|------|
| `ucl.saveGroups()` | 保存组配置到 `data/ultra_ulx/groups.txt` |
| `ucl.saveUsers()` | 批量保存所有用户 |
| `ucl.saveUser(steamid, userInfo)` | 保存单个用户到 SQLite |
| `ucl.deleteUser(steamid)` | 删除用户 |
| `ucl.deleteUsers()` | 清空所有用户 |
| `ucl.query(ply, access)` | 查询玩家是否拥有某权限 |
| `ucl.registerAccess(access, default, desc, category)` | 注册权限标签 |
| `ucl.groupInheritsFrom(group)` | 获取组继承链 |
| `reloadGroups()` | 重新加载组配置（含错误恢复） |
| `saveAccessStringRegistration()` | 保存已注册权限列表 |

### 配置路径
- 用户数据：SQLite `ulib_users` 表（原版用 `data/ulib/users.txt`）
- 组数据：`data/ultra_ulx/groups.txt`
- 注册权限：`data/ultra_ulx/misc_registered.txt`
- 启动时自动从 `data/ulib/` 迁移旧数据到 `data/ultra_ulx/`

## 三、与原版 ULX 的差异
- **重大变化**：用户数据存储从 `users.txt` (KeyValues) 迁移到 **SQLite** (`ulib_users` 表)！
  - 原版使用文件 KeyValues 格式，Ultra-ULX 使用 SQLite REPLACE INTO
  - `allow`/`deny` 字段从 KeyValues 子表改为 JSON 字符串
- `defaultGroupsText` 中有注释格式的差异
- 继承了原版 `reloadGroups` 的错误恢复机制

## 四、优化建议
1. **SQLite 性能**：改用 SQLite 是好改进，但 `saveUser` 中每次 REPLACE 都有 `util.TableToJSON` + SQL 构造的开销。高频修改场景建议批量事务
2. **JSON 注入风险**：`allow`/`deny` 以 JSON 存储再用 `escape()` 写入 SQL，双序列化链（Lua→JSON→SQL 字符串→SQLite）增加了出错风险。建议直接用 SQLite 的 JSON1 扩展
3. **权限查询缓存**：`ucl.query` 可能被高频调用（每个命令执行前），但内部遍历权限表可能较慢，建议为活跃玩家添加查询结果缓存（已在原版 ULX 社区改版中存在类似优化）
4. **备份管理**：`backups_to_keep = 30` 定义了但未见实际使用（可能在其他文件中实现）
5. **`reloadGroups` 循环继承检测**：代码中检测了循环继承（`groupInheritsFrom` 循环遍历），但在检测到循环时仅设置 `inherit_from = nil` 而非报错

## 五、潜在问题
- **权限回退无事务**：`reloadGroups` 在检测到错误时直接覆盖文件内容，缺少原子性保证
- **SQL 迁移未做**：如果之前使用了旧版 ULib（KeyValues 格式），没有看到从 `users.txt` 迁移到 SQLite 的代码（旧版 ban 有迁移，但用户似乎没有）
- `escape()` 函数直接调用 `sql.SQLStr`，但 `allow`/`deny` 中的 JSON 可能包含特殊字符
- `ucl.query` 中未找到实现（可能在 `sh_ucl.lua` 的共享部分定义）
