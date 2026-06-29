# userhelp.lua

> **路径**: `lua/ulx/modules/sh/userhelp.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: 用户管理帮助文本——详细的 UCL 权限系统说明文档

## 一、概述
包含 ULX 用户管理系统的完整英文文档。当用户执行 `ulx usermanagementhelp` 或通过 XGUI 查看时显示。

## 二、内容
详细介绍了：
- UCL 权限系统基础概念（allow/deny 列表）
- 用户组继承机制
- 权限标签（access tags）语法
- 免疫和目标限制系统
- 各管理命令的使用示例

## 三、与原版 ULX 的差异
- 完全沿用原版英文文档
- 未中文化

## 四、优化建议
- 建议翻译为中文并在 language 系统中注册
- 可考虑用 XGUI 面板替代纯文本帮助

## 五、潜在问题
- 长文本直接通过 `Msg()` 逐行输出，在客户端控制台可能被截断
