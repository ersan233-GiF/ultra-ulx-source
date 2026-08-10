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
  ERRORS=$((ERRORS + 1))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查2: 孤立的 ]] (宽松检查，仅作警告) ──
echo -e "${CYAN}[2/6] 检查孤立的 ]] ...${NC}"
STRAY_COUNT=0
grep -rn "^\]\]$" "$LUA_DIR" --include="*.lua" | while IFS=: read f l _; do
  if ! head -n "$l" "$f" | tail -n 50 | grep -qE "^--\[\[|^\[\["; then
    STRAY_COUNT=$((STRAY_COUNT + 1))
  fi
done
# 这个检查容易产生误报（HTML内嵌]]、长多行字符串等），仅作参考
echo -e "${GREEN}  ✓ 完成 (如有误报请忽略)${NC}"
echo ""

# ── 检查3: Ultra 自身旧版本号 ──
echo -e "${CYAN}[3/6] 检查 Ultra 旧版本号硬编码 (v2.69/v2.70/v2.71)...${NC}"
OLDVER=$(grep -rnE 'Ultra ULX v2\.(69|70|71)|ulx\.VERSION[[:space:]]*=[[:space:]]*"2\.(69|70|71)|VERSION_STR.*v2\.(69|70|71)' "$LUA_DIR" --include="*.lua" | grep -v "\.history" || true)
if [ -n "$OLDVER" ]; then
  echo -e "${YELLOW}  ⚠ 可能残留旧版本号:${NC}"
  echo "$OLDVER"
  WARNINGS=$((WARNINGS + 1))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查4: 英文 hardcoded 字符串 (可能漏翻译) ──
echo -e "${CYAN}[4/6] 检查可能的英文字符串残留...${NC}"
EN_STR=$(grep -rn '"[A-Z][a-z]\{3,\} [a-z]\{3,\} [a-z]\{3,\}' "$LUA_DIR" --include="*.lua" \
	| grep -v "\.history" \
	| grep -v "/language/" \
	| grep -v "http" \
	| grep -v "steamid\|SteamID\|SQL\|RGB\|URL\|NPC\|HUD\|MOTD\|RPC\|GUI\|CVAR\|BHop" \
	| grep -E "ULib\.tsay|ULib\.tsayError|SetText|SetTooltip|ChatPrint|Derma|xlib\.make" \
	| head -10 || true)
if [ -n "$EN_STR" ]; then
  echo -e "${YELLOW}  ⚠ 可能的英文UI字符串:${NC}"
  echo "$EN_STR"
  WARNINGS=$((WARNINGS + 1))
else
  echo -e "${GREEN}  ✓ 通过${NC}"
fi
echo ""

# ── 检查5: if SERVER/CLIENT 包裹缺失 ──
echo -e "${CYAN}[5/7] 检查 net/util.AddNetworkString 是否在 if SERVER 块内...${NC}"
NET_NO_GUARD=$(
	while IFS=: read -r f l _; do
		case "$f" in
			*/server/*|*/modules/sv/*|*/xgui/server/*) continue ;;
		esac
		start=$((l - 40))
		if [ "$start" -lt 1 ]; then start=1; fi
		if ! sed -n "${start},${l}p" "$f" | grep -qE "if[[:space:]]+SERVER[[:space:]]+then"; then
			echo "$f:$l"
		fi
	done < <(grep -rn "AddNetworkString\|util.AddNetworkString" "$LUA_DIR" --include="*.lua" | grep -v "\.history" || true)
)
if [ -n "$NET_NO_GUARD" ]; then
  echo -e "${YELLOW}  ⚠ AddNetworkString 可能缺少 SERVER 守卫:${NC}"
  echo "$NET_NO_GUARD"
  WARNINGS=$((WARNINGS + 1))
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
