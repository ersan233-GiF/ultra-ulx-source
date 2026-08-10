# Ultra XGUI Reset Plan - 2026-07-06

## Scope

This is the formal pre-reset code review and implementation plan for the Ultra XGUI interface. The reset target is a Codex/Claude Code style administration workbench for Garry's Mod VGUI, while preserving the existing ULX command, permission, data, and network protocols.

No Lua behavior was changed during this review.

## Current Code Baseline

Static validation passed with `scripts/validate.ps1`:

- JSON metadata: OK.
- Build/version metadata: OK.
- Language files: `en`, `lzh`, `ru`, `zh-cn` all have 1645 keys.
- Literal `include` and `AddCSLuaFile` paths: OK.
- Result: 0 errors, 0 warnings.

The older `scripts/validate_deep.sh` is not reliable for this pass because it contains damaged text encoding and a hard-coded path. Treat `validate.ps1` as the reliable static gate until the deep validator is repaired.

## Migration Pressure

The XGUI codebase is still mostly legacy fixed-coordinate VGUI with some modern responsive helpers already added.

High pressure files by fixed `x/y/w/h` usage and control density:

| File | Lines | xlib creates | fixed xywh | SetPos | SetSize | Paint overrides | Layout hooks |
|---|---:|---:|---:|---:|---:|---:|---:|
| `lua/ulx/xgui/settings/server.lua` | 1177 | 220 | 213 | 11 | 15 | 0 | 1 |
| `lua/ulx/xgui/settings/client.lua` | 448 | 57 | 131 | 9 | 13 | 0 | 1 |
| `lua/ulx/xgui/bans.lua` | 419 | 50 | 119 | 16 | 11 | 0 | 1 |
| `lua/ulx/xgui/groups.lua` | 657 | 42 | 115 | 33 | 32 | 3 | 1 |
| `lua/ulx/xgui/ai_bot.lua` | 273 | 21 | 52 | 19 | 18 | 0 | 5 |
| `lua/ulx/xgui/maps.lua` | 236 | 12 | 36 | 13 | 13 | 0 | 1 |

Best current foundation:

- `lua/ulx/xgui/framework/theme.lua`
  - Central skin registration, role painting, fonts, buttons, inputs, list view styling.
- `lua/ulx/xgui/framework/modern_layout.lua`
  - Shared metrics, text fitting, headers, section titles, surfaces, status pills, animation helpers.
- `lua/ulx/modules/cl/xgui_helpers.lua`
  - Responsive window metrics, root frame, open/close animation, data chunk progress, command argument controls.
- `lua/ulx/modules/cl/xgui_client.lua`
  - Data hooks, module registration, show/hide, `_xgui` and `xgui` command flow.

## Architectural Findings

### Keep Stable

Do not reset these contracts first:

- `xgui.prepareDataType`, `xgui.hookEvent`, `xgui.callUpdate`.
- `xgui.addModule`, `xgui.addSettingModule`, `xgui.addSubModule`.
- Existing `_xgui`, `xgui`, and `ulx` console command calls.
- Existing `net.Start` and `net.Receive` message names.
- `ULib.cmds.*.x_getcontrol` argument-control contract.
- Language key names and module access strings.

These are the working protocol layer. Resetting them together with the UI would multiply risk.

### Must Deepen

The current UI code repeats the same shallow layout ideas in every module:

- Create raw xlib controls.
- Store controls in module locals.
- Position them manually in `PerformLayout`.
- Restyle through `xgui.theme.StyleListView` or default skin.
- Animate with old `xlib.addToAnimQueue` directly.

The reset should create deeper XGUI modules with smaller interfaces:

- `xgui.theme` owns all color, text, list, button, input, row, modal, and focus state.
- `xgui.layout` owns workbench shell, pane grid, toolbar, action bar, command nav, detail stage, animation wrappers.
- Module files own only data binding and command actions.

## Target Design

Canonical direction: Dark Command Center.

Reasons:

- Better in-game overlay contrast than a white workbench.
- Closer to Codex, Raycast, Linear, and command-palette tools.
- Lets product data be the visual asset: commands, groups, bans, maps, convars.
- Easier to make dangerous admin actions visually explicit.

Keep the existing white profile as an optional later skin, not the first reset target.

## Proposed Tokens

Initial dark profile:

| Token | Value | Role |
|---|---|---|
| `canvas` | `Color(7, 8, 10)` | Root background |
| `surface1` | `Color(13, 14, 16)` | Main panels |
| `surface2` | `Color(18, 19, 22)` | Active rows, nested panels |
| `surface3` | `Color(25, 27, 31)` | Focused controls and modals |
| `hairline` | `Color(38, 42, 49)` | Default 1px border |
| `hairlineStrong` | `Color(70, 78, 92)` | Focus/active/modal border |
| `ink` | `Color(244, 246, 248)` | Primary text |
| `muted` | `Color(148, 156, 170)` | Secondary text |
| `faint` | `Color(96, 104, 118)` | Disabled and metadata |
| `accent` | `Color(94, 106, 210)` | Primary action/focus |
| `success` | `Color(62, 180, 120)` | Success only |
| `warning` | `Color(230, 170, 72)` | Warning only |
| `danger` | `Color(220, 76, 76)` | Destructive only |

Shape and density:

- Root radius: 10px.
- Panels: 8px.
- Rows: 6px.
- Buttons/inputs: 6px.
- List rows: 38 to 44px.
- Top command bar: 44px.
- Major gutters: 10 to 14px.
- Module header: 56 to 64px, not 72px.

## Reset Phases

### Phase 0 - Freeze Contracts

Goal: prevent accidental backend breakage.

Tasks:

- Document all active XGUI command and net message names.
- Add a small protocol inventory doc.
- Keep `validate.ps1` as a required gate.
- Repair or replace `validate_deep.sh` later, not during UI phase 1.

Expected effect:

- Very low visual change.
- Lower risk when later replacing modules.

### Phase 1 - Theme Kernel

Goal: replace the current white glass profile with a tokenized dark workbench skin.

Files:

- `lua/ulx/xgui/framework/theme.lua`
- `lua/ulx/xgui/framework/modern_layout.lua`
- `lua/ulx/modules/cl/xgui_helpers.lua`

Tasks:

- Add dark profile defaults with profile id such as `dark-command-20260706a`.
- Split role painting into `root`, `topbar`, `sidebar`, `surface`, `stage`, `modal`, `row`, `rowActive`.
- Add list row styling for selected, hovered, disabled, and danger rows.
- Add unified `StyleButton`, `StyleInput`, `StyleCombo`, `StyleModal`.
- Replace broad `PaintGlass` language with explicit surface ladder painting.
- Make root open/close animation use short fade plus small offset.

Expected effect:

- XGUI immediately stops looking like legacy glass.
- Existing modules inherit dark controls even before layout rewrites.
- Some legacy controls may need contrast fixes.

Risk:

- Medium. Skin changes touch every Derma control.
- Manage with screenshot pass after each role change.

### Phase 2 - Root Shell Reset

Goal: replace the old property-sheet-first mental model with a command workbench shell.

Files:

- `lua/ulx/modules/cl/xgui_helpers.lua`
- `lua/ulx/xgui/framework/init.lua`
- `lua/ulx/xgui/framework/modern_layout.lua`

Tasks:

- Keep `xgui.base` compatibility internally, but visually hide the old tab strip.
- Add a persistent left nav or top command rail listing modules.
- Add a command/search field for module and command jumps.
- Move info bar into a restrained footer/status strip.
- Add module status area: server state, auth state, data load state.
- Preserve `xgui.show("module")` and `ulx menu module` behavior.

Expected effect:

- First impression changes from "old tabbed panel" to "modern admin console".
- Navigation becomes faster and more keyboard friendly.

Risk:

- High if `DPropertySheet` internals are removed too early.
- Use a compatibility adapter first: keep property sheets as panel host, replace only visible chrome.

### Phase 3 - Commands Reference Module

Goal: make Commands the reference implementation for all later modules.

Files:

- `lua/ulx/xgui/commands.lua`

Tasks:

- Convert command category list to a command-palette row model.
- Add selected command detail header with permission/status badges.
- Split target players and arguments into stable panes.
- Replace old xlib animation queue calls with `xgui.layout` wrappers.
- Add empty and error states.
- Add keyboard affordances later: search enter selects first, double click runs, escape clears.

Expected effect:

- Commands becomes the strongest Codex-like surface.
- Admins can run common commands with less scanning.

Risk:

- Medium. Command argument generation depends on `ULib.cmds.*.x_getcontrol`.
- Keep argument controls intact in first pass.

### Phase 4 - Groups and Bans

Goal: prove list/detail/action patterns.

Files:

- `lua/ulx/xgui/groups.lua`
- `lua/ulx/xgui/bans.lua`

Groups target:

- Left: group list and user search.
- Center: users in group.
- Right: group details, inheritance, can-target, team color, permissions.
- Danger actions pinned to bottom right.

Bans target:

- Top: search, sort, filter chips, count badge.
- Center: ban table.
- Right drawer: selected ban details.
- Bottom action bar: new ban, freeze-ban, pagination.
- Convert ban details and ban editor from fixed frames to modal cards.

Expected effect:

- The UI becomes operational instead of table-heavy.
- Modals start matching the new design language.

Risk:

- Groups has many command side effects. Keep command calls unchanged.
- Bans has time-sensitive detail windows. Preserve timer update behavior.

### Phase 5 - Settings

Goal: tame the highest-complexity module.

Files:

- `lua/ulx/xgui/settings.lua`
- `lua/ulx/xgui/settings/server.lua`
- `lua/ulx/xgui/settings/client.lua`
- `lua/ulx/xgui/sandbox.lua`

Tasks:

- Keep server/client/sandbox submodule registration.
- Convert submodules into cards or pages with a shared settings stage.
- Add side nav search.
- Group runtime server controls into compact control cards.
- Keep the theme profile centralized in the XGUI framework instead of exposing theme controls as a separate settings page.
- Split XGUI client options into Workbench, Animation, Language, Data, and Layout sections.

Expected effect:

- Settings stops being a collection of small legacy forms.
- Theme and animation options become understandable.

Risk:

- High. `settings/server.lua` is 1177 lines and contains many submodules.
- Do after Commands/Groups/Bans primitives are stable.

### Phase 6 - Maps, Items, Auto-BHop, AI Bot

Goal: migrate remaining modules with established primitives.

Maps:

- Left map list.
- Center map preview.
- Right actions and nextlevel/gamemode controls.

Items:

- Left item category/search.
- Center player targets.
- Right item detail and give/spawn arguments.

Auto-BHop:

- Left player list.
- Right policy controls and duration sliders.

AI Bot:

- Remove inner property sheet chrome.
- Use workbench subnav for Bot Management and AI Chat.

Expected effect:

- All modules share one layout grammar.
- Remaining inconsistencies become isolated to dialogs.

Risk:

- Low to medium after earlier phases.

### Phase 7 - Modal and Toast System

Goal: remove old fixed 285x180 style frames.

Targets:

- Ban detail.
- Ban editor.
- Group add-by-SteamID.
- Team create/delete.
- Import status.
- Confirm dangerous actions.

Expected effect:

- The UI feels coherent under pressure.
- Destructive flows become clearer.

Risk:

- Medium. Derma modal behavior and click-out-close need careful testing.

## Sample Layouts

### Root Workbench

```text
+ Ultra XGUI -------------------------------------------------- [Search] [Status] +
| Commands        |  Commands                                  | Server ready      |
| Groups          |  > User Management                         | Auth superadmin   |
| Bans            |  > Administration                          | Data current      |
| Maps            |  > Utility                                 |                  |
| Items           |--------------------------------------------|------------------|
| Settings        | Target players          | Arguments        | Activity         |
| Auto-BHop       | [ ] Alice admin         | Reason           | Last action OK   |
| AI Bot          | [ ] Bob user            | Duration         |                  |
|                 | [ ] Charlie operator    | [Run command]    |                  |
+ Footer: Ultra ULX 4.x | ULX 3.81 | ULib 2.72 | 14:23:01 -------------+
```

### Bans

```text
+ Bans -------------------------------------------------------------------------+
| Search bans...        Sort: Date desc      [Permanent] [Incomplete] [Refresh] |
|-------------------------------------------------------------------------------|
| Name                 | Banner        | Unban date          | Reason             |
| Alice                | Console       | Never               | griefing           |
| Bob                  | superadmin    | 2026-07-07 18:30    | prop spam          |
|-------------------------------------------------------------------------------|
| [New ban] [Freeze ban]                                      Page [1] <  >      |
|-------------------------------------------------------------------------------|
| Details drawer: SteamID, duration, remaining, admin, reason, modified by       |
```

### Groups

```text
+ Groups -----------------------------------------------------------------------+
| Group search / selector                                                        |
|-------------------------------------------------------------------------------|
| Groups                  | Users in selected group       | Group detail        |
| superadmin              | Alice                         | Name: admin         |
| admin                   | Bob                           | Inherits: user      |
| operator                |                               | Can target: *       |
| user                    |                               | Team: Staff         |
|                         | [Add user] [Move user]        | [Permissions]       |
|                         |                               | [Save] [Delete]     |
```

### Settings

```text
+ Settings ---------------------------------------------------------------------+
| Runtime controls       | Server modules              | Detail stage         |
| Voice                  | Adverts                     | MOTD / bans / logs   |
| Physics                | Ban message                 | modern form cards    |
| Limits                 | Votemap list                | with action footer   |
|                        | Reserved slots              |                     |
```

## Visual Sample

A static HTML sample was created as:

- `docs/ULTRA_XGUI_RESET_SAMPLE_DARK.html`

It is only a visual target for density, color roles, and layout rhythm. It is not production VGUI code.

## Effect Forecast

### User Experience

Expected improvements:

- Faster module switching.
- Less empty space and fewer clipped labels.
- Better scanability for dense admin data.
- More obvious dangerous actions.
- More polished Codex-like command workflow.

Potential regressions:

- Users used to the old tab strip may need one session to adapt.
- Dark mode can reduce readability if contrast is not tuned per control.
- High font sizes may still stress legacy xlib controls until each module is migrated.

### Technical

Expected improvements:

- Shared UI primitives reduce duplicated `PerformLayout` logic.
- Fewer per-module `Paint` overrides.
- Easier screenshot comparison and visual regression testing.
- Cleaner future theme profiles.

Potential regressions:

- Skin changes can affect every Derma control.
- Old xlib widgets may ignore some theme roles.
- Animation wrappers must coexist with existing `xlib.addToAnimQueue`.

### Performance

Expected improvements:

- Less repeated paint logic in modules.
- More stable layout because controls stop resizing through scattered code.

Potential regressions:

- Extra surface layers and hover interpolation can add paint cost if applied to too many rows.
- Avoid per-frame expensive text measurement outside targeted truncation.

## Verification Gates

Run after each phase:

1. `scripts/validate.ps1`
2. Sync to `addons/Ultra ULX` only after validation.
3. Reload or hot-include through existing dev tooling.
4. Capture screenshots for Commands, Groups, Bans, Maps, Settings, Items, Auto-BHop, AI Bot.
5. Inspect for:
   - clipped labels
   - overlapping controls
   - empty first view
   - unreadable disabled text
   - modal or MOTD obstruction
   - wrong active/selected state
   - controls below usable height

## Recommended First Implementation Slice

Do not start by rewriting every tab.

First slice:

1. Add dark theme tokens and role painters.
2. Update root shell chrome while keeping `DPropertySheet` as hidden host.
3. Rebuild Commands as the reference module.
4. Capture screenshots.
5. Only then migrate Bans and Groups.

This gives the largest visual jump with the smallest protocol risk.
