param(
	[switch]$Strict
)

$ErrorActionPreference = "Stop"
$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$utf8Strict = [System.Text.UTF8Encoding]::new($false, $true)
$errors = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Add-ValidationError {
	param([string]$Message)
	$script:errors.Add($Message)
}

function Add-ValidationWarning {
	param([string]$Message)
	$script:warnings.Add($Message)
}

function Read-Utf8Text {
	param([string]$Path)
	[System.IO.File]::ReadAllText((Join-Path $root $Path), $utf8Strict)
}

function Get-RelativePath {
	param([string]$Path)
	$resolved = Resolve-Path $Path
	$baseUri = [System.Uri]::new(($root.Path.TrimEnd('\') + '\'))
	$itemUri = [System.Uri]::new($resolved.Path)
	[System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($itemUri).ToString()).Replace('/', '\')
}

Push-Location $root
try {
	Write-Host "Ultra ULX PowerShell validation"
	Write-Host "Root: $root"
	Write-Host ""

	Write-Host "[1/5] JSON files"
	foreach ($jsonFile in @("addon.json", ".gluarc.json")) {
		if (-not (Test-Path $jsonFile)) {
			Add-ValidationWarning "$jsonFile is missing"
			continue
		}
		try {
			Get-Content -Raw -Encoding UTF8 $jsonFile | ConvertFrom-Json | Out-Null
			Write-Host "  OK $jsonFile"
		} catch {
			Add-ValidationError "$jsonFile is invalid JSON: $($_.Exception.Message)"
		}
	}

	Write-Host "[2/5] Version/build metadata"
	foreach ($required in @("LICENSE.md", "ulx.build", "ulib.build")) {
		if (-not (Test-Path $required)) {
			Add-ValidationError "$required is missing"
		}
	}
	$addon = Get-Content -Raw -Encoding UTF8 "addon.json" | ConvertFrom-Json
	$defines = Read-Utf8Text "lua\ulx\shared\defines.lua"
	$versionMatch = [regex]::Match($defines, 'ulx\.VERSION\s*=\s*"([^"]+)"')
	if (-not $versionMatch.Success) {
		Add-ValidationError "lua\ulx\shared\defines.lua does not define ulx.VERSION"
	} elseif ($versionMatch.Groups[1].Value -ne $addon.version) {
		Add-ValidationError "ulx.VERSION ($($versionMatch.Groups[1].Value)) does not match addon.json version ($($addon.version))"
	}
	if ($defines -notmatch 'ULib\.RELEASE\s*=\s*false') {
		Add-ValidationError "ULib.RELEASE should be false in the development tree"
	}
	if ((Get-Content -Raw -Encoding UTF8 "ulx.build").Trim() -notmatch '^\d+$') {
		Add-ValidationError "ulx.build must contain a numeric build id"
	}
	if ((Get-Content -Raw -Encoding UTF8 "ulib.build").Trim() -notmatch '^\d+$') {
		Add-ValidationError "ulib.build must contain a numeric build id"
	}

	Write-Host "[3/5] Language keys"
	$langFiles = Get-ChildItem "lua\ulx\language" -Filter "*.lua" | Sort-Object Name
	$langKeys = [System.Collections.Generic.Dictionary[string,object]]::new([System.StringComparer]::Ordinal)
	foreach ($file in $langFiles) {
		$text = [System.IO.File]::ReadAllText($file.FullName, $utf8Strict)
		$seen = [System.Collections.Generic.Dictionary[string,bool]]::new([System.StringComparer]::Ordinal)
		foreach ($match in [regex]::Matches($text, 'T\["([^"]+)"\]\s*=')) {
			$key = $match.Groups[1].Value
			if ($seen.ContainsKey($key)) {
				Add-ValidationError "$($file.Name) has duplicate language key: $key"
			}
			$seen[$key] = $true
		}
		$langKeys[$file.BaseName] = $seen
		Write-Host ("  {0}: {1} key(s)" -f $file.Name, $seen.Count)
	}
	if (-not $langKeys.ContainsKey("zh-cn")) {
		Add-ValidationError "zh-cn language file is missing"
	} else {
		$base = $langKeys["zh-cn"]
		foreach ($lang in $langKeys.Keys) {
			if ($lang -eq "zh-cn") { continue }
			foreach ($key in $base.Keys) {
				if (-not $langKeys[$lang].ContainsKey($key)) {
					Add-ValidationError "$lang is missing language key: $key"
				}
			}
		}
	}

	$referencePatterns = @(
		[regex]'(?:ULib\.ulx_lang|L|TL|Tsv)\.T\(\s*"([^"]+)"',
		[regex]'xgui\.T\(\s*"([^"]+)"',
		[regex]'fancyLogKeyed(?:Silent)?\(\s*[^,\r\n]+,\s*"([^"]+)"',
		[regex]'keyedBroadcast(?:Filtered)?\(\s*"([^"]+)"'
	)
	$definedBase = if ($langKeys.ContainsKey("zh-cn")) { $langKeys["zh-cn"] } else { @{} }
	foreach ($file in Get-ChildItem "lua" -Recurse -Filter "*.lua") {
		if ($file.FullName -like "*\lua\ulx\language\*") { continue }
		$lines = [System.IO.File]::ReadAllLines($file.FullName, $utf8Strict)
		for ($i = 0; $i -lt $lines.Count; $i++) {
			foreach ($pattern in $referencePatterns) {
				foreach ($match in $pattern.Matches($lines[$i])) {
					$key = $match.Groups[1].Value
					$afterMatch = $lines[$i].Substring($match.Index + $match.Length)
					if ($afterMatch -match '^\s*\.\.') { continue }
					if ($key -like "*..*" -or $key -like "*%*") { continue }
					if (-not $definedBase.ContainsKey($key)) {
						$relative = Get-RelativePath $file.FullName
						Add-ValidationError "${relative}:$($i + 1) references missing language key: $key"
					}
				}
			}
		}
	}

	Write-Host "[4/5] Literal include/AddCSLuaFile paths"
	$includeRegex = [regex]'(?:include|AddCSLuaFile)\(\s*"([^"]+\.lua)"'
	foreach ($file in Get-ChildItem "lua" -Recurse -Filter "*.lua") {
		$lines = [System.IO.File]::ReadAllLines($file.FullName, $utf8Strict)
		for ($i = 0; $i -lt $lines.Count; $i++) {
			foreach ($match in $includeRegex.Matches($lines[$i])) {
				$target = $match.Groups[1].Value
				if ($target -like "*..*" -or $target -like "*`$*" -or $target -like "*""*") { continue }
				$normalized = $target.Replace("/", "\")
				if ($normalized.StartsWith("ulx\")) {
					$candidate = Join-Path $root ("lua\" + $normalized)
				} elseif ($normalized.StartsWith("ulib\")) {
					$candidate = Join-Path $root ("lua\" + $normalized)
				} elseif ($normalized.StartsWith("xgui\")) {
					$candidate = Join-Path $root ("lua\ulx\" + $normalized)
				} else {
					$candidate = Join-Path $file.DirectoryName $normalized
				}
				if (-not (Test-Path $candidate)) {
					$relative = Get-RelativePath $file.FullName
					Add-ValidationError "${relative}:$($i + 1) includes missing file: $target"
				}
			}
		}
	}

	Write-Host "[5/5] Summary"
	if ($warnings.Count -gt 0) {
		Write-Host ""
		Write-Host "Warnings:"
		foreach ($warning in $warnings) { Write-Host "  WARN $warning" }
	}
	if ($errors.Count -gt 0) {
		Write-Host ""
		Write-Host "Errors:"
		foreach ($errorItem in $errors) { Write-Host "  ERROR $errorItem" }
		exit 1
	}
	if ($Strict -and $warnings.Count -gt 0) {
		exit 1
	}
	Write-Host "OK: 0 error(s), $($warnings.Count) warning(s)"
} finally {
	Pop-Location
}
