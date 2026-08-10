param(
	[string]$LoveExe = "D:\程序\love2d\LOVE\love.exe"
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$project = $PSScriptRoot

if (-not (Test-Path -LiteralPath $LoveExe)) {
	$cmd = Get-Command love -ErrorAction SilentlyContinue
	if ($cmd) {
		$LoveExe = $cmd.Source
	} else {
		$found = Get-ChildItem -Path "C:\Program Files", "C:\Program Files (x86)", "D:\程序" -Filter love.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
		if ($found) {
			$LoveExe = $found.FullName
		}
	}
}

if (-not (Test-Path -LiteralPath $LoveExe)) {
	throw "Love2D executable not found. Pass -LoveExe 'path\to\love.exe'."
}

Start-Process -FilePath $LoveExe -ArgumentList @($project) -WorkingDirectory $root
