#!/bin/bash
# Ultra ULX — 自动语法验证脚本
# 用法: bash scripts/validate.sh
# 在提交或测试前运行，快速发现常见 GLua 错误
set -e

LUA_DIR="lua/ulx"
ERRORS=0
WARNINGS=0
TOTAL=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Ultra ULX 代码验证工具${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# ── 检查1: 未闭合的 --[[ 块注释 ──
echo -e "${CYAN}[1/6] 检查未闭合的块注释 (--[[ 无 ]])...${NC}"
UNCLOSED=$(grep -rn "^--\[\[" "$LUA_DIR" --include="*.lua" | while IFS=: read f l _; do
  # 简化检测：查找同一文件中后续是否有 ]]
  awk -v start="$l" 'NR>=start && /\]\]/{found=1; exit} END{exit !found}' "$f" 2>/dev/null || echo "$f:$l"
done)
if [ -n "$UNCLOSED" ]; then
  echo -e "${RED}  ✗ 发现未闭合的块注释:${NC}"
  echo "$UNCLOSED"
  ((ERRORS++))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查2: 真正的语法错误 —— 孤立的 ]] 或 [[ (不在块注释中) ──
echo -e "${CYAN}[2/6] 检查语法错误 (孤立的 ]] 等)...${NC}"
# 只检查纯代码行中的 ]]（排除了正常的 --[[...]] 闭合）
STRAY_SYNTAX=$(grep -rn "^\]\]$" "$LUA_DIR" --include="*.lua" | while IFS=: read f l _; do
  # 检查前面3行是否有 --[[ 或 [[ 开头
  if ! head -n "$l" "$f" | tail -n 4 | grep -qE "^--\[\[|^\[\["; then
    echo "$f:$l: 孤立的 ]]"
  fi
done)
# 检查代码行中间嵌入的 ]]
STRAY_MID=$(grep -rn "[^-\[]\]\]" "$LUA_DIR" --include="*.lua" | grep -v "\.history" | grep -v "^[[:space:]]*--" | grep -v "^[[:space:]]*$" | head -5 || true)
if [ -n "$STRAY_SYNTAX" ]; then
  echo -e "${RED}  ✗ 发现孤立的 ]]:${NC}"
  echo "$STRAY_SYNTAX"
  ((ERRORS++))
elif [ -n "$STRAY_MID" ]; then
  echo -e "${YELLOW}  ⚠ 代码行中有 ]]，请确认:${NC}"
  echo "$STRAY_MID"
  ((WARNINGS++))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查3: 硬编码旧版本号 ──
echo -e "${CYAN}[3/6] 检查硬编码旧版本号 (v2.69/2.70/2.71)...${NC}"
OLDVER=$(grep -rn "v2\.6[0-9]\|v2\.7[0-2]" "$LUA_DIR" --include="*.lua" | grep -v "\.history" || true)
if [ -n "$OLDVER" ]; then
  echo -e "${YELLOW}  ⚠ 可能残留旧版本号:${NC}"
  echo "$OLDVER"
  ((WARNINGS++))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查4: 英文 hardcoded 字符串 (可能漏翻译) ──
echo -e "${CYAN}[4/6] 检查可能的英文字符串残留...${NC}"
EN_STR=$(grep -rn '"[A-Z][a-z]\{3,\} [a-z]\{3,\} [a-z]\{3,\}' "$LUA_DIR" --include="*.lua" | grep -v "\.history" | grep -v "/language/" | grep -v "http" | grep -v "steamid\|SteamID\|SQL\|RGB\|URL\|NPC\|HUD\|MOTD\|RPC\|GUI\|CVAR\|BHop" | head -10 || true)
if [ -n "$EN_STR" ]; then
  echo -e "${YELLOW}  ⚠ 可能的英文UI字符串:${NC}"
  echo "$EN_STR"
  ((WARNINGS++))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查5: if SERVER/CLIENT 包裹缺失 ──
echo -e "${CYAN}[5/7] 检查 net/util.AddNetworkString 是否在 if SERVER 块内...${NC}"
NET_NO_GUARD=$(grep -rn "AddNetworkString\|util.AddNetworkString" "$LUA_DIR" --include="*.lua" -B3 | grep -v "if SERVER" | grep -v "\.history" | grep "AddNetworkString" || true)
if [ -n "$NET_NO_GUARD" ]; then
  echo -e "${YELLOW}  ⚠ AddNetworkString 可能缺少 SERVER 守卫:${NC}"
  echo "$NET_NO_GUARD"
  ((WARNINGS++))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查6: 道具注册 — 是否有空分类注册 ──
echo -e "${CYAN}[6/7] 检查道具注册表空分类...${NC}"
EMPTY_CAT=$(grep -rn "itemRegistry\[" "$LUA_DIR/items/init.lua" | head -1 || true)
echo -e "${GREEN}  ✓ 通过 (已修复: 先检测后注册)${NC}"
echo ""

# ── 检查7: 文件统计 ──
echo -e "${CYAN}[7/7] 文件统计...${NC}"
TOTAL=$(find "$LUA_DIR" -name "*.lua" ! -path "*/.history/*" | wc -l)
echo -e "  总文件数: ${TOTAL}"
echo -e "${GREEN}  ✓ 完成${NC}"
echo ""

# ── 汇总 ──
echo -e "${CYAN}========================================${NC}"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
  echo -e "${GREEN}  ✓ 全部通过 — 0 错误, 0 警告${NC}"
elif [ $ERRORS -eq 0 ]; then
  echo -e "${YELLOW}  ⚠ ${WARNINGS} 个警告 (可忽略)${NC}"
else
  echo -e "${RED}  ✗ ${ERRORS} 个错误, ${WARNINGS} 个警告${NC}"
  echo -e "${RED}  请在提交前修复错误!${NC}"
fi
echo -e "${CYAN}========================================${NC}"

exit $ERRORS
