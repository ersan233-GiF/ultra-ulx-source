#!/usr/bin/env pwsh
# Ultra ULX — VSCode GLua 扩展诊断脚本
# 检查必需的 GLua 语言服务器扩展是否已安装

$required = @(
    @{ id = "sumneko.lua"; name = "Lua Language Server"; critical = $true }
    @{ id = "Pollux.gmod-glua-ls"; name = "GLua Language Server"; critical = $true }
    @{ id = "venner.vscode-glua-enhanced"; name = "GLua Enhanced"; critical = $true }
    @{ id = "acidic9.glua"; name = "GLua Syntax Highlight"; critical = $false }
    @{ id = "eamodio.gitlens"; name = "GitLens"; critical = $false }
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  VSCode GLua 扩展诊断" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 code 命令是否可用
$codeCmd = Get-Command code -ErrorAction SilentlyContinue
if (-not $codeCmd) {
    Write-Host "  ✗ VSCode 'code' 命令不可用" -ForegroundColor Red
    Write-Host "    请在 VSCode 中执行: Ctrl+Shift+P → 'Shell Command: Install code command in PATH'" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  或者手动检查扩展: Ctrl+Shift+X 打开扩展面板" -ForegroundColor Yellow
    exit 1
}

Write-Host "  ✓ VSCode 命令行工具已安装" -ForegroundColor Green
Write-Host ""

# 获取已安装扩展
$installed = & code --list-extensions 2>$null

Write-Host "检查必需扩展:" -ForegroundColor Cyan
Write-Host ""

$missing = @()
foreach ($ext in $required) {
    $found = $installed -contains $ext.id
    $icon = if ($found) { "✓" } else { "✗" }
    $color = if ($found) { "Green" } else { if ($ext.critical) { "Red" } else { "Yellow" } }
    $status = if ($found) { "已安装" } else { "未安装" }

    Write-Host "  $icon " -ForegroundColor $color -NoNewline
    Write-Host "$($ext.name) " -NoNewline
    Write-Host "($status)" -ForegroundColor $color

    if (-not $found) {
        $missing += $ext
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

if ($missing.Count -eq 0) {
    Write-Host "  ✓ 所有扩展已安装!" -ForegroundColor Green
    Write-Host ""
    Write-Host "如果仍无高亮/报错显示, 尝试:" -ForegroundColor Yellow
    Write-Host "  1. 重新加载 VSCode 窗口: Ctrl+Shift+P → 'Reload Window'" -ForegroundColor Yellow
    Write-Host "  2. 打开任意 .lua 文件检查右下角状态栏是否显示 'Lua' 或 'GLua'" -ForegroundColor Yellow
    Write-Host "  3. 查看输出面板: Ctrl+Shift+U → 选择 'Lua' 或 'GLua Language Server'" -ForegroundColor Yellow
} else {
    Write-Host "  ✗ 缺少 $($missing.Count) 个扩展" -ForegroundColor Red
    Write-Host ""
    Write-Host "安装方法:" -ForegroundColor Yellow
    Write-Host "  1. VSCode 中按 Ctrl+Shift+P" -ForegroundColor Cyan
    Write-Host "  2. 输入: Extensions: Show Recommended Extensions" -ForegroundColor Cyan
    Write-Host "  3. 点击 '全部安装' 按钮" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "或者在终端执行:" -ForegroundColor Yellow
    foreach ($ext in $missing) {
        Write-Host "  code --install-extension $($ext.id)" -ForegroundColor Cyan
    }
}

Write-Host "========================================" -ForegroundColor Cyan
