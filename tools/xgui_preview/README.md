# Ultra XGUI Love2D Preview

This is a fast layout preview for the Ultra XGUI reset. It does not execute
Garry's Mod Derma/VGUI. It renders the same intended layout model so spacing,
text alignment, hit areas, columns, and animation targets can be reviewed before
porting the result to GLua.

## Run

Install Love2D, then run from the repository root:

```powershell
love tools/xgui_preview
```

Or drag the `tools/xgui_preview` folder onto `love.exe`.

On this workstation you can also run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/xgui_preview/run.ps1
```

## Controls

- Click sidebar modules to switch rough module state.
- Click command categories to expand/collapse.
- Click a command row to render its operation panel.
- Press `F1` to toggle hover bounds.
- Press `1`, `2`, or `3` to preview common viewport sizes.

## Why This Exists

GMod is still the source of truth for final Derma behavior. This preview is for
the fast 80 percent: layout decisions, component density, text placement, and
motion targets. Final verification still happens through the in-game Dev Bridge
Inspector.
