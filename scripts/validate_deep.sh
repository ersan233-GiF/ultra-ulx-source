#!/bin/bash
# Ultra ULX — runtime-oriented static validation
# Usage: bash scripts/validate_deep.sh

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
LUA_DIR="lua/ulx"
SEARCH_DIRS=("lua/ulx")
if [ -d "$ROOT/lua/ulib" ]; then
	SEARCH_DIRS+=("lua/ulib")
fi

ERRORS=0
WARNINGS=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

cd "$ROOT" || exit 1

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Ultra ULX runtime validation${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

add_error() {
	echo -e "${RED}  ✗ $1${NC}"
	ERRORS=$((ERRORS + 1))
}

add_warning() {
	echo -e "${YELLOW}  ⚠ $1${NC}"
	WARNINGS=$((WARNINGS + 1))
}

resolve_lua_path() {
	local source_file="$1"
	local target="$2"
	local normalized="${target//\\//}"

	case "$normalized" in
		ulx/*|ulib/*)
			printf '%s\n' "lua/$normalized"
			;;
		xgui/*)
			printf '%s\n' "lua/ulx/$normalized"
			;;
		*)
			printf '%s\n' "$(dirname "$source_file")/$normalized"
			;;
	esac
}

literal_lua_calls() {
	local call="$1"
	grep -rnP "${call}[[:space:]]*\\([[:space:]]*\"[^\"]+\\.lua\"[[:space:]]*\\)" "$LUA_DIR" --include="*.lua" 2>/dev/null | grep -v "\\.history" || true
}

has_function() {
	local fn="$1"
	local escaped
	escaped=$(printf '%s' "$fn" | sed 's/[][\\.^$*+?{}|()]/\\&/g')
	grep -R -E -q --include="*.lua" \
		"(function[[:space:]]+${escaped}[[:space:]]*\\(|${escaped}[[:space:]]*=[[:space:]]*function)" \
		"${SEARCH_DIRS[@]}" 2>/dev/null
}

has_callback() {
	local fn="$1"
	local escaped
	escaped=$(printf '%s' "$fn" | sed 's/[][\\.^$*+?{}|()]/\\&/g')
	grep -R -E -q --include="*.lua" \
		"(function[[:space:]]+${escaped}[[:space:]]*\\(|local[[:space:]]+function[[:space:]]+${escaped}[[:space:]]*\\(|local[[:space:]]+${escaped}[[:space:]]*=[[:space:]]*function|${escaped}[[:space:]]*=[[:space:]]*function)" \
		"${SEARCH_DIRS[@]}" 2>/dev/null
}

echo -e "${CYAN}[1/8] Checking literal include() paths...${NC}"
missing=0
while IFS= read -r entry; do
	source_file="${entry%%:*}"
	rest="${entry#*:}"
	line_no="${rest%%:*}"
	target=$(printf '%s\n' "$entry" | grep -oP 'include[[:space:]]*\([[:space:]]*"\K[^"]+\.lua')
	candidate=$(resolve_lua_path "$source_file" "$target")
	if [ ! -f "$candidate" ]; then
		echo "  $source_file:$line_no includes missing file: $target"
		missing=$((missing + 1))
	fi
done < <(literal_lua_calls "include")
if [ "$missing" -eq 0 ]; then
	echo -e "${GREEN}  ✓ All literal include paths exist${NC}"
else
	ERRORS=$((ERRORS + missing))
fi
echo ""

echo -e "${CYAN}[2/8] Checking literal AddCSLuaFile() paths...${NC}"
missing=0
while IFS= read -r entry; do
	source_file="${entry%%:*}"
	rest="${entry#*:}"
	line_no="${rest%%:*}"
	target=$(printf '%s\n' "$entry" | grep -oP 'AddCSLuaFile[[:space:]]*\([[:space:]]*"\K[^"]+\.lua')
	candidate=$(resolve_lua_path "$source_file" "$target")
	if [ ! -f "$candidate" ]; then
		echo "  $source_file:$line_no sends missing file: $target"
		missing=$((missing + 1))
	fi
done < <(literal_lua_calls "AddCSLuaFile")
if [ "$missing" -eq 0 ]; then
	echo -e "${GREEN}  ✓ All literal AddCSLuaFile paths exist${NC}"
else
	ERRORS=$((ERRORS + missing))
fi
echo ""

echo -e "${CYAN}[3/8] Checking ulx.command() callback references...${NC}"
missing=""
while IFS= read -r entry; do
	source_file="${entry%%:*}"
	rest="${entry#*:}"
	line_no="${rest%%:*}"
	fn=$(printf '%s\n' "$entry" | grep -oP 'ulx\.command[[:space:]]*\([^,]+,[[:space:]]*"[^"]+",[[:space:]]*\K[a-zA-Z_][a-zA-Z0-9_.]*' | head -1)
	if [ -n "$fn" ] && ! has_function "$fn"; then
		missing="${missing}\n  $fn ($source_file:$line_no)"
	fi
done < <(grep -rnP 'ulx\.command[[:space:]]*\(' "$LUA_DIR" --include="*.lua" 2>/dev/null | grep -v "\\.history" || true)
if [ -z "$missing" ]; then
	echo -e "${GREEN}  ✓ All detected command callbacks are defined${NC}"
else
	echo -e "${YELLOW}  ⚠ Possible missing command callbacks:${NC}"
	echo -e "$missing"
	WARNINGS=$((WARNINGS + 1))
fi
echo ""

echo -e "${CYAN}[4/8] Checking hook.Add() named callbacks...${NC}"
missing=""
while IFS= read -r entry; do
	source_file="${entry%%:*}"
	rest="${entry#*:}"
	line_no="${rest%%:*}"
	fn=$(printf '%s\n' "$entry" | grep -oP 'hook\.Add[[:space:]]*\([^,]+,[[:space:]]*"[^"]*",[[:space:]]*\K[a-zA-Z_][a-zA-Z0-9_.]*' | head -1)
	if [ -n "$fn" ] && [ "$fn" != "function" ] && ! has_callback "$fn"; then
		missing="${missing}\n  $fn ($source_file:$line_no)"
	fi
done < <(grep -rnP 'hook\.Add[[:space:]]*\(' "$LUA_DIR" --include="*.lua" 2>/dev/null | grep -v "\\.history" | grep -v "function[[:space:]]*(" || true)
if [ -z "$missing" ]; then
	echo -e "${GREEN}  ✓ All detected named hook callbacks are defined${NC}"
else
	echo -e "${YELLOW}  ⚠ Possible missing hook callbacks:${NC}"
	echo -e "$missing"
	WARNINGS=$((WARNINGS + 1))
fi
echo ""

echo -e "${CYAN}[5/8] Checking net message declarations and receivers...${NC}"
tmp_send=$(mktemp)
tmp_recv=$(mktemp)
grep -RnoP --include="*.lua" 'AddNetworkString[[:space:]]*\([[:space:]]*"[^"]+"' "${SEARCH_DIRS[@]}" 2>/dev/null | grep -v "\\.history" | grep -oP '"\K[^"]+' | sort -u > "$tmp_send" || true
grep -RnoP --include="*.lua" 'net\.Receive[[:space:]]*\([[:space:]]*"[^"]+"' "${SEARCH_DIRS[@]}" 2>/dev/null | grep -v "\\.history" | grep -oP '"\K[^"]+' | sort -u > "$tmp_recv" || true
send_only=$(comm -23 "$tmp_send" "$tmp_recv" || true)
recv_only=$(comm -13 "$tmp_send" "$tmp_recv" || true)
rm -f "$tmp_send" "$tmp_recv"
if [ -z "$send_only" ] && [ -z "$recv_only" ]; then
	echo -e "${GREEN}  ✓ All declared net messages have local receivers${NC}"
else
	echo -e "${YELLOW}  ⚠ Net message pairing needs review:${NC}"
	if [ -n "$send_only" ]; then
		echo "$send_only" | sed 's/^/  declared without net.Receive: /'
	fi
	if [ -n "$recv_only" ]; then
		echo "$recv_only" | sed 's/^/  net.Receive without local declaration: /'
	fi
	WARNINGS=$((WARNINGS + 1))
fi
echo ""

echo -e "${CYAN}[6/8] Checking key API function definitions...${NC}"
key_functions=(
	"ulx.fancyLogAdmin" "ULib.tsay" "ULib.tsayError" "ULib.console"
	"ULib.ucl.query" "ULib.ucl.registerAccess" "ULib.fileRead" "ULib.fileWrite"
	"xgui.addModule" "xgui.addSettingModule" "xgui.T" "xgui.hide" "xgui.show"
)
missing=""
for fn in "${key_functions[@]}"; do
	if ! has_function "$fn"; then
		missing="${missing}\n  $fn"
	fi
done
if [ -z "$missing" ]; then
	echo -e "${GREEN}  ✓ Key API functions are defined${NC}"
else
	echo -e "${RED}  ✗ Missing key API functions:${NC}"
	echo -e "$missing"
	ERRORS=$((ERRORS + 1))
fi
echo ""

echo -e "${CYAN}[7/8] Checking module file lists...${NC}"
missing=""
item_files=$(grep -oP '"\K[^"]+\.lua(?=")' "$LUA_DIR/items/init.lua" | head -20 || true)
for f in $item_files; do
	if [ ! -f "$LUA_DIR/items/$f" ]; then
		missing="${missing}\n  items/$f"
	fi
done
module_files=$(grep -oP '"\K[a-z_]+\.lua(?=")' "$LUA_DIR/init.lua" || true)
for f in $module_files; do
	found=0
	for dir in modules/cl modules/sh modules/sv; do
		if [ -f "$LUA_DIR/$dir/$f" ]; then
			found=1
			break
		fi
	done
	if [ "$found" -eq 0 ]; then
		missing="${missing}\n  modules/*/$f"
	fi
done
if [ -z "$missing" ]; then
	echo -e "${GREEN}  ✓ Module file lists are complete${NC}"
else
	echo -e "${RED}  ✗ Missing module files:${NC}"
	echo -e "$missing"
	ERRORS=$((ERRORS + 1))
fi
echo ""

echo -e "${CYAN}[8/8] Checking duplicate global function declarations...${NC}"
dups=$(grep -RnoP --include="*.lua" 'function[[:space:]]+\K[a-zA-Z_][a-zA-Z0-9_.]+(?=[[:space:]]*\()' "${SEARCH_DIRS[@]}" 2>/dev/null | grep -v "\\.history" | cut -d: -f3 | sort | uniq -d | head -10 || true)
if [ -z "$dups" ]; then
	echo -e "${GREEN}  ✓ No duplicate global function declarations found${NC}"
else
	echo -e "${YELLOW}  ⚠ Possible duplicate global function declarations:${NC}"
	for fn in $dups; do
		echo "  $fn"
	done
	WARNINGS=$((WARNINGS + 1))
fi
echo ""

echo -e "${CYAN}========================================${NC}"
if [ "$ERRORS" -eq 0 ] && [ "$WARNINGS" -eq 0 ]; then
	echo -e "${GREEN}  ✓ Deep validation passed — 0 errors, 0 warnings${NC}"
elif [ "$ERRORS" -eq 0 ]; then
	echo -e "${YELLOW}  ⚠ ${WARNINGS} warning(s), manual review recommended${NC}"
else
	echo -e "${RED}  ✗ ${ERRORS} error(s), ${WARNINGS} warning(s)${NC}"
fi
echo -e "${CYAN}========================================${NC}"

exit "$ERRORS"
