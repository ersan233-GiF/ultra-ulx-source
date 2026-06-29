# rngfix/ent_trigger.lua + sh_rngfix.lua

> **路径**: `lua/autorun/rngfix/`
> **运行端**: 共享 + 服务端
> **职责**: RNG（随机数生成器）修复——可能用于修复 GMod 的随机数同步问题

## 概述
rngfix 是一个第三方库，用于修复 GMod 的随机数生成器在客户端和服务端之间不同步的问题。包含：
- `sh_rngfix.lua` — 共享端修复逻辑
- `ent_trigger.lua` — 实体触发相关
- `rngfix/rngfix/lua/` — 嵌套的修复库

此模块为 Ultra-ULX 引入的依赖项，非 ULX 核心功能。
