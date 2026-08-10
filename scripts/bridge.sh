#!/usr/bin/env bash
# ============================================================
# Ultra ULX Dev Bridge — bash 版驱动
# 替代 invoke-bridge.ps1 (无需 PowerShell, 直接驱动桥接 JSON 文件)
#
# 用法:
#   source scripts/bridge.sh            # 加载函数
#   bridge_status                        # 读取 status.json + 新鲜度
#   bridge_call diag '{}' 10             # 调用桥接 action
#   bridge_call errors_list '{"limit":50}' 10
# ============================================================

BRIDGE_DATA="E:/steam/steamapps/common/GarrysMod/garrysmod/data/ultra_ulx_dev_bridge"
BRIDGE_INBOX="$BRIDGE_DATA/inbox"
BRIDGE_OUTBOX="$BRIDGE_DATA/outbox"

bridge_status() {
	local f="$BRIDGE_DATA/status.json"
	if [ ! -f "$f" ]; then
		echo "NO_STATUS: status.json 不存在"
		return 1
	fi
	local age=$(( $(date +%s) - $(stat -c %Y "$f") ))
	echo "status.json 新鲜度: ${age}s (<=5s 为活)"
	cat "$f"
}

# bridge_call <action> <payload_json> [timeout_sec]
bridge_call() {
	local action="$1"
	# 注意: 不要用 ${2:-{}} — bash 会把末尾多出的 } 算进结果 ('{}' → '{}}')
	local payload="$2"
	[ -z "$payload" ] && payload="{}"
	local timeout="${3:-12}"
	# 用 md5sum 直接生成 id (避免 /proc/uuid 在 Git Bash 不可用)
	local id
	id="$(date +%s%N | md5sum | cut -c1-32)"
	local ts=$(date +%s)
	local req="$BRIDGE_INBOX/$id.json"
	local resp="$BRIDGE_OUTBOX/$id.json"

	mkdir -p "$BRIDGE_INBOX" "$BRIDGE_OUTBOX"
	# 用 echo 构造 JSON (避免 printf % 处理歧义)
	echo "{\"id\":\"$id\",\"action\":\"$action\",\"payload\":$payload,\"created_at\":$ts}" > "$req"

	local deadline=$(( $(date +%s) + timeout ))
	while [ "$(date +%s)" -lt "$deadline" ]; do
		if [ -f "$resp" ]; then
			echo "[$action] 响应:"
			cat "$resp"
			rm -f "$resp"
			return 0
		fi
		sleep 0.3
	done
	echo "[$action] 超时 (${timeout}s), 无响应"
	return 1
}
