# UI Research Notes - 2026-07-06

## Sources Checked

- Facepunch Derma documentation: Derma is clientside; server-driven UI needs `net`; Derma code should be created once, not inside frame hooks.
- Facepunch `render.Capture`: reliable screenshots need render hooks such as `PostRender`; direct calls outside rendering can return black frames.
- Facepunch `RunConsoleCommand` and `game.ConsoleCommand`: commands should be split into arguments and restricted; newline/semicolon input is unsafe for server command strings.
- Facepunch Dock/DockPadding/DockMargin docs: docked layouts and explicit spacing are the practical path away from fixed x/y panels.
- Facepunch derma/skin APIs and source references: skin-level painting is preferable to scattered per-panel `Paint` overrides.
- TeamUlysses ULX/XGUI baseline: existing XGUI is modular, so migration can happen per tab without rewriting the command system.
- robotboy655/gmod-lua-menu: a large Lua-only menu can stay maintainable when it has clear module boundaries and shared UI primitives.

## Design Decisions

1. Keep Dev Tools disabled by default, but make it easy to diagnose, enable, screenshot, and inspect from a shell or MCP client.
2. Keep arbitrary Lua execution out of the bridge. Use whitelisted console commands and path-limited hot include for the Dev Tools addon only.
3. Treat XGUI modernization as an incremental migration:
   - first shared theme tokens,
   - then dock/layout helpers,
   - then one tab at a time based on audit score and screenshot regressions.
4. Prefer neutral utility colors over a one-note dark blue palette.
5. Use UTF-8-safe text truncation for toolbar/button labels.
6. Use screenshots and UI tree reports as regression artifacts.

## Immediate Migration Order

The first static audit ranked these files highest by migration pressure:

1. `lua/ulx/xgui/settings/server.lua`
2. `lua/ulx/xgui/settings/client.lua`
3. `lua/ulx/xgui/bans.lua`
4. `lua/ulx/xgui/groups.lua`
5. `lua/ulx/xgui/ai_bot.lua`

The practical first UI rewrite target should be `settings/client.lua` or `bans.lua`: both are large enough to prove the layout helpers, but smaller and less risky than `settings/server.lua`.
