# Ultra ULX Dev Tools XGUI Baseline - 2026-07-06

## Status

- Dev Tools addon: `E:\steam\steamapps\common\GarrysMod\garrysmod\addons\Ultra ULX Dev Tools`
- Loaded version: `0.2.0`
- Game map: `gm_construct`
- Bridge: enabled, fresh heartbeat, inbox/outbox clean
- Event log: `garrysmod/data/ultra_ulx_dev_bridge/events.txt`
- Latest suite report: `garrysmod/data/ultra_ulx_dev_bridge/reports/xgui-suite-20260706-103602.json`

## Verified Automation

- `diagnose-bridge.ps1` reports live GMod process, addon version, heartbeat, queue counts, capture count, and event-log state.
- `invoke-bridge.ps1` supports Base64 JSON payloads for reliable nested PowerShell calls.
- `capture-xgui-pass.ps1` opens one XGUI tab, inspects visible VGUI nodes, captures the screen, and fails the pass when any bridge step fails. The current default capture mode is `auto`: it captures the GMod window by handle without activating it, then falls back to in-game framebuffer capture if the host window is clipped.
- `capture-xgui-suite.ps1` runs multi-tab passes and writes a UTF-8 BOM JSON summary that Windows PowerShell can parse directly.
- `gmod_capture_window` is available through MCP for direct host-side capture without focusing the game window.

## XGUI Suite Result

| Tab | OK | Visited | Returned | Truncated |
| --- | --- | ---: | ---: | --- |
| commands | true | 49 | 22 | false |
| bans | true | 65 | 40 | false |
| settings | true | 47 | 21 | false |
| groups | true | 49 | 21 | false |
| maps | true | 59 | 35 | false |

## Notes

- Routine UI inspection now defaults to visible nodes only. Use `-IncludeHidden` only when hunting a missing hidden panel.
- Event logging uses `events.txt` because GMod `file.Write` rejects non-whitelisted extensions such as `.jsonl`.
- Old internal `reload_*.json` outbox leftovers were cleaned; future internal client reload responses are logged as events instead of leaving host outbox files.
- The current XGUI is controllable and capturable, but still visually legacy: dense tab bar, small text, older icon/text mixture, and limited responsive behavior outside modules already migrated.

## Next UI Work

1. Migrate the highest-pressure XGUI panels in order: server settings, groups, client settings, then remaining command/category surfaces.
2. Keep each pass under `max_depth=5` and `max_nodes=300` unless a targeted deeper scan is needed.
3. After each UI change, run:

```powershell
.\mcp-server\capture-xgui-suite.ps1 -Tabs commands,bans,settings,groups,maps
```

4. Compare screenshots and report node counts before widening the migration.
