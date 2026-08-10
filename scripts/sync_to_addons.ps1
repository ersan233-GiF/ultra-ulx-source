param(
	[string]$AddonName = "Ultra ULX"
)

$ErrorActionPreference = "Stop"
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$gmodRoot = (Resolve-Path (Join-Path $projectRoot "..")).Path
$addonsRoot = (Resolve-Path (Join-Path $gmodRoot "addons")).Path
$targetRoot = Join-Path $addonsRoot $AddonName

function Assert-PathUnder {
	param(
		[string]$Path,
		[string]$Root
	)

	$full = [System.IO.Path]::GetFullPath($Path)
	$base = [System.IO.Path]::GetFullPath($Root).TrimEnd("\") + "\"
	if (-not $full.StartsWith($base, [System.StringComparison]::OrdinalIgnoreCase)) {
		throw "Refusing to operate outside target root: $full"
	}
}

function Get-RelativePath {
	param(
		[string]$Base,
		[string]$Path
	)

	$baseUri = [System.Uri]::new(([System.IO.Path]::GetFullPath($Base).TrimEnd("\") + "\"))
	$itemUri = [System.Uri]::new([System.IO.Path]::GetFullPath($Path))
	[System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($itemUri).ToString()).Replace("/", "\")
}

function Mirror-Directory {
	param(
		[string]$Source,
		[string]$Destination
	)

	$sourceFull = (Resolve-Path $Source).Path
	if (-not (Test-Path -LiteralPath $Destination)) {
		New-Item -ItemType Directory -Path $Destination | Out-Null
	}
	$destinationFull = (Resolve-Path $Destination).Path
	Assert-PathUnder -Path $destinationFull -Root $targetRoot

	$copied = 0
	$removed = 0

	foreach ($sourceFile in Get-ChildItem -LiteralPath $sourceFull -Recurse -File -Force) {
		$relative = Get-RelativePath -Base $sourceFull -Path $sourceFile.FullName
		$targetFile = Join-Path $destinationFull $relative
		$targetDir = Split-Path -Parent $targetFile
		if (-not (Test-Path -LiteralPath $targetDir)) {
			New-Item -ItemType Directory -Path $targetDir | Out-Null
		}
		Copy-Item -LiteralPath $sourceFile.FullName -Destination $targetFile -Force
		$copied++
	}

	foreach ($targetFile in Get-ChildItem -LiteralPath $destinationFull -Recurse -File -Force) {
		$relative = Get-RelativePath -Base $destinationFull -Path $targetFile.FullName
		$sourceFile = Join-Path $sourceFull $relative
		if (-not (Test-Path -LiteralPath $sourceFile)) {
			Assert-PathUnder -Path $targetFile.FullName -Root $destinationFull
			Remove-Item -LiteralPath $targetFile.FullName -Force
			$removed++
		}
	}

	foreach ($targetDir in Get-ChildItem -LiteralPath $destinationFull -Recurse -Directory -Force | Sort-Object FullName -Descending) {
		$relative = Get-RelativePath -Base $destinationFull -Path $targetDir.FullName
		$sourceDir = Join-Path $sourceFull $relative
		if (-not (Test-Path -LiteralPath $sourceDir)) {
			Assert-PathUnder -Path $targetDir.FullName -Root $destinationFull
			Remove-Item -LiteralPath $targetDir.FullName -Recurse -Force
		}
	}

	[pscustomobject]@{
		Copied = $copied
		Removed = $removed
	}
}

Write-Host "Ultra ULX -> addons sync"
Write-Host "Source: $projectRoot"
Write-Host "Target: $targetRoot"
Write-Host ""

Assert-PathUnder -Path $targetRoot -Root $addonsRoot

Write-Host "[1/4] Validate source"
& (Join-Path $projectRoot "scripts\validate.ps1")
Write-Host ""

Write-Host "[2/4] Prepare target"
if (-not (Test-Path -LiteralPath $targetRoot)) {
	New-Item -ItemType Directory -Path $targetRoot | Out-Null
}
$targetRoot = (Resolve-Path $targetRoot).Path
Assert-PathUnder -Path $targetRoot -Root $addonsRoot

Write-Host "[3/4] Mirror lua directory"
$mirrorResult = Mirror-Directory -Source (Join-Path $projectRoot "lua") -Destination (Join-Path $targetRoot "lua")
Write-Host ("  Lua files copied: {0}" -f $mirrorResult.Copied)
Write-Host ("  Orphan lua files removed: {0}" -f $mirrorResult.Removed)

Write-Host "[4/4] Copy addon metadata"
foreach ($file in @("addon.json", "ulx.build", "ulib.build", "LICENSE.md")) {
	$sourceFile = Join-Path $projectRoot $file
	if (Test-Path -LiteralPath $sourceFile) {
		Copy-Item -LiteralPath $sourceFile -Destination (Join-Path $targetRoot $file) -Force
		Write-Host "  Copied $file"
	}
}

foreach ($obsolete in @("addon.txt", ".gluarc.json", ".luarc.json")) {
	$targetFile = Join-Path $targetRoot $obsolete
	if (Test-Path -LiteralPath $targetFile) {
		Assert-PathUnder -Path $targetFile -Root $targetRoot
		Remove-Item -LiteralPath $targetFile -Force
		Write-Host "  Removed obsolete $obsolete"
	}
}

foreach ($obsoleteDir in @("docs", "scripts", ".history", ".agents", ".vscode", "vpnhood_split_tunnel_setup")) {
	$targetDir = Join-Path $targetRoot $obsoleteDir
	if (Test-Path -LiteralPath $targetDir) {
		Assert-PathUnder -Path $targetDir -Root $targetRoot
		Remove-Item -LiteralPath $targetDir -Recurse -Force
		Write-Host "  Removed obsolete $obsoleteDir/"
	}
}

$luaCount = (Get-ChildItem -LiteralPath (Join-Path $targetRoot "lua") -Recurse -File -Force | Measure-Object).Count
Write-Host ""
Write-Host "Sync complete"
Write-Host "Target lua files: $luaCount"
