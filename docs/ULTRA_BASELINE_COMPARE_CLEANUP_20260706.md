# Ultra ULX Baseline Compare and Cleanup - 2026-07-06

## Baselines

- ULX baseline: `D:\下载\github下载\ulx`, commit `2278df2` (`2026-04-26`, TeamUlysses/fix/scrollpanel-parents merge).
- ULib baseline: `D:\下载\github下载\ulib`, commit `147657e` (`2025-08-28`, Update ucl.lua #107).

## Structure Summary

- Ultra runtime Lua files: 123 total (`lua/ulx`: 94, `lua/ulib` compatibility shims: 25, plus autorun/entity files).
- Official ULX baseline Lua files: 42.
- Official ULib baseline Lua files: 26 Lua + 1 txt.
- Ultra is not a drop-in mirror: all common/mapped files have been modified for merged ULib/ULX layout, multilingual output, XGUI changes, item registry, community commands, and extra systems.

## Mapping Findings

- ULib core files are merged from `lua/ulib/...` into `lua/ulx/...`.
- 21 of 22 checked ULib core files exist in Ultra under the merged path.
- `lua/ulib/server/util.lua` is represented by Ultra's `lua/ulx/server/srv_util.lua`.
- Official `lua/ulib/...` paths are now provided as compatibility shims that no-op after Ultra is loaded, or load the Ultra entrypoint if needed.
- ULX root files moved into clearer buckets:
  - `end.lua`, `data.lua`, `lib.lua`, `log.lua` -> `lua/ulx/server/...`
  - `cl_lib.lua` -> `lua/ulx/client/ulx_cl_lib.lua`
  - `base.lua`, `sh_base.lua`, `sh_defines.lua` -> `lua/ulx/shared/...`
  - `modules/slots.lua`, `modules/uteam.lua`, `modules/votemap.lua`, `modules/xgui_server.lua` -> `lua/ulx/modules/sv/...`
  - `xgui/gamemodes/sandbox.lua` -> `lua/ulx/xgui/sandbox.lua`

## Cleanup Performed

- Removed `.history/`.
- Removed `.agents/`.
- Removed `scripts/__pycache__/`.
- Removed transient translation artifacts:
  - `scripts/_ru_all_new.json`
  - `scripts/_ru_batch2.json`
  - `scripts/_ru_batch3.json`
  - `scripts/_ru_batch5.json`
  - `scripts/_trad_report.txt`
- Removed Windows reserved-name file `nul`.
- Confirmed unrelated `vpnhood_split_tunnel_setup/` is no longer present.

## Configuration Cleanup

- `.gitignore` now ignores local history, agent state, Python caches, translation scratch files, and unrelated VPN split-tunnel setup files.
- `addon.json` now excludes local/dev-only files from GMA packaging: docs, scripts, VS Code config, history, agent state, local config, `nul`, and temp/cache files.
- `.gluarc.json` no longer suppresses high-value diagnostics for undefined fields, nil access, realm mismatch, and net message checks.

## Validation

- Strict UTF-8 scan: `0` invalid text files.
- Literal `include()` / `AddCSLuaFile()` path scan: `0` missing paths.
- Language key parity after repair:
  - `zh-cn`: 1645 keys, duplicate 0
  - `en`: 1645 keys, missing 0, duplicate 0
  - `lzh`: 1645 keys, missing 0, duplicate 0
  - `ru`: 1645 keys, missing 0, duplicate 0
- PowerShell validation: `scripts/validate.ps1` passes with 0 errors and 0 warnings.
- Node language validation: `scripts/check_langs.js` passes with complete parity.
- Bash validation: `scripts/validate.sh` passes with 0 errors and 0 warnings.
- Available runtime validation is still limited: this machine currently lacks `lua` and `luacheck`; GMod runtime loading still needs an in-game/server test.
