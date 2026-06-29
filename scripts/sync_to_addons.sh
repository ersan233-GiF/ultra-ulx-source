#!/bin/bash
# Ultra ULX — 一键同步到 GMod addons 测试目录
# 用法: bash scripts/sync_to_addons.sh
set -e

SRC="e:/steam/steamapps/common/GarrysMod/garrysmod/ultra ulx 开发调试目录"
DST="E:/steam/steamapps/common/GarrysMod/garrysmod/addons/Ultra ULX"

echo "========================================"
echo "  Ultra ULX → addons 同步工具"
echo "========================================"

# 先运行验证
echo "[1/3] 运行代码验证..."
bash "$SRC/scripts/validate.sh"
echo ""

# 清理 addons 中的旧文件
echo "[2/3] 清理 addons 中的孤立文件..."
# 删除源目录中不存在的文件
find "$DST/lua" -name "*.lua" | while read f; do
  rel="${f#$DST/lua/}"
  if [ ! -f "$SRC/lua/$rel" ]; then
    echo "  删除: $rel"
    rm -f "$f"
  fi
done
# 删除 .md 和开发文件
find "$DST" -name "*.md" -delete 2>/dev/null || true
find "$DST" -name "*.sh" -delete 2>/dev/null || true
find "$DST" -name ".git*" -exec rm -rf {} + 2>/dev/null || true
find "$DST" -name "CHANGELOG*" -delete 2>/dev/null || true
echo ""

# 同步文件
echo "[3/3] 同步 lua 文件 + addon 元数据..."
cp -r "$SRC/lua/"* "$DST/lua/"
cp "$SRC/addon.txt" "$DST/"
cp "$SRC/addon.json" "$DST/"
echo ""

echo "========================================"
echo "  ✓ 同步完成!"
echo "  目标: $DST"
echo "========================================"
