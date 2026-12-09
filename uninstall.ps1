# Tarot ClawBot - uninstall script (reverses setup.ps1).
# ASCII only for Windows PowerShell 5.1 compatibility.
# Safe by default: it never removes an OpenClaw state directory that existed
# before setup.ps1 ran, and it never removes a pre-existing openclaw CLI.

[CmdletBinding()]
param(
  [switch]$ForceAll
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$DefaultStateDir = Join-Path $env:USERPROFILE '.openclaw'
$EnvFile = Join-Path $Root '.env'

function Assert-SafeStateDir([string]$Path) {
  if (-not $Path) { throw 'Refusing to remove an empty state directory path.' }
  $full = [System.IO.Path]::GetFullPath($Path.Trim().Trim('"'))
  if ($full -match '^[A-Za-z]:\\?$') {
    throw ("Refusing to remove a drive root: " + $full)
  }
  if (-not $full.EndsWith('.openclaw', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw ("Refusing to remove a non-OpenClaw state directory: " + $full)
  }
  return $full
}

$marker = $null
$markerPath = Join-Path $DefaultStateDir 'tarot-clawbot-setup.json'
if (Test-Path -LiteralPath $markerPath) {
  try {
    $marker = Get-Content -LiteralPath $markerPath -Raw | ConvertFrom-Json
  } catch {
    $marker = $null
  }
}

$stateDir = $DefaultStateDir
if ($marker -and $marker.stateDir) { $stateDir = [string]$marker.stateDir }
$workspace = ''
if ($marker -and $marker.workspace) { $workspace = [string]$marker.workspace }
$stateExistedBefore = $false
$openclawInstalledBySetup = $false
if ($marker) {
  $stateExistedBefore = $marker.stateExistedBefore -eq $true
  $openclawInstalledBySetup = $marker.openclawInstalledBySetup -eq $true
}

Write-Host 'Tarot ClawBot uninstall' -ForegroundColor Green
Write-Host 'Safe mode removes only what setup.ps1 created and leaves existing OpenClaw data alone.'
if ($ForceAll) {
  Write-Host 'FORCE mode will also remove the OpenClaw CLI and the whole state directory if present.' -ForegroundColor Red
}
Write-Host ("  - local env file:     " + $EnvFile)
if ($marker) {
  Write-Host ("  - setup workspace:    " + $workspace)
  if ($openclawInstalledBySetup) { Write-Host '  - global npm package: openclaw (installed by setup.ps1)' }
  if (-not $stateExistedBefore) { Write-Host ("  - OpenClaw state dir: " + $stateDir + " (created by setup.ps1)") }
} else {
  Write-Host '  - setup marker not found; safe mode will only remove the project .env file.'
}
Write-Host ''
$confirm = Read-Host 'Type YES to continue'
if ($confirm -ne 'YES') { Write-Host 'Cancelled. Nothing was changed.'; exit 0 }

# 1. Local .env
if (Test-Path -LiteralPath $EnvFile) {
  Remove-Item -LiteralPath $EnvFile -Force
  Write-Host 'Removed local .env.' -ForegroundColor Green
} else {
  Write-Host 'No local .env found; skipped.'
}

# 2. Workspace created by setup.ps1
if ($workspace) {
  $workspaceFull = [System.IO.Path]::GetFullPath($workspace)
  $stateFull = [System.IO.Path]::GetFullPath($stateDir)
  if ($workspaceFull.StartsWith($stateFull, [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $workspaceFull)) {
    Remove-Item -LiteralPath $workspaceFull -Recurse -Force
    Write-Host 'Removed the tarot agent workspace.' -ForegroundColor Green
  } else {
    Write-Host 'Skipped workspace removal: it is outside the recorded state directory or already gone.'
  }
}

# 3. Global OpenClaw CLI, only if setup.ps1 installed it (or ForceAll was requested).
$removeGlobalCli = ($marker -and $openclawInstalledBySetup) -or $ForceAll
if ($removeGlobalCli -and (Get-Command openclaw -ErrorAction SilentlyContinue)) {
  & npm uninstall -g openclaw
  if ($LASTEXITCODE -ne 0) { Write-Warning 'npm could not remove the global openclaw CLI; remove it manually.' }
  else { Write-Host 'Removed global openclaw CLI.' -ForegroundColor Green }
} else {
  Write-Host 'Global openclaw CLI was left in place.' -ForegroundColor Yellow
}

# 4. OpenClaw state directory, only if setup.ps1 created it (or ForceAll was requested).
$removeStateDir = ($marker -and -not $stateExistedBefore) -or $ForceAll
if ($removeStateDir -and (Test-Path -LiteralPath $stateDir)) {
  $safeStateDir = Assert-SafeStateDir -Path $stateDir
  Remove-Item -LiteralPath $safeStateDir -Recurse -Force
  Write-Host 'Removed OpenClaw state directory.' -ForegroundColor Green
} else {
  Write-Host 'OpenClaw state directory was left in place.' -ForegroundColor Yellow
  if ($marker) {
    Write-Host '  If it was created by a newer setup run, remove it manually after checking its contents.' -ForegroundColor DarkGray
  }
}

# 5. Marker file
if ($marker -and (Test-Path -LiteralPath $markerPath)) {
  Remove-Item -LiteralPath $markerPath -Force
}

Write-Host ''
Write-Host 'Done. Node.js and the project files were kept.' -ForegroundColor Green
Write-Host 'To fully reset, delete the project folder as well.'
