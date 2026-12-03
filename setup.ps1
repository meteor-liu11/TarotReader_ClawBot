# Tarot ClawBot - one-command Windows setup.
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param(
  [switch]$TemplateOnly,
  [switch]$SkipNodeInstall,
  [switch]$SkipOpenClawInstall
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$OpenClawHome = Join-Path $env:USERPROFILE '.openclaw'
$Workspace = Join-Path $OpenClawHome 'workspace-tarot'
$EnvFile = Join-Path $Root '.env'

function Step([string]$n, [string]$msg) {
  Write-Host ''
  Write-Host ("[{0}] {1}" -f $n, $msg) -ForegroundColor Cyan
}

function Ask([string]$prompt, [string]$default) {
  if ($default) {
    $answer = Read-Host ("{0} (default: {1})" -f $prompt, $default)
    if ([string]::IsNullOrWhiteSpace($answer)) { return $default }
    return $answer
  }
  return (Read-Host $prompt)
}

function Run([string]$exe, [string[]]$args) {
  & $exe @args
  if ($LASTEXITCODE -ne 0) {
    Write-Host ("  WARNING: command failed ({0} {1})" -f $exe, ($args -join ' ')) -ForegroundColor Yellow
  }
}

Write-Host 'Tarot ClawBot setup' -ForegroundColor Green
Write-Host 'This script installs prerequisites, configures your model API, installs the tarot skills, and starts a local demo.'
Write-Host 'ASCII only; see SETUP.md for a Chinese walkthrough.'

# 1. Node.js
Step '1' 'Checking Node.js'
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  if ($SkipNodeInstall) {
    throw 'Node.js is missing. Install Node 22+ and rerun, or drop -SkipNodeInstall to install it via winget.'
  }
  $installNode = Ask 'Node.js is missing. Install Node.js LTS via winget now?' 'y'
  if ($installNode -match '^(y|yes)$') {
    winget install OpenJS.NodeJS.LTS --silent --accept-package-agreements --accept-source-agreements
    Write-Host '  Node installed. Close and reopen this PowerShell window, then rerun this script.' -ForegroundColor Yellow
    exit 0
  }
  throw 'Node.js is required.'
}
Write-Host ("  node " + (& node --version))

# 2. OpenClaw
Step '2' 'Checking OpenClaw'
if (-not (Get-Command openclaw -ErrorAction SilentlyContinue)) {
  if ($SkipOpenClawInstall) {
    throw 'openclaw CLI is missing. Install it with: npm install -g openclaw'
  }
  $installOc = Ask 'openclaw CLI is missing. Install it globally with npm?' 'y'
  if ($installOc -match '^(y|yes)$') {
    npm install -g openclaw
  } else {
    throw 'openclaw CLI is required.'
  }
}
Write-Host ("  " + (& openclaw --version 2>&1 | Out-String).Trim())

# 3. State directory + hooks config
Step '3' 'Initializing OpenClaw state'
New-Item -ItemType Directory -Path $OpenClawHome -Force | Out-Null
$env:OPENCLAW_HOME = $OpenClawHome
Run openclaw @('config','set','hooks.enabled','true')
$bytes = New-Object byte[] 32
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$hookToken = -join ($bytes | ForEach-Object { $_.ToString('x2') })
Run openclaw @('config','set','hooks.token',$hookToken)
Run openclaw @('config','set','hooks.allowedAgentIds','["tarot"]')
Run openclaw @('config','set','hooks.allowRequestSessionKey','false')
Write-Host '  Hooks token generated locally and stored in OpenClaw config (not printed).' -ForegroundColor Green

# 4. Tarot agent + skills
Step '4' 'Creating tarot agent and installing skills'
Run openclaw @('agents','add','tarot','--workspace',$Workspace)
$skillMain = Join-Path $Root 'skills\tarot-divination'
$skillMethod = Join-Path $Root 'skills\longnv-style-tarot'
Run openclaw @('skills','install',$skillMain,'--agent','tarot','--as','tarot-divination','--force')
Run openclaw @('skills','install',$skillMethod,'--agent','tarot','--as','longnv-style-tarot','--force')

# 5. Model API for readings
Step '5' 'Configuring the reading model'
if ($TemplateOnly) {
  $mode = 'template'
  $key = ''
  $base = 'https://api.openai.com/v1'
  $model = 'gpt-4o-mini'
  Write-Host '  Using built-in template readings (offline).' -ForegroundColor Yellow
} else {
  $key = Ask 'OpenAI-compatible API key (paste, it will be stored only in .env)' ''
  if ([string]::IsNullOrWhiteSpace($key)) {
    $mode = 'template'
    Write-Host '  No key provided; falling back to template readings.' -ForegroundColor Yellow
  } else {
    $mode = 'llm'
    $base = Ask 'API base URL' 'https://api.openai.com/v1'
    $model = Ask 'Model name' 'gpt-4o-mini'
  }
}
$envText = @(
  'PORT=8787',
  'HOST=127.0.0.1',
  'PUBLIC_BASE_URL=http://127.0.0.1:8787',
  'GATEWAY_MODE=mock',
  ('READING_MODE=' + $mode),
  ('OPENAI_API_KEY=' + $key),
  ('OPENAI_BASE_URL=' + $base),
  ('OPENAI_MODEL=' + $model),
  'AGENT_ID=tarot',
  'CHANNEL=openclaw-weixin',
  ''
) -join "`n"
[System.IO.File]::WriteAllText($EnvFile, $envText, [System.Text.UTF8Encoding]::new($false))
Write-Host '  Wrote .env (gitignored).' -ForegroundColor Green

# 6. Start local demo
Step '6' 'Starting local demo'
Write-Host '  Open http://127.0.0.1:8787/ to try the full draw flow (mock gateway).' -ForegroundColor Green
Write-Host '  For real WeChat: install the Tencent openclaw-weixin plugin, configure the tarot chat model, then start the Gateway.' -ForegroundColor DarkGray
Set-Location $Root
& node .\src\server.mjs
