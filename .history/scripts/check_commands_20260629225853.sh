#!/bin/bash
# Ultra ULX — 命令有效性验证
# 检查每个 ulx.command() 的回调函数是否真实存在
LUA_DIR="lua/ulx"
SRC_DIR="e:/steam/steamapps/common/GarrysMod/garrysmod/ultra ulx 开发调试目录"
TOTAL=0 BROKEN=0

echo "========================================"
echo "  Ultra ULX 命令有效性检查"
echo "========================================"
echo ""

# 提取所有命令注册:  分类, 命令名, 回调函数, 快捷方式
grep -rn 'ulx\.command\s*(' "$LUA_DIR" --include="*.lua" | grep -v "\.history" | grep -v "function ulx.command" | while IFS= read -r line; do
  file=$(echo "$line" | cut -d: -f1)
  lnum=$(echo "$line" | cut -d: -f2)
  
  # 提取分类(第1参数)
  cat=$(echo "$line" | grep -oP 'ulx\.command\s*\(\s*\K[^,)]+' | head -1 | tr -d '" ')
  [ -z "$cat" ] && cat="?"
  
  # 提取命令名(第2参数)
  cmd=$(echo "$line" | grep -oP '"[a-z_]+ [a-z_]+"' | head -1 | tr -d '"')
  [ -z "$cmd" ] && cmd="?"
  
  # 提取回调函数(第3参数)
  fn=$(echo "$line" | sed 's/.*ulx\.command\s*([^,]*,[^,]*,\s*//' | grep -oP '^[a-zA-Z_.]+' | head -1)
  [ -z "$fn" ] && fn="(nil)"
  
  # 提取快捷方式(第4参数)
  say=$(echo "$line" | grep -oP '"[!@#][^"]*"' | head -1 | tr -d '"')
  [ -z "$say" ] && say="-"
  
  ((TOTAL++))
  
  # 检查回调函数是否存在 (匹配 function fn 或 local function fn 或 fn = function)
  if [ "$fn" != "(nil)" ] && [ "$fn" != "nil" ]; then
    FOUND=$(grep -rl "function\s\+${fn//./\\.}\b\|local\s\+function\s\+${fn//./\\.}\b\|${fn//./\\.}\s*=\s*function" "$LUA_DIR" --include="*.lua" 2>/dev/null | grep -v "\.history" | head -1)
    if [ -z "$FOUND" ]; then
      echo "  ✗ BROKEN: $cmd | 回调函数 $fn 未找到 | $file:$lnum"
      ((BROKEN++))
    else
      echo "  ✓ $cmd -> $fn | $say"
    fi
  else
    echo "  ? $cmd | 无回调(可能是重注册覆盖) | $file:$lnum"
  fi
done

echo ""
echo "========================================"
echo "  总计: $TOTAL 命令 | 失效: $BROKEN"
echo "========================================"
