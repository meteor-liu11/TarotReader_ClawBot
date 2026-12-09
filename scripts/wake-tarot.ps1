# Wake the local Tarot ClawBot backend on demand.
# This path does NOT require OpenClaw. It only starts the Node.js draw service.
# Safe to run repeatedly: an already-running service is reused.
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param(
  [ValidateRange(10, 300)]
  [int]$WaitSeconds = 90
)

$ErrorActionPreference = 'Stop'
$DemoRoot = Split-Path -Parent $PSScriptRoot

function Find-NodePath {
  if ($env:TAROT_NODE_PATH -and (Test-Path -LiteralPath $env:TAROT_NODE_PATH)) {
    return $env:TAROT_NODE_PATH
  }
  $cmd = Get-Command node -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  $candidates = @()
  if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'nodejs\node.exe') }
  if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'nodejs\node.exe') }
  if ($env:LOCALAPPDATA) { $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe') }
  foreach ($candidate in $candidates) {
    if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
  }
  throw 'Node.js was not found. Install Node 22+ or set TAROT_NODE_PATH.'
}

function Get-AppHealth {
  try { return Invoke-RestMethod -Uri 'http://127.0.0.1:8787/health' -TimeoutSec 3 } catch { return $null }
}

$NodePath = Find-NodePath
$app = Get-AppHealth
if ($app -and $app.ok -eq $true -and $app.cards -eq 78) {
  $result = [ordered]@{
    ok = $true
    app = 'http://127.0.0.1:8787'
    appLive = $true
    mode = 'local-backend'
    message = 'ClawBot backend is already running.'
  }
  $result | ConvertTo-Json -Compress
  exit 0
}

$workRoot = Join-Path $DemoRoot '.work'
if (-not (Test-Path -LiteralPath $workRoot)) { New-Item -ItemType Directory -Path $workRoot -Force | Out-Null }
$appOut = Join-Path $workRoot 'wake-tarot.out.log'
$appErr = Join-Path $workRoot 'wake-tarot.err.log'

Start-Process -FilePath $NodePath `
  -ArgumentList @('src\server.mjs') `
  -WorkingDirectory $DemoRoot `
  -WindowStyle Hidden `
  -RedirectStandardOutput $appOut `
  -RedirectStandardError $appErr | Out-Null

$appLive = $false
$deadline = (Get-Date).AddSeconds($WaitSeconds)
while ((Get-Date) -lt $deadline) {
  Start-Sleep -Seconds 2
  $app = Get-AppHealth
  if ($app -and $app.ok -eq $true -and $app.cards -eq 78) { $appLive = $true; break }
}
if (-not $appLive) {
  $detail = if (Test-Path -LiteralPath $appErr) { (Get-Content -LiteralPath $appErr -Raw) } else { 'no log' }
  throw "ClawBot backend did not become healthy within $WaitSeconds seconds. Log: $detail"
}

$result = [ordered]@{
  ok = $true
  app = 'http://127.0.0.1:8787'
  appLive = $appLive
  mode = 'local-backend'
  message = 'ClawBot backend is ready.'
}
$result | ConvertTo-Json -Compress
