# Wake the local Tarot ClawBot stack on demand.
# Safe to run repeatedly: already-running services are reused.
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param(
  [ValidateRange(10, 300)]
  [int]$WaitSeconds = 90
)

$ErrorActionPreference = 'Stop'
$DemoRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'resolve-oc.ps1')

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

function Get-GatewayHealth {
  try { return Invoke-RestMethod -Uri 'http://127.0.0.1:18789/health' -TimeoutSec 3 } catch { return $null }
}

$NodePath = Find-NodePath
$OpenClawCommand = $null
$StateDir = Join-Path $env:USERPROFILE '.openclaw'
try {
  $runtime = Resolve-TarotRuntime -DemoRoot $DemoRoot
  $OpenClawCommand = $runtime.OpenClawCommand
  $StateDir = $runtime.OpenClawStateDir
} catch {
  if ($env:OPENCLAW_STATE_DIR) { $StateDir = $env:OPENCLAW_STATE_DIR }
}

$env:OPENCLAW_STATE_DIR = $StateDir
$env:TAROT_NODE_PATH = $NodePath
if ($OpenClawCommand) { $env:TAROT_OPENCLAW_CMD = $OpenClawCommand }

$app = Get-AppHealth
if ($app -and $app.ok -eq $true -and $app.cards -eq 78) {
  $gateway = Get-GatewayHealth
  $result = [ordered]@{
    ok = $true
    app = 'http://127.0.0.1:8787'
    appLive = $true
    gatewayLive = ($null -ne $gateway -and $gateway.status -eq 'live')
    message = 'ClawBot is already running.'
  }
  $result | ConvertTo-Json -Compress
  exit 0
}

# Gateway is optional for local Workbuddy/Doubao mode, but start it when available.
$gatewayLive = $false
if ($OpenClawCommand) {
  $gateway = Get-GatewayHealth
  if ($gateway -and $gateway.status -eq 'live') {
    $gatewayLive = $true
  } else {
    $gatewayLauncher = Join-Path $PSScriptRoot 'start-gateway.ps1'
    Start-Process -FilePath 'powershell.exe' `
      -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $gatewayLauncher + '"')) `
      -WindowStyle Hidden | Out-Null
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    while ((Get-Date) -lt $deadline) {
      Start-Sleep -Seconds 2
      $gateway = Get-GatewayHealth
      if ($gateway -and $gateway.status -eq 'live') { $gatewayLive = $true; break }
    }
    if (-not $gatewayLive) {
      Write-Warning 'Gateway did not become live; continuing with the local app in mock mode.'
    }
  }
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
  throw "ClawBot app did not become healthy within $WaitSeconds seconds. Log: $detail"
}

$result = [ordered]@{
  ok = $true
  app = 'http://127.0.0.1:8787'
  appLive = $appLive
  gatewayLive = $gatewayLive
  message = 'ClawBot stack is ready.'
}
$result | ConvertTo-Json -Compress
