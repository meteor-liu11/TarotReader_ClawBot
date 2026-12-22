# Rebuild the two public download packages from tracked skill sources.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Path $dist -Force | Out-Null
function Build-Package([string]$Name, [string[]]$Skills, [switch]$Plugin) {
  $target = Join-Path $dist $Name
  $temporary = $target + '.new'
  if (Test-Path -LiteralPath $temporary) { throw "Unfinished build exists: $temporary" }
  $zip = [IO.Compression.ZipFile]::Open($temporary, [IO.Compression.ZipArchiveMode]::Create)
  try {
    $files = @()
    foreach ($skill in $Skills) {
      $skillRoot = Join-Path $root ('skills/' + $skill)
      if (-not (Test-Path -LiteralPath (Join-Path $skillRoot 'SKILL.md'))) { throw "Missing skill: $skill" }
      $files += Get-ChildItem -LiteralPath $skillRoot -Recurse -File | Where-Object {
        $_.Extension -in @('.md', '.sh', '.yaml') -and $_.Name -ne 'cards.md' -and
        $_.FullName -notmatch '[\\/]\.openclaw[\\/]'
      }
    }
    if ($Plugin) {
      $files += Get-Item -LiteralPath (Join-Path $root 'plugin.json')
    } else {
      $files += Get-Item -LiteralPath (Join-Path $root 'skills/README.md')
      $files += Get-Item -LiteralPath (Join-Path $root 'docs/SKILL-SYNC.md')
    }
    foreach ($file in ($files | Sort-Object FullName -Unique)) {
      $entry = $file.FullName.Substring($root.Length + 1).Replace('\', '/')
      if ($Plugin -and $entry.StartsWith('skills/')) {
        $entry = $entry.Substring('skills/'.Length)
      }
      [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $entry, [IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
  } finally { $zip.Dispose() }
  Move-Item -LiteralPath $temporary -Destination $target -Force
  $check = [IO.Compression.ZipFile]::OpenRead($target)
  try {
    $skillPrefix = if ($Plugin) { '' } else { 'skills/' }
    $cardsPattern = '^' + [regex]::Escape($skillPrefix) + 'tarot-card-meanings/references/cards/[^/]+\.md$'
    $cards = @($check.Entries | Where-Object { $_.FullName -match $cardsPattern })
    if ($cards.Count -ne 78) { throw "Expected 78 cards in $Name; found $($cards.Count)" }
    if (-not $check.GetEntry($skillPrefix + 'tarot-reading/references/reading-contract.md')) { throw "Missing contract: $Name" }
    if ($Plugin -and -not $check.GetEntry('plugin.json')) { throw "Missing plugin.json: $Name" }
    if ($Plugin -and -not $check.GetEntry('tarot-agent/SKILL.md')) { throw "Missing root skill: $Name" }
  } finally { $check.Dispose() }
  Write-Host "$Name : 78 card references + shared reading contract"
}
Build-Package 'TarotReader-skills-only.zip' @('tarot-divination', 'tarot-reading', 'tarot-card-meanings', 'tarot-agent')
Build-Package 'TarotReader-Doubao-agent.zip' @('tarot-agent', 'tarot-reading', 'tarot-card-meanings') -Plugin
