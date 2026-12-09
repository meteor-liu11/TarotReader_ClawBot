# Stop the local backend and remove only what this project created.
# Run this before deleting the extracted folder.
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param(
  [switch]$RemoveNode
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

Write-Host 'Tarot ClawBot - local backend cleanup' -ForegroundColor Green
$confirm = Read-Host 'Type YES to stop the backend and delete .env/data/.work in this folder'
if ($confirm -ne 'YES') { Write-Host 'Cancelled.'; exit 0 }

# Stop node processes started from this project folder.
try {
  $procs = Get-CimInstance Win32_Process -Filter "Name='node.exe'" | Where-Object {
    $_.CommandLine -and $_.CommandLine -like ('*' + $Root + '*')
  }
  foreach ($proc in $procs) {
    try { Stop-Process -Id $proc.ProcessId -Force -ErrorAction SilentlyContinue } catch { }
  }
} catch { }

foreach ($rel in @('.env', 'data', '.work')) {
  $target = Join-Path $Root $rel
  if (Test-Path -LiteralPath $target) {
    Remove-Item -LiteralPath $target -Recurse -Force
    Write-Host ("Removed " + $target) -ForegroundColor Green
  }
}

if ($RemoveNode -and (Get-Command winget -ErrorAction SilentlyContinue)) {
  & winget uninstall OpenJS.NodeJS.LTS --silent
}

Write-Host ''
Write-Host 'Cleanup done. Now delete the extracted project folder to finish uninstalling.' -ForegroundColor Yellow
