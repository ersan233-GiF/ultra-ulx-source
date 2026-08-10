# Ultra XGUI Design Brief - 2026-07-06

## Source Material Studied

- Local `skills` repository supplied by the user.
  - Engineering workflow: prototype, codebase-design, improve-codebase-architecture, implement, TDD guidance.
  - Useful principles: design multiple radically different UI variants, build deep modules with small interfaces, keep feedback loops tight, verify through screenshots and focused tests, document decisions before deleting prototype code.
- Local `awesome-design-md` repository supplied by the user.
  - Primary design references read: Claude, OpenCode, Cursor, Warp, Linear, Vercel, Raycast, Superhuman.
  - Most relevant to Ultra XGUI: Claude Code-style code-window cards, Cursor IDE mockup discipline, OpenCode terminal-native restraint, Warp terminal/workbench mood, Linear/Raycast dark surface ladders, Vercel tokenized component discipline.

## Core Lesson

Ultra XGUI should feel like a serious administration workbench, not a game skin or marketing page. The high-end developer-tool look comes from restrained systems:

- Few colors with clear roles.
- Surface hierarchy via color steps and 1px hairlines.
- Real product chrome as the main visual asset.
- Dense but readable command/workflow layouts.
- Small-radius controls.
- Precise focus, selected, disabled, active, and pressed states.
- Animation that clarifies state changes instead of decorating them.

## Recommended Product Direction

Use a command-workbench design language inspired by Codex, Claude Code, Linear, Raycast, Cursor, and OpenCode:

- Primary shell: dark or near-dark workbench for strong in-game overlay contrast.
- Alternate light profile may remain for users who prefer the current white workbench, but the reset should define one canonical profile first.
- Navigation should feel like a command palette plus admin sidebar, not a legacy tab strip.
- Each tab should open to useful data immediately; never an empty stage.
- Lists should use active-row surface lift, not heavy highlight blocks.
- Dangerous actions should be visually separated and require clear confirmation states.

## Visual Tokens To Establish First

Define these as shared theme primitives before touching individual modules:

- Canvas: base app background.
- Surface 1: panels and cards.
- Surface 2: selected/hovered rows and nested panels.
- Surface 3: focused controls, command palette row active state, modal surfaces.
- Hairline: default 1px border.
- Hairline strong: focus, selected, and modal edges.
- Ink: primary text.
- Muted: secondary text and metadata.
- Accent: one scarce command/status color.
- Success, warning, danger: semantic only, never decorative.

Recommended shape and density:

- Buttons and inputs: 6-8px radius.
- Cards/panels: 8-12px radius.
- List rows: 36-44px height depending on font size.
- Toolbar controls: minimum 40px height.
- Module gutters: 8-12px inside dense views, 16-24px around major panes.

## Typography Direction

Garry's Mod VGUI needs CJK-safe fonts, so use practical system fonts:

- Primary UI font: `Microsoft YaHei UI` or a CJK-safe fallback.
- Code/command font: use a monospace font where available for command strings, SteamID, map names, convars, and logs.
- Avoid large marketing-style hero type inside compact admin panes.
- Use display-size fonts only for module headers, not for dense data tables.

## Animation Direction

Keep animation short and stateful:

- Panel entrance: 120-180ms fade + small 4-8px slide.
- Row hover: lerped surface lift, no scale bounce.
- Tab/module switch: fade old content down, fade new content in.
- Modal open: 120ms alpha plus subtle y-offset.
- Toast/status update: quick fade/slide, auto-dismiss only for non-critical messages.
- Respect `xgui.settings.animationsEnabled`, `animTime`, and `animSpeed`.

Avoid:

- Repeating ambient gradients.
- Large scale transforms.
- Constant pulsing.
- Heavy drop shadows.
- Long easing that makes admin workflows feel slow.

## Component Model

The reset should deepen the existing framework modules instead of scattering new Paint functions:

- `xgui.theme`: all colors, fonts, panel roles, list styling, button/input states, skin registration.
- `xgui.layout`: metrics, text fitting, shell helpers, module headers, status pills, action bars, animation helpers.
- Module files: data wiring and tab-specific layout only.

Every module should be expressible with a small set of primitives:

- `makeWorkbenchShell`
- `makeCommandNav`
- `makeStage`
- `makeToolbar`
- `makeActionBar`
- `makeStatusPill`
- `styleListView`
- `styleModal`
- `animateIn`

## Proposed UI Variants For The Reset

Build 3 throwaway variants before committing to one:

1. Dark Command Center
   - Linear/Raycast inspired.
   - Dark surface ladder, white or blue primary action, command palette navigation.
   - Best for in-game contrast and Codex-like tool feeling.

2. Warm Code Workbench
   - Claude/Cursor inspired.
   - Warm light canvas, dark code/status cards, scarce coral/orange/blue accent.
   - Best if the goal is approachable, readable, less aggressive.

3. Terminal Native Admin
   - OpenCode/Warp inspired.
   - Monospace-heavy labels, bracket/status glyphs, very flat surfaces, compact rows.
   - Best for power-user identity, but riskier for casual admins.

The winning direction should be chosen from screenshots inside Garry's Mod, not from static code review.

## Ultra XGUI Migration Order

1. Freeze the theme tokens and animation primitives.
2. Replace the top XGUI tab strip with a modern command-workbench navigation model.
3. Rebuild Commands as the reference module.
4. Rebuild Groups and Bans next because they expose list/detail/action patterns.
5. Rebuild Settings after the list/detail/action primitives settle.
6. Rebuild Items, Maps, Auto-BHop, and AI Bot with the same shell.
7. Rework modals and detail windows.
8. Run screenshot capture for every tab and subtab.
9. Only then sync into `addons/Ultra ULX`.

## Verification Expectations

Use the existing dev-tools loop:

- Validate build/language metadata.
- Sync dev directory to addon.
- Reload map or hot-include when safe.
- Capture XGUI screenshots through the game renderer.
- Inspect UI tree for overlap, clipping, modal/MOTD obstruction, and unreadable text.

Quality gates:

- No clipped labels at default and high font size.
- No empty initial module stages.
- No controls below usable height.
- No modal blocking screenshot captures unless the modal is the target.
- No one-off Paint styling where a theme role should exist.
- No action color used decoratively.

## Design Guardrails

- Product chrome is the visual identity. Show real commands, users, maps, permissions, bans, and convars.
- Use color sparingly. Accent means action, focus, or status.
- Use hairlines and surface lifts before shadows.
- Keep row-level interaction precise and keyboard/mouse friendly.
- Preserve ULX's existing permission and command logic.
- Keep VGUI creation outside per-frame Paint hooks.
- Use docking/responsive layout for new work; avoid legacy fixed coordinates except inside old compatibility islands.
