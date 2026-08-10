# Ultra ULX Codex Guide

## Project Shape

- This repository is a Garry's Mod addon based on ULX/ULib. Runtime code lives under `lua/`.
- Treat `lua/ulx/shared`, `lua/ulx/server`, `lua/ulx/client`, and `lua/ulx/modules` as the core admin framework.
- Treat `lua/ulx/xgui` as the VGUI/XGUI UI layer and keep client/server net flows explicit.
- Language files live in `lua/ulx/language/*.lua`; keep `zh-cn`, `en`, `lzh`, and `ru` key sets synchronized.
- Development-only docs and scripts are intentionally excluded from addon packaging by `addon.json`.

## Editing Rules

- Preserve GLua/ULX style: tabs for Lua indentation, no broad formatting churn, and no unrelated modernization.
- Do not rewrite large legacy modules unless the task requires it. Prefer small patches around the behavior being changed.
- Keep realm boundaries clear: shared code must not call client-only or server-only APIs without `if CLIENT` or `if SERVER` guards.
- When adding user-facing messages or command output, add or update language keys in all four language files.
- Avoid introducing external dependencies for runtime addon code.
- Be careful with destructive operations in sync scripts. Never delete outside a verified addon target path.

## Validation

- After Lua, metadata, or language edits, run `pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/validate.ps1` when PowerShell is available.
- For language-only checks, `node scripts/check_langs.js` is the faster first pass.
- For addon deployment checks, use `pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/sync_to_addons.ps1` only when the user explicitly wants to mirror into `garrysmod/addons`.

## VS Code and Codex Workflow

- Prefer local Codex mode for this repository so the agent can read, edit, validate, and use the existing VS Code workspace context.
- Use `/auto-context` in the Codex IDE extension when you want open files, selections, and recent editor context included automatically.
- Use `/status` to verify the active model, context usage, and rate limits.
- Use `/review` for reviewing the dirty tree before packaging or release.
- For broad work, ask Codex to spawn project custom agents such as `ultra-glua-explorer`, `ultra-glua-implementer`, `ultra-language-sync`, `ultra-xgui-reviewer`, or `ultra-release-checker`.
