# Tarot ClawBot - one-command Windows setup.
# ASCII only for Windows PowerShell 5.1 compatibility.

[CmdletBinding()]
param(
  [switch]$TemplateOnly,
  [switch]$SkipNodeInstall,
  [switch]$SkipOpenClawInstall,
  [switch]$NonInteractive
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$OpenClawStateDir = Join-Path $env:USERPROFILE '.openclaw'
$Workspace = Join-Path $OpenClawStateDir 'workspace-tarot'
$EnvFile = Join-Path $Root '.env'
$SetupMarker = Join-Path $OpenClawStateDir 'tarot-clawbot-setup.json'

function Step([string]$n, [string]$msg) {
  Write-Host ''
  Write-Host ("[{0}] {1}" -f $n, $msg) -ForegroundColor Cyan
}

function Ask([string]$prompt, [string]$default) {
  if ($NonInteractive) { return $default }
  if ($default) {
    $answer = Read-Host ("{0} (default: {1})" -f $prompt, $default)
    if ([string]::IsNullOrWhiteSpace($answer)) { return $default }
    return $answer
  }
  return (Read-Host $prompt)
}

function Run-OpenClaw([string[]]$OpenClawArgs) {
  $oc = Get-Command openclaw -ErrorAction SilentlyContinue
  if (-not $oc) { throw 'openclaw CLI is not available on PATH.' }
  $prevPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  & $oc.Source @OpenClawArgs 2>&1 | Out-Null
  $ocExit = $LASTEXITCODE
  $ErrorActionPreference = $prevPreference
  if ($ocExit -ne 0) {
    throw ("openclaw command failed: openclaw " + ($OpenClawArgs -join ' '))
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
    & winget install OpenJS.NodeJS.LTS --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw 'Node.js installation failed.' }
    Write-Host '  Node installed. Close and reopen this PowerShell window, then rerun this script.' -ForegroundColor Yellow
    exit 0
  }
  throw 'Node.js is required.'
}
Write-Host ("  node " + (& node --version))

# 2. OpenClaw
Step '2' 'Checking OpenClaw'
$openclawExistedBefore = $null -ne (Get-Command openclaw -ErrorAction SilentlyContinue)
$openclawInstalledBySetup = $false
if (-not $openclawExistedBefore) {
  if ($SkipOpenClawInstall) {
    throw 'openclaw CLI is missing. Install it with: npm install -g openclaw'
  }
  $installOc = Ask 'openclaw CLI is missing. Install it globally with npm?' 'y'
  if ($installOc -match '^(y|yes)$') {
    & npm install -g openclaw
    if ($LASTEXITCODE -ne 0) { throw 'openclaw installation failed.' }
    $openclawInstalledBySetup = $true
  } else {
    throw 'openclaw CLI is required.'
  }
}
$prevPreference = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$ocVersion = (& openclaw --version 2>&1 | Out-String).Trim()
$ErrorActionPreference = $prevPreference
if (-not $ocVersion) { throw 'openclaw CLI is installed but did not return a version.' }
Write-Host ("  " + $ocVersion)

# 3. State directory + hooks config
Step '3' 'Initializing OpenClaw state'
$stateExistedBefore = Test-Path -LiteralPath $OpenClawStateDir
New-Item -ItemType Directory -Path $OpenClawStateDir -Force | Out-Null
$env:OPENCLAW_STATE_DIR = $OpenClawStateDir
if ($stateExistedBefore) {
  Write-Host '  OpenClaw state already exists; hooks settings were left unchanged to avoid modifying existing agents.' -ForegroundColor Yellow
} else {
  Run-OpenClaw @('config','set','hooks.enabled','true')
  $bytes = New-Object byte[] 32
  [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  $hookToken = -join ($bytes | ForEach-Object { $_.ToString('x2') })
  Run-OpenClaw @('config','set','hooks.token',$hookToken)
  $hooksPatchPath = Join-Path $env:TEMP 'tarot-hooks-allowed-agent-ids.json'
  '{"hooks":{"allowedAgentIds":["tarot"]}}' | Set-Content -LiteralPath $hooksPatchPath -Encoding utf8
  Run-OpenClaw @('config','patch','--file',$hooksPatchPath)
  Run-OpenClaw @('config','set','hooks.allowRequestSessionKey','false')
  Write-Host '  Hooks token generated locally and stored in OpenClaw config (not printed).' -ForegroundColor Green
}

# 4. Tarot agent + skills
Step '4' 'Creating tarot agent and installing skills'
$prevPreference = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$agentOutput = & openclaw agents add tarot --workspace $Workspace 2>&1
$agentExit = $LASTEXITCODE
$ErrorActionPreference = $prevPreference
if ($agentExit -ne 0) {
  $agentText = ($agentOutput | Out-String)
  if ($agentText -notmatch 'already exists|already added|already registered') {
    throw ("Could not create the tarot agent. " + $agentText)
  }
}
# Bind every WeChat account this installation logs into. In OpenClaw 2026.9.x,
# a channel-only binding without accountId falls back to the default main agent.
Run-OpenClaw @('agents','bind','--agent','tarot','--bind','openclaw-weixin:*')
$soulSource = Join-Path $Root 'skills\tarot-divination\SOUL.md'
if (Test-Path -LiteralPath $soulSource) {
  Copy-Item -LiteralPath $soulSource -Destination (Join-Path $Workspace 'SOUL.md') -Force
}
$identitySource = Join-Path $Root 'agent\IDENTITY.md'
if (Test-Path -LiteralPath $identitySource) {
  Copy-Item -LiteralPath $identitySource -Destination (Join-Path $Workspace 'IDENTITY.md') -Force
  Run-OpenClaw @('agents','set-identity','--agent','tarot','--from-identity')
}
$skillMain = Join-Path $Root 'skills\tarot-divination'
$skillMethod = Join-Path $Root 'skills\tarot-reading'
Run-OpenClaw @('skills','install',$skillMain,'--agent','tarot','--as','tarot-divination','--force')
Run-OpenClaw @('skills','install',$skillMethod,'--agent','tarot','--as','tarot-reading','--force')
Run-OpenClaw @('skills','install',(Join-Path $Root 'skills\tarot-card-meanings'),'--agent','tarot','--as','tarot-card-meanings','--force')
Run-OpenClaw @('skills','install',(Join-Path $Root 'skills\tarot-spread-selection'),'--agent','tarot','--as','tarot-spread-selection','--force')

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
  'OPENCLAW_STATE_DIR=' + $OpenClawStateDir,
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

if ($mode -eq 'llm') {
  Write-Host '  Configuring the OpenClaw model provider for the tarot agent ...' -ForegroundColor Cyan
  $baseUri = [System.Uri]$base
  $providerId = 'custom'
  if ($baseUri.Host -match '(^|\.)openai\.com$') { $providerId = 'openai' }
  elseif ($baseUri.Host -match 'deepseek') { $providerId = 'deepseek' }
  $providers = @{}
  $providers[$providerId] = @{
    baseUrl = $base
    apiKey  = $key
    api     = 'openai-completions'
    models  = @(@{ id = $model; name = $model })
  }
  $providerPatch = @{ models = @{ providers = $providers } } | ConvertTo-Json -Depth 8
  $patchFile = Join-Path $env:TEMP 'tarot-openclaw-provider.json'
  [System.IO.File]::WriteAllText($patchFile, $providerPatch, [System.Text.UTF8Encoding]::new($false))
  try {
    Run-OpenClaw @('config','patch','--file',$patchFile)
    Run-OpenClaw @('models','set', ($providerId + '/' + $model))
  } finally {
    Remove-Item -LiteralPath $patchFile -Force -ErrorAction SilentlyContinue
  }
  Write-Host ("  OpenClaw model provider ready: {0}/{1}" -f $providerId, $model) -ForegroundColor Green
}

# Record what setup owns so uninstall.ps1 can clean up safely.
$marker = [ordered]@{
  installedBy = 'setup.ps1'
  stateDir = $OpenClawStateDir
  workspace = $Workspace
  stateExistedBefore = $stateExistedBefore
  openclawInstalledBySetup = $openclawInstalledBySetup
}
$markerJson = ConvertTo-Json -InputObject $marker
[System.IO.File]::WriteAllText($SetupMarker, $markerJson, [System.Text.UTF8Encoding]::new($false))

# 6. Start local demo
Step '6' 'Starting local demo'
Write-Host '  Open http://127.0.0.1:8787/ to try the full draw flow (mock gateway).' -ForegroundColor Green
Write-Host '  For real WeChat: install the Tencent openclaw-weixin plugin, then start the Gateway.' -ForegroundColor DarkGray
Set-Location $Root
& node .\src\server.mjs
