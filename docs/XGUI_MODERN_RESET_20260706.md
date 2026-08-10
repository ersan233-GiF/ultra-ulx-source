# Ultra XGUI Modern Reset - 2026-07-06

## Design Inputs

- Facepunch Derma guidance: Derma is clientside UI, and UI creation should not be placed in per-frame paint hooks. Reference: https://wiki.facepunch.com/gmod/Derma_Basic_Guide
- Facepunch animation guidance: Derma_Anim and panel animation callbacks support easing-style deltas and timed motion/fade behavior. Reference: https://wiki.facepunch.com/gmod/Global.Derma_Anim
- ULX baseline: XGUI remains a modular ULX interface, so the reset keeps the existing tab/submodule model instead of replacing the command and permission logic. Reference: https://github.com/TeamUlysses/ulx
- XGUI design intent: XGUI was built to be easy, intuitive, modular, and complete across players, groups, maps, and settings. Reference: https://forums.ulyssesmod.net/index.php/topic,4080.0

## Completed This Pass

- Pivoted the visual direction to a Claude Code-like white workbench profile:
  - opaque white utility surfaces
  - low-radius panel edges
  - blue command/status accents
  - denser CJK-safe UI font
  - minimized explanatory helper copy
- Added reusable modern XGUI layout primitives in `lua/ulx/xgui/framework/modern_layout.lua`:
  - module headers
  - section titles
  - glass/card surfaces
  - status pills
  - code-native icons
  - hover and entrance animation helpers
- Extended `lua/ulx/xgui/framework/theme.lua` with role-based panel painting for toolbar, nav, stage, card, and header surfaces.
- Rebuilt `lua/ulx/xgui/commands.lua` around a two-pane workbench:
  - searchable command navigation
  - larger command/target/argument stage
  - command status pill
  - responsive widths for player and argument panels
- Rebuilt `lua/ulx/xgui/settings/server.lua` around a three-column server settings workbench:
  - runtime controls
  - module list
  - detail stage
- Removed the legacy fixed `600x368` Settings container by binding it to the parent panel layout.
- Migrated the default Sandbox settings page to the same workbench shell.
- Migrated the Client settings page to a workbench shell with nav/detail surfaces and a bottom action button.
- Added true-parent-size relayout hooks so PropertySheet tab content does not overflow into the XGUI info bar.
- Added broader xlib/Derma theme compatibility for `Label`, `Panel`, `TextEntry`, category headers, sliders, checkboxes, and the XGUI info bar.
- Added `ulx.closeMotdMenu()` in `lua/ulx/modules/cl/motdmenu.lua` so automated XGUI captures can close MOTD reliably.
- Fixed `theme.PaintButton` so non-standard xlib controls without `IsDown()` cannot crash XGUI painting.
- Forced the current white workbench profile through `white-workbench-20260706e`.
- Raised the default XGUI font size to 23 and widened the UI font slider to 20-32 for high-resolution screens.
- Enlarged top tabs, list rows, buttons, sliders, and module metrics so the UI no longer inherits the old compact ULX density.
- Reworked the XGUI info bar into a real 34px footer and removed newline-based positioning that clipped the version/time text.
- Commands now auto-expand/select an initial command so the first view is not an empty stage.
- Sandbox settings now uses a more balanced runtime/limits split and displays an explicit empty state when no sandbox limits are loaded.
- Removed generic legacy scaling from Groups, Maps, Auto-BHop, and AI Bot panels.
- Added responsive layouts for Groups, Maps, Auto-BHop, AI Bot, Bans, and Items:
  - Groups now opens a usable group-management view by default instead of a mostly empty panel.
  - Maps now uses a left map list, center preview, and right action column.
  - Auto-BHop now uses a left player list and right control/parameter stage without vertical or clipped labels.
  - AI Bot now uses a left bot list and right control stage with full-width action rows.
  - Bans now fills the available workbench width instead of rendering as a compact legacy block.
  - Items now relayouts to the larger workbench and opens an initial player/item workflow instead of a blank stage.
- Fixed the recursive tab styling path that could trigger XGUI stack overflow during PropertySheet layout.

## Dev Tools Automation

The `Ultra ULX Dev Tools` addon now supports a more complete UI iteration loop:

- `capture-xgui-pass.ps1` closes MOTD before and after opening XGUI.
- `close_motd` closes the active ULX MOTD through the game client.
- `click_ui` can trigger an in-game VGUI click by screen coordinate or explicit inspect path.
- `click-gmod-window.ps1` can post host-window mouse messages without foreground activation for menu-level recovery.
- `gmod_click_window` and `gmod_ui_click` were added to the MCP server tool list.
- `run-ui-iteration.ps1` now runs the common loop from the Dev Tools addon:
  - validate language/build metadata
  - sync Ultra ULX into `addons/Ultra ULX`
  - request a map reload through the bridge
  - capture XGUI tabs through the game renderer

Verified workflows:

- `-hijack +map gm_construct` can restore the game from main menu into a local map.
- `click_ui` successfully clicked the XGUI Settings tab by inspect path.
- `click_ui` successfully clicked the Settings/Server subtab by inspect path plus screen coordinates.
- `close_motd` closed `ulx.motdWindow`.
- `capture-xgui-suite.ps1 -Tabs commands,settings` passed after MOTD shielding.
- `run-ui-iteration.ps1 -SkipValidate -SkipSync -SkipReload -Tabs commands,settings` produced a valid suite report.

## Validation Artifacts

- Latest suite report: `data/ultra_ulx_dev_bridge/reports/xgui-suite-20260706-142302.json`
- Latest Commands screenshot: `data/ultra_ulx_dev_bridge/captures/006aaa507285490286fae50b79dda088.jpg`
- Latest Groups screenshot: `data/ultra_ulx_dev_bridge/captures/584c1b2e67e5431b8bc1313afce59858.jpg`
- Latest Maps screenshot: `data/ultra_ulx_dev_bridge/captures/43833427cad54f26a88a9c84f27ba978.jpg`
- Latest Settings screenshot: `data/ultra_ulx_dev_bridge/captures/b980ef7b32e842c8895df55eb297cd3a.jpg`
- Latest Bans screenshot: `data/ultra_ulx_dev_bridge/captures/b043a7d8f2384625bc9281140d7aba4d.jpg`
- Latest Items screenshot: `data/ultra_ulx_dev_bridge/captures/36dc87ae2e0a43eebba84a7890dda0b7.jpg`
- Latest Auto-BHop screenshot: `data/ultra_ulx_dev_bridge/captures/290ebd76e0754290a9d0e919532a293e.jpg`
- Latest AI Bot screenshot: `data/ultra_ulx_dev_bridge/captures/52307c9771e14017b66e3aeac2655d2c.jpg`
- Previous suite report: `data/ultra_ulx_dev_bridge/reports/xgui-suite-20260706-135752.json`
- Previous Commands screenshot: `data/ultra_ulx_dev_bridge/captures/2238f63a283f4636bdcfcd868c223f68.jpg`
- Previous Settings screenshot: `data/ultra_ulx_dev_bridge/captures/6ce22534993a44f78e1a4bcf1d1423d1.jpg`
- Server settings screenshot: `data/ultra_ulx_dev_bridge/captures/7d87a1f29b394f1ba7c38c8736e3844a.jpg`
- Client settings screenshot: `data/ultra_ulx_dev_bridge/captures/59e157fb040a487f921e51c698d589ef.jpg`

## Remaining UI Migration Queue

1. Refine Items right-side argument/detail stage so selected item controls are visually richer and less table-like.
2. Continue replacing legacy panel paint with `makeModuleHeader`, `makeSurface`, and `makeSectionTitle` where it improves scannability.
3. Replace the top XGUI tab strip with a larger command-workbench navigation model.
4. Add capture presets for submodule tabs, including `settings/server`, `settings/client`, `settings/sandbox`, and AI Bot chat.
5. Add a screenshot diff/check that fails when a modal, MOTD, or game hint covers the XGUI root.
6. Tune migrated panel density and contrast after every panel is visible on the same theme.
