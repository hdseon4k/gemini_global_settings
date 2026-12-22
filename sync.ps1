$ErrorActionPreference = 'Stop'

$WorkspaceRoot = $PSScriptRoot
$SourceConfig  = Join-Path $WorkspaceRoot 'config'
$GeminiRoot    = Join-Path $HOME '.gemini'
$TargetConfig  = Join-Path $GeminiRoot 'config'
$LegacyGemini  = Join-Path $GeminiRoot 'GEMINI.md'

$ManagedRelPaths = @(
    'AGENTS.md',
    'hooks.json',
    'hooks\block-browser.ps1',
    'hooks\guard-workspace.ps1',
    'hooks\model-router.ps1',
    'skills\pdca-routing\SKILL.md',
    'skills\project-registration\SKILL.md',
    'skills\session-archiving\SKILL.md',
    'skills\workspace-governance\SKILL.md'
)

# 1. Backup existing global files before sync
$BackupDir = Join-Path $GeminiRoot ("backups\prompt_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null

if (Test-Path -LiteralPath $LegacyGemini) {
    Copy-Item -LiteralPath $LegacyGemini -Destination (Join-Path $BackupDir 'GEMINI.md') -Force
    Remove-Item -LiteralPath $LegacyGemini -Force
}

foreach ($rel in $ManagedRelPaths) {
    $dst = Join-Path $TargetConfig $rel
    if (Test-Path -LiteralPath $dst) {
        $bkpPath = Join-Path $BackupDir ("config\" + $rel)
        $bkpParent = Split-Path -Parent $bkpPath
        if (-not (Test-Path -LiteralPath $bkpParent)) {
            New-Item -ItemType Directory -Path $bkpParent -Force | Out-Null
        }
        Copy-Item -LiteralPath $dst -Destination $bkpPath -Force
    }
}

# 2. Deploy workspace SSOT files to ~/.gemini/config/
foreach ($rel in $ManagedRelPaths) {
    $src = Join-Path $SourceConfig $rel
    $dst = Join-Path $TargetConfig $rel
    $dstParent = Split-Path -Parent $dst
    if (-not (Test-Path -LiteralPath $dstParent)) {
        New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
    }
    Copy-Item -LiteralPath $src -Destination $dst -Force
}

# 3. Verify SHA-256 parity
$mismatches = @()
foreach ($rel in $ManagedRelPaths) {
    $srcHash = (Get-FileHash -LiteralPath (Join-Path $SourceConfig $rel) -Algorithm SHA256).Hash
    $dstHash = (Get-FileHash -LiteralPath (Join-Path $TargetConfig $rel) -Algorithm SHA256).Hash
    if ($srcHash -ne $dstHash) {
        $mismatches += $rel
    }
}

if ((Test-Path -LiteralPath $LegacyGemini) -or ($mismatches.Count -gt 0)) {
    Write-Error ("Sync verification failed. Mismatches: " + ($mismatches -join ', '))
    exit 1
}

Write-Output ("SYNC_OK: " + $ManagedRelPaths.Count + " files synced to " + $TargetConfig + " (backup: " + $BackupDir + ")")
