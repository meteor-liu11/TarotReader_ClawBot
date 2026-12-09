# Resolve Node.js and OpenClaw without hardcoded machine paths.
# ASCII only for Windows PowerShell 5.1 compatibility.

function Find-FirstExistingPath {
  param([string[]]$Candidates)
  foreach ($candidate in $Candidates) {
    if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
  }
  return $null
}

function Resolve-TarotRuntime {
  param([string]$DemoRoot)

  $stateDir = $null
  if ($env:TAROT_OPENCLAW_STATE_DIR) { $stateDir = $env:TAROT_OPENCLAW_STATE_DIR }
  elseif ($env:OPENCLAW_STATE_DIR) { $stateDir = $env:OPENCLAW_STATE_DIR }
  elseif ($DemoRoot) {
    $envFile = Join-Path $DemoRoot '.env'
    if (Test-Path -LiteralPath $envFile) {
      $line = Select-String -LiteralPath $envFile -Pattern '^\s*OPENCLAW_STATE_DIR\s*=\s*(.+?)\s*$' -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($line) { $stateDir = $line.Matches[0].Groups[1].Value }
    }
  }
  if (-not $stateDir) { $stateDir = Join-Path $env:USERPROFILE '.openclaw' }

  $nodePath = $null
  if ($env:TAROT_NODE_PATH -and (Test-Path -LiteralPath $env:TAROT_NODE_PATH)) {
    $nodePath = $env:TAROT_NODE_PATH
  }
  if (-not $nodePath) {
    $nodeCmd = Get-Command node -ErrorAction SilentlyContinue
    if ($nodeCmd) { $nodePath = $nodeCmd.Source }
  }
  if (-not $nodePath) {
    $candidates = @()
    if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'nodejs\node.exe') }
    if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'nodejs\node.exe') }
    if ($env:LOCALAPPDATA) { $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe') }
    $nodePath = Find-FirstExistingPath -Candidates $candidates
  }
  if (-not $nodePath) {
    throw 'Node.js was not found. Install Node 22+ and add it to PATH, or set TAROT_NODE_PATH.'
  }

  $ocCommand = $null
  if ($env:TAROT_OPENCLAW_CMD -and (Test-Path -LiteralPath $env:TAROT_OPENCLAW_CMD)) {
    $ocCommand = $env:TAROT_OPENCLAW_CMD
  }
  if (-not $ocCommand) {
    $ocCmd = Get-Command openclaw -ErrorAction SilentlyContinue
    if ($ocCmd) { $ocCommand = $ocCmd.Source }
  }
  if (-not $ocCommand) {
    throw 'openclaw CLI was not found. Run "npm install -g openclaw" or set TAROT_OPENCLAW_CMD.'
  }

  return [pscustomobject]@{
    NodePath           = $nodePath
    OpenClawCommand    = $ocCommand
    OpenClawStateDir   = $stateDir
    OpenClawConfigPath = (Join-Path $stateDir 'openclaw.json')
  }
}
