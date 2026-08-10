param(
	[string]$Root = (Resolve-Path ".").Path,
	[string]$OutDir = "docs"
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$Root = [System.IO.Path]::GetFullPath($Root)
$xguiRoot = Join-Path $Root "lua\ulx\xgui"
$modulesRoot = Join-Path $Root "lua\ulx\modules\cl"
$outRoot = Join-Path $Root $OutDir

if (-not (Test-Path -LiteralPath $outRoot)) {
	New-Item -ItemType Directory -Path $outRoot | Out-Null
}

$files = @()
foreach ($path in @($xguiRoot, $modulesRoot)) {
	if (Test-Path -LiteralPath $path) {
		$files += Get-ChildItem -LiteralPath $path -Recurse -Filter *.lua -File
	}
}

$rows = foreach ($file in $files) {
	$text = [System.IO.File]::ReadAllText($file.FullName)
	$rel = $file.FullName.Substring($Root.Length + 1).Replace("\", "/")
	$fixed = [regex]::Matches($text, "\b[xywh]\s*=\s*-?\d+").Count
	$xlibCreates = [regex]::Matches($text, "xlib\.make[a-zA-Z]+").Count
	$vguiCreates = [regex]::Matches($text, "vgui\.Create").Count
	$dockCalls = [regex]::Matches($text, "[:.]Dock\s*\(").Count
	$dockSpacing = [regex]::Matches($text, "Dock(?:Padding|Margin)\s*\(").Count
	$layoutHelper = [regex]::Matches($text, "xgui\.layout\.").Count
	$themeHelper = [regex]::Matches($text, "xgui\.theme\.").Count
	$buttons = [regex]::Matches($text, "makebutton|DButton").Count
	$longLabels = [regex]::Matches($text, "label\s*=\s*""[^""]{22,}""|SetText\s*\(\s*""[^""]{22,}""").Count
	$paintOverrides = [regex]::Matches($text, "\.Paint\s*=\s*function").Count
	$responsive = [regex]::Matches($text, "applyResponsiveLayout|XGUIResponsiveLayout|makeDockShell").Count

	[pscustomobject]@{
		file = $rel
		fixed_xywh = $fixed
		xlib_creates = $xlibCreates
		vgui_creates = $vguiCreates
		dock_calls = $dockCalls
		dock_spacing = $dockSpacing
		layout_helpers = $layoutHelper
		theme_helpers = $themeHelper
		buttons = $buttons
		long_literal_labels = $longLabels
		paint_overrides = $paintOverrides
		responsive_hooks = $responsive
		score = ($fixed * 2) + ($longLabels * 3) + $buttons - ($dockCalls * 2) - ($layoutHelper * 3) - ($responsive * 24)
	}
}

$ranked = $rows | Sort-Object score -Descending
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$reportPath = Join-Path $outRoot "XGUI_UI_AUDIT_$timestamp.md"

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("# XGUI UI Audit")
$lines.Add("")
$lines.Add("Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
$lines.Add("")
$lines.Add("This report ranks XGUI files by migration pressure. Higher score means more fixed coordinates, long literal labels, or button-heavy legacy layout, offset by dock/layout helper usage.")
$lines.Add("")
$lines.Add("## Summary")
$lines.Add("")
$lines.Add("- Files scanned: $($rows.Count)")
$lines.Add("- Fixed x/y/w/h assignments: $(($rows | Measure-Object fixed_xywh -Sum).Sum)")
$lines.Add("- Dock calls: $(($rows | Measure-Object dock_calls -Sum).Sum)")
$lines.Add("- Layout helper calls: $(($rows | Measure-Object layout_helpers -Sum).Sum)")
$lines.Add("- Long literal labels: $(($rows | Measure-Object long_literal_labels -Sum).Sum)")
$lines.Add("- Responsive hooks/functions: $(($rows | Measure-Object responsive_hooks -Sum).Sum)")
$lines.Add("")
$lines.Add("## Highest Priority")
$lines.Add("")
$lines.Add("| File | Score | Fixed xywh | Buttons | Long Labels | Dock | Layout Helpers | Responsive | Paint Overrides |")
$lines.Add("|---|---:|---:|---:|---:|---:|---:|---:|---:|")

foreach ($row in ($ranked | Select-Object -First 20)) {
	$lines.Add("| `$($row.file)` | $($row.score) | $($row.fixed_xywh) | $($row.buttons) | $($row.long_literal_labels) | $($row.dock_calls) | $($row.layout_helpers) | $($row.responsive_hooks) | $($row.paint_overrides) |")
}

$lines.Add("")
$lines.Add("## Suggested Order")
$lines.Add("")
$lines.Add("1. Migrate high-score tabs to `xgui.layout.makeDockShell` where practical.")
$lines.Add("2. Replace long literal labels with language keys or `xgui.layout.fitText`.")
$lines.Add("3. Keep custom `Paint` overrides only where they express a shared role; otherwise move them into `xgui.theme`.")
$lines.Add("4. Prefer `Dock`, `DockPadding`, and `DockMargin` for new panels.")

[System.IO.File]::WriteAllText($reportPath, ($lines -join "`n"), $Utf8NoBom)

[ordered]@{
	report = $reportPath
	files_scanned = $rows.Count
	top = @($ranked | Select-Object -First 10)
} | ConvertTo-Json -Depth 20
