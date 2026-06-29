#!/bin/bash
# 从开发目录同步到 addons/Ultra-ULX/
# 用法: bash sync_to_addons.sh
set -e
DEV="e:/steam/steamapps/common/GarrysMod/garrysmod/ultra ulx 开发调试目录"
ADDON="e:/steam/steamapps/common/GarrysMod/garrysmod/addons/Ultra-ULX"
echo "同步 dev → addons..."
rm -rf "$ADDON/lua"
cp -r "$DEV/lua" "$ADDON/lua/"
rm -rf "$ADDON/lua/autorun/rngfix"
echo "完成! 文件数: $(find "$ADDON/lua" -name '*.lua' | wc -l)"
