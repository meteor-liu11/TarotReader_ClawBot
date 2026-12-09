$ErrorActionPreference = 'Stop'

$DemoRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'resolve-oc.ps1')
$runtime = Resolve-TarotRuntime -DemoRoot $DemoRoot
$OpenClawCommand = $runtime.OpenClawCommand
$env:OPENCLAW_STATE_DIR = $runtime.OpenClawStateDir

Write-Host 'Starting OpenClaw Gateway ...' -ForegroundColor Cyan
Write-Host 'Keep this window open. Press Ctrl+C to stop the Gateway.' -ForegroundColor DarkGray

# --allow-unconfigured is required by this installation's existing local profile.
& $OpenClawCommand gateway run --allow-unconfigured
exit $LASTEXITCODE
