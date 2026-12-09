# Set up the local draw backend only. Does NOT install OpenClaw.
# Use this for Doubao Work / WorkBuddy mode.
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param(
  [switch]$SkipNodeInstall
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$EnvFile = Join-Path $Root '.env'

Write-Host 'Tarot ClawBot - local backend setup (no OpenClaw)' -ForegroundColor Green

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  if ($SkipNodeInstall) {
    throw 'Node.js is missing. Install Node 22+ and rerun, or drop -SkipNodeInstall to install it via winget.'
  }
  $answer = Read-Host 'Node.js is missing. Install Node.js LTS via winget now? (y/n)'
  if ($answer -notmatch '^(y|yes)$') { throw 'Node.js is required.' }
  & winget install OpenJS.NodeJS.LTS --silent --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) { throw 'Node.js installation failed.' }
  Write-Host 'Node installed. Close and reopen this PowerShell window, then rerun this script.' -ForegroundColor Yellow
  exit 0
}
Write-Host ("  node " + (& node --version))

if (Test-Path -LiteralPath $EnvFile) {
  Write-Host '  .env already exists; leaving it unchanged.' -ForegroundColor Yellow
} else {
  $envText = @(
    'PORT=8787',
    'HOST=127.0.0.1',
    'PUBLIC_BASE_URL=http://127.0.0.1:8787',
    'GATEWAY_MODE=mock',
    'READING_MODE=template',
    'OPENAI_API_KEY=',
    'OPENAI_BASE_URL=https://api.openai.com/v1',
    'OPENAI_MODEL=gpt-4o-mini',
    'AGENT_ID=tarot',
    'CHANNEL=workbuddy',
    ''
  ) -join "`n"
  [System.IO.File]::WriteAllText($EnvFile, $envText, [System.Text.UTF8Encoding]::new($false))
  Write-Host '  Wrote .env (gitignored) for local backend mode.' -ForegroundColor Green
}

Write-Host ''
Write-Host 'Starting the local backend now ...' -ForegroundColor Cyan
& (Join-Path $PSScriptRoot 'wake-tarot.ps1')
Write-Host 'Backend is running. You can also start it later with:' -ForegroundColor Green
Write-Host '  .\scripts\wake-tarot.ps1'
Write-Host 'Then let your agent read skills\workbuddy-tarot\SKILL.md.'
