#!/bin/bash
# Ultra ULX — 运行时级别深度验证
# 检查函数引用、命令注册、网络消息、Hook 回调的一致性
# 用法: bash scripts/validate_deep.sh
set -e

LUA_DIR="lua/ulx"
SRC_DIR="e:/steam/steamapps/common/GarrysMod/garrysmod/ultra ulx 开发调试目录"
ERRORS=0
WARNINGS=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Ultra ULX 运行时深度验证${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# ── 检查1: include() 路径是否真实存在 ──
echo -e "${CYAN}[1/8] 检查 include() 路径有效性...${NC}"
MISSING_INC=""
while IFS= read -r line; do
  file=$(echo "$line" | grep -oP 'include\s*\(\s*"[^"]+\.lua"' | grep -oP '"[^"]+"' | tr -d '"')
  if [ -n "$file" ]; then
    full="$SRC_DIR/$file"
    if [ ! -f "$full" ]; then
      # 检查是否是 lua/ 前缀问题
      full2="$SRC_DIR/lua/$file"
      if [ ! -f "$full2" ]; then
        MISSING_INC="$MISSING_INC\n  $file (引用自 $(echo $line | cut -d: -f1-2))"
        ((ERRORS++))
      fi
    fi
  fi
done < <(grep -rn 'include\s*(' "$LUA_DIR" --include="*.lua" | grep -v "\.history")
if [ -z "$MISSING_INC" ]; then
  echo -e "${GREEN}  ✓ 所有 include 路径有效${NC}"
else
  echo -e "${RED}  ✗ 缺失的 include 文件:${NC}"
  echo -e "$MISSING_INC"
fi
echo ""

# ── 检查2: AddCSLuaFile() 路径是否存在 ──
echo -e "${CYAN}[2/8] 检查 AddCSLuaFile() 路径...${NC}"
MISSING_ACF=""
while IFS= read -r line; do
  file=$(echo "$line" | grep -oP 'AddCSLuaFile\s*\(\s*"[^"]+"' | grep -oP '"[^"]+"' | tr -d '"')
  if [ -n "$file" ]; then
    full="$SRC_DIR/$file"
    [ ! -f "$full" ] && MISSING_ACF="$MISSING_ACF\n  $file" && ((ERRORS++))
  fi
done < <(grep -rn 'AddCSLuaFile' "$LUA_DIR" --include="*.lua" | grep -v "\.history")
if [ -z "$MISSING_ACF" ]; then
  echo -e "${GREEN}  ✓ 所有 AddCSLuaFile 路径有效${NC}"
else
  echo -e "${RED}  ✗ 缺失的 AddCSLuaFile:${NC}"
  echo -e "$MISSING_ACF"
fi
echo ""

# ── 检查3: ulx.command() 回调函数是否存在 ──
echo -e "${CYAN}[3/8] 检查 ulx.command() 回调函数引用...${NC}"
MISSING_CMD_FN=""
# 提取所有 ulx.command(..., ulx.xxx, ...) 引用
while IFS= read -r line; do
  fn=$(echo "$line" | grep -oP 'ulx\.command\s*\([^,]+,\s*"[^"]+",\s*\K[^,)]+' | head -1 | tr -d ' ')
  if [ -n "$fn" ] && [ "$fn" != "nil" ]; then
    # 检查该函数是否在项目中定义
    if ! grep -rq "function\s\+$fn\b" "$LUA_DIR" --include="*.lua" | grep -qv "\.history"; then
      MISSING_CMD_FN="$MISSING_CMD_FN\n  $fn (引用自 $(echo $line | cut -d: -f1):$(echo $line | cut -d: -f2))"
      ((WARNINGS++))
    fi
  fi
done < <(grep -rn 'ulx\.command\s*(' "$LUA_DIR" --include="*.lua" | grep -v "\.history")
if [ -z "$MISSING_CMD_FN" ]; then
  echo -e "${GREEN}  ✓ 所有命令回调函数已定义${NC}"
else
  echo -e "${YELLOW}  ⚠ 可能未定义的命令回调:${NC}"
  echo -e "$MISSING_CMD_FN"
fi
echo ""

# ── 检查4: hook.Add() 回调函数检查 ──
echo -e "${CYAN}[4/8] 检查 hook.Add() 回调函数...${NC}"
MISSING_HOOK_FN=""
while IFS= read -r line; do
  # 提取非匿名函数的 hook.Add
  fn=$(echo "$line" | grep -oP 'hook\.Add\s*\([^,]+,\s*"[^"]*",\s*\K[a-zA-Z_][a-zA-Z0-9_.]*' | head -1)
  if [ -n "$fn" ] && [ "$fn" != "function" ]; then
    # 跳过常见的局部函数（无法跨文件检查）
    if ! grep -rq "function\s\+$fn\b\|local\s\+$fn\s*=\s*function\|$fn\s*=\s*function" "$LUA_DIR" --include="*.lua" | grep -qv "\.history"; then
      # 检查是否是 ULib 内置 hook 名
      if ! echo "$fn" | grep -qE "^(ULib\.|HOOK_)"; then
        MISSING_HOOK_FN="$MISSING_HOOK_FN\n  $fn (hook: $(echo $line | grep -oP '"[^"]*"' | head -1))"
        ((WARNINGS++))
      fi
    fi
  fi
done < <(grep -rn 'hook\.Add\s*(' "$LUA_DIR" --include="*.lua" | grep -v "\.history" | grep -v "function\s*(")
if [ -z "$MISSING_HOOK_FN" ]; then
  echo -e "${GREEN}  ✓ 所有 hook 回调函数已定义${NC}"
else
  echo -e "${YELLOW}  ⚠ 可能未定义的 hook 回调:${NC}"
  echo -e "$MISSING_HOOK_FN"
fi
echo ""

# ── 检查5: net.Receive 与 util.AddNetworkString 配对 ──
echo -e "${CYAN}[5/8] 检查 net 消息收发配对...${NC}"
UNPAIRED_NET=""
# 收集所有 AddNetworkString
declare -A NET_SEND
while IFS= read -r line; do
  msg=$(echo "$line" | grep -oP 'AddNetworkString\s*\(\s*"[^"]+"' | grep -oP '"[^"]+"' | tr -d '"')
  [ -n "$msg" ] && NET_SEND["$msg"]=1
done < <(grep -rn 'AddNetworkString' "$LUA_DIR" --include="*.lua" | grep -v "\.history")

# 收集所有 net.Receive
declare -A NET_RECV
while IFS= read -r line; do
  msg=$(echo "$line" | grep -oP 'net\.Receive\s*\(\s*"[^"]+"' | grep -oP '"[^"]+"' | tr -d '"')
  [ -n "$msg" ] && NET_RECV["$msg"]=1
done < <(grep -rn 'net\.Receive' "$LUA_DIR" --include="*.lua" | grep -v "\.history")

# 检查只发送没收听的
for msg in "${!NET_SEND[@]}"; do
  [ -z "${NET_RECV[$msg]}" ] && UNPAIRED_NET="$UNPAIRED_NET\n  发送但无接收: $msg" && ((WARNINGS++))
done
# 检查只收没发送的
for msg in "${!NET_RECV[@]}"; do
  [ -z "${NET_SEND[$msg]}" ] && UNPAIRED_NET="$UNPAIRED_NET\n  接收但无发送: $msg" && ((WARNINGS++))
done

if [ -z "$UNPAIRED_NET" ]; then
  echo -e "${GREEN}  ✓ 所有 net 消息收发配对${NC}"
else
  echo -e "${YELLOW}  ⚠ 未配对的 net 消息:${NC}"
  echo -e "$UNPAIRED_NET"
fi
echo ""

# ── 检查6: 关键函数是否存在 ──
echo -e "${CYAN}[6/8] 检查关键 API 函数定义...${NC}"
KEY_FUNCTIONS=(
  "ulx.fancyLogAdmin" "ULib.tsay" "ULib.tsayError" "ULib.console"
  "ULib.ucl.query" "ULib.ucl.registerAccess" "ULib.fileRead" "ULib.fileWrite"
  "xgui.addModule" "xgui.addSettingModule" "xgui.T" "xgui.hide" "xgui.show"
)
MISSING_KEY=""
for fn in "${KEY_FUNCTIONS[@]}"; do
  if ! grep -rq "function\s\+${fn//./\\.}\b\|${fn//./\\.}\s*=\s*function" "$LUA_DIR" --include="*.lua" | grep -qv "\.history"; then
    MISSING_KEY="$MISSING_KEY\n  $fn"
    ((ERRORS++))
  fi
done
if [ -z "$MISSING_KEY" ]; then
  echo -e "${GREEN}  ✓ 所有关键 API 函数已定义${NC}"
else
  echo -e "${RED}  ✗ 缺失的关键函数:${NC}"
  echo -e "$MISSING_KEY"
fi
echo ""

# ── 检查7: 模块文件是否存在 (init.lua 中引用的) ──
echo -e "${CYAN}[7/8] 检查模块文件列表完整性...${NC}"
# 读取 ITEM_FILES
ITEM_FILES=$(grep -oP '"[^"]+\.lua"' "$LUA_DIR/items/init.lua" | tr -d '"' | head -8)
MISSING_MOD=""
for f in $ITEM_FILES; do
  if [ ! -f "$SRC_DIR/$LUA_DIR/items/$f" ]; then
    MISSING_MOD="$MISSING_MOD\n  items/$f"
    ((ERRORS++))
  fi
done
# 检查 init.lua 中的模块列表
MOD_FILES=$(grep -oP '"[a-z_]+\.lua"' "$LUA_DIR/init.lua" | tr -d '"')
for f in $MOD_FILES; do
  found=0
  for dir in modules/cl modules/sh modules/sv; do
    [ -f "$SRC_DIR/$LUA_DIR/$dir/$f" ] && found=1 && break
  done
  [ $found -eq 0 ] && MISSING_MOD="$MISSING_MOD\n  modules/*/$f" && ((ERRORS++))
done
if [ -z "$MISSING_MOD" ]; then
  echo -e "${GREEN}  ✓ 所有模块文件存在${NC}"
else
  echo -e "${RED}  ✗ 缺失的模块文件:${NC}"
  echo -e "$MISSING_MOD"
fi
echo ""

# ── 检查8: 重复的函数定义 ──
echo -e "${CYAN}[8/8] 检查重复函数定义...${NC}"
DUP_FNS=$(grep -rnoP 'function\s+\K[a-zA-Z_.]+(?=\s*\()' "$LUA_DIR" --include="*.lua" | grep -v "\.history" | sort | uniq -d | head -10)
if [ -z "$DUP_FNS" ]; then
  echo -e "${GREEN}  ✓ 无重复函数定义${NC}"
else
  echo -e "${YELLOW}  ⚠ 可能重复定义的函数:${NC}"
  for fn in $DUP_FNS; do
    echo "  $fn: $(grep -rln "function $fn" "$LUA_DIR" --include='*.lua' | grep -v '\.history' | tr '\n' ' ')"
  done
  ((WARNINGS++))
fi
echo ""

# ── 汇总 ──
echo -e "${CYAN}========================================${NC}"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
  echo -e "${GREEN}  ✓ 深度验证通过 — 0 错误, 0 警告${NC}"
elif [ $ERRORS -eq 0 ]; then
  echo -e "${YELLOW}  ⚠ ${WARNINGS} 个警告 (需人工确认)${NC}"
else
  echo -e "${RED}  ✗ ${ERRORS} 个错误, ${WARNINGS} 个警告${NC}"
fi
echo -e "${CYAN}========================================${NC}"

exit $ERRORS
