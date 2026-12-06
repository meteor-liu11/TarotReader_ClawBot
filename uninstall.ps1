# Tarot ClawBot - uninstall script (reverses setup.ps1).
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$OpenClawHome = Join-Path $env:USERPROFILE '.openclaw'
$EnvFile = Join-Path $Root '.env'

Write-Host 'Tarot ClawBot uninstall' -ForegroundColor Green
Write-Host 'This removes what setup.ps1 installed:'
Write-Host ("  - global npm package: openclaw")
Write-Host ("  - OpenClaw state dir: " + $OpenClawHome)
Write-Host ("  - local env file:     " + $EnvFile)
Write-Host ''
$confirm = Read-Host 'Type YES to continue'
if ($confirm -ne 'YES') { Write-Host 'Cancelled. Nothing was changed.'; exit 0 }

# 1. Global OpenClaw CLI
if (Get-Command openclaw -ErrorAction SilentlyContinue) {
  npm uninstall -g openclaw
  Write-Host 'Removed global openclaw CLI.' -ForegroundColor Green
} else {
  Write-Host 'No global openclaw CLI found; skipped.'
}

# 2. OpenClaw state directory
if (Test-Path -LiteralPath $OpenClawHome) {
  Remove-Item -LiteralPath $OpenClawHome -Recurse -Force
  Write-Host 'Removed OpenClaw state directory.' -ForegroundColor Green
} else {
  Write-Host 'No OpenClaw state directory found; skipped.'
}

# 3. Local .env
if (Test-Path -LiteralPath $EnvFile) {
  Remove-Item -LiteralPath $EnvFile -Force
  Write-Host 'Removed local .env.' -ForegroundColor Green
} else {
  Write-Host 'No local .env found; skipped.'
}

Write-Host ''
Write-Host 'Done. Node.js and the project files were kept.' -ForegroundColor Green
Write-Host 'To fully reset, delete the project folder as well.'
