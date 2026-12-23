[CmdletBinding()]
param(
    [string]$OutDir = '',
    [string]$Version = '',
    [switch]$Strict,
    [switch]$KeepStaging
)

$ErrorActionPreference = 'Stop'

$RepoRoot = $PSScriptRoot
$SourceConfig = Join-Path $RepoRoot 'config'
$SyncScript = Join-Path $RepoRoot 'sync.ps1'
$OverridesPath = Join-Path $RepoRoot 'portable-overrides.json'

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $RepoRoot 'dist'
}
if ([string]::IsNullOrWhiteSpace($Version)) {
    $Version = Get-Date -Format 'yyyyMMdd_HHmmss'
}

# Portable distribution ships 8 files (excludes guard-workspace.ps1 & 7-folder workspace rules)
$PortableRelPaths = @(
    'AGENTS.md',
    'hooks.json',
    'hooks\block-browser.ps1',
    'hooks\model-router.ps1',
    'skills\pdca-routing\SKILL.md',
    'skills\project-registration\SKILL.md',
    'skills\session-archiving\SKILL.md',
    'skills\workspace-governance\SKILL.md'
)

function Write-Utf8NoBom([string]$Path, [string]$Content) {
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $enc)
}

function Write-AsciiCrLf([string]$Path, [string]$Content) {
    $normalized = $Content -replace "`r?`n", "`r`n"
    [System.IO.File]::WriteAllText($Path, $normalized, [System.Text.Encoding]::ASCII)
}

# 1. Pre-flight validation of SSOT files
if (-not (Test-Path -LiteralPath $SyncScript)) {
    throw "Missing sync script: $SyncScript"
}
if (-not (Test-Path -LiteralPath $OverridesPath)) {
    throw "Missing portable overrides file: $OverridesPath"
}

$Overrides = Get-Content -LiteralPath $OverridesPath -Raw -Encoding UTF8 | ConvertFrom-Json

foreach ($rel in $PortableRelPaths) {
    $full = Join-Path $SourceConfig $rel
    if (-not (Test-Path -LiteralPath $full)) {
        throw "Missing managed SSOT file: $full"
    }
}

$hooksJsonPath = Join-Path $SourceConfig 'hooks.json'
try {
    [void](Get-Content -LiteralPath $hooksJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json)
}
catch {
    throw "Invalid JSON in config\hooks.json: $($_.Exception.Message)"
}

# PowerShell AST syntax check (non-blocking warning unless -Strict)
$psCheckTargets = @(
    @{ Label = 'sync.ps1'; Path = $SyncScript },
    @{ Label = 'config\hooks\block-browser.ps1'; Path = (Join-Path $SourceConfig 'hooks\block-browser.ps1') },
    @{ Label = 'config\hooks\model-router.ps1'; Path = (Join-Path $SourceConfig 'hooks\model-router.ps1') }
)

$syntaxWarnings = @()
foreach ($target in $psCheckTargets) {
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($target.Path, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors -and $parseErrors.Count -gt 0) {
        $msg = "$($target.Label): $($parseErrors.Count) PS 5.1 parse error(s) (first: $($parseErrors[0].Message))"
        $syntaxWarnings += $msg
        Write-Warning $msg
    }
}

if ($Strict -and $syntaxWarnings.Count -gt 0) {
    throw "Strict validation failed due to PowerShell syntax errors."
}

# 2. Prepare staging directory
$BundleName = "gemini-global-prompts_$Version"
$StagingRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ggp-stage-" + [Guid]::NewGuid().ToString('N'))
$BundleDir = Join-Path $StagingRoot $BundleName
New-Item -ItemType Directory -Path $BundleDir -Force | Out-Null

try {
    # Copy portable config files (8 files, no guard-workspace.ps1)
    foreach ($rel in $PortableRelPaths) {
        $src = Join-Path $SourceConfig $rel
        $dst = Join-Path $BundleDir ("config\" + $rel)
        $dstParent = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $dstParent)) {
            New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
        }
        Copy-Item -LiteralPath $src -Destination $dst -Force
    }

    # Apply portable profile transforms to staged copies (repo config/ stays untouched)
    $stagedAgents = Join-Path $BundleDir 'config\AGENTS.md'
    $agentsText = [System.IO.File]::ReadAllText($stagedAgents, [System.Text.Encoding]::UTF8)
    if (-not $agentsText.Contains($Overrides.agentsPointerLineOld)) {
        throw "Portable override mismatch in config\AGENTS.md: target line not found."
    }
    $agentsText = $agentsText.Replace($Overrides.agentsPointerLineOld, $Overrides.agentsPointerLineNew)
    Write-Utf8NoBom $stagedAgents $agentsText

    $stagedPdca = Join-Path $BundleDir 'config\skills\pdca-routing\SKILL.md'
    $pdcaText = [System.IO.File]::ReadAllText($stagedPdca, [System.Text.Encoding]::UTF8)
    if (-not $pdcaText.Contains($Overrides.pdcaSavePathOld)) {
        throw "Portable override mismatch in config\skills\pdca-routing\SKILL.md: target phrase not found."
    }
    $pdcaText = $pdcaText.Replace($Overrides.pdcaSavePathOld, $Overrides.pdcaSavePathNew)
    Write-Utf8NoBom $stagedPdca $pdcaText

    Write-Utf8NoBom (Join-Path $BundleDir 'config\skills\project-registration\SKILL.md') $Overrides.projectRegistrationSkill
    Write-Utf8NoBom (Join-Path $BundleDir 'config\skills\workspace-governance\SKILL.md') $Overrides.workspaceGovernanceSkill

    $stagedHooksJson = Join-Path $BundleDir 'config\hooks.json'
    $hooksObj = Get-Content -LiteralPath $stagedHooksJson -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -ne $hooksObj.PSObject.Properties['guard-workspace-root']) {
        $hooksObj.PSObject.Properties.Remove('guard-workspace-root')
    }
    Write-Utf8NoBom $stagedHooksJson (($hooksObj | ConvertTo-Json -Depth 10) + "`n")

    # Sanity-check staged config has no leftover fixed-workspace rules
    $forbidden = @('guard-workspace', 'C:\Workspace')
    foreach ($rel in @('AGENTS.md', 'hooks.json', 'skills\pdca-routing\SKILL.md', 'skills\project-registration\SKILL.md', 'skills\workspace-governance\SKILL.md')) {
        $txt = [System.IO.File]::ReadAllText((Join-Path $BundleDir ("config\" + $rel)), [System.Text.Encoding]::UTF8)
        foreach ($term in $forbidden) {
            if ($txt.IndexOf($term, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
                throw "Forbidden workspace-specific reference '$term' remained in staged config\$rel"
            }
        }
    }

    # Copy & adjust sync.ps1 to match the 8 portable files
    $syncText = [System.IO.File]::ReadAllText($SyncScript, [System.Text.Encoding]::UTF8)
    $guardEntryRegex = "(?m)^\s*'hooks\\guard-workspace\.ps1',\r?\n"
    if ($syncText -notmatch $guardEntryRegex) {
        throw "Portable override mismatch in sync.ps1: guard-workspace.ps1 entry not found."
    }
    $syncText = [regex]::Replace($syncText, $guardEntryRegex, '')
    Write-Utf8NoBom (Join-Path $BundleDir 'sync.ps1') $syncText

    # Copy LICENSE (omit repo-specific README.md; INSTALL.md describes the portable bundle)
    $licensePath = Join-Path $RepoRoot 'LICENSE'
    if (Test-Path -LiteralPath $licensePath) {
        Copy-Item -LiteralPath $licensePath -Destination (Join-Path $BundleDir 'LICENSE') -Force
    }

    # Generate target-PC install.ps1 (pure ASCII for PS 5.1 locale safety)
    $installPs1 = @'
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$SkipVerify,
    [switch]$SkipSmokeTest
)

$ErrorActionPreference = 'Stop'

$BundleRoot = $PSScriptRoot
$ManifestPath = Join-Path $BundleRoot 'SHA256SUMS.txt'
$SyncScript = Join-Path $BundleRoot 'sync.ps1'
$GeminiRoot = Join-Path $HOME '.gemini'
$TargetConfig = Join-Path $GeminiRoot 'config'

function Invoke-HookProbe([string]$ScriptPath, [string]$JsonInput) {
    $prevOutEnc = $OutputEncoding
    $prevConsoleOutEnc = [Console]::OutputEncoding
    $OutputEncoding = New-Object System.Text.UTF8Encoding($false)
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    try {
        $out = $JsonInput | & powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $ScriptPath 2>&1
        $code = $LASTEXITCODE
        $text = (($out | ForEach-Object { [string]$_ }) -join "`n").Trim()
        return [PSCustomObject]@{
            ExitCode = $code
            StdOut   = $text
        }
    }
    finally {
        $OutputEncoding = $prevOutEnc
        [Console]::OutputEncoding = $prevConsoleOutEnc
    }
}

Write-Host "[1/4] Environment check..."
if ($PSVersionTable.PSVersion.Major -lt 5) {
    throw "PowerShell 5.1 or later is required. Current: $($PSVersionTable.PSVersion)"
}
Write-Host ("  OK: PowerShell " + $PSVersionTable.PSVersion + " | Target: " + $TargetConfig)

if (-not $SkipVerify) {
    Write-Host "[2/4] Verifying bundle SHA256SUMS.txt..."
    if (-not (Test-Path -LiteralPath $ManifestPath)) {
        throw "Missing manifest: $ManifestPath"
    }
    $lines = Get-Content -LiteralPath $ManifestPath -Encoding UTF8 | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    $verified = 0
    foreach ($line in $lines) {
        if ($line -notmatch '^([0-9A-Fa-f]{64})\s+\*?(.+)$') {
            throw "Malformed manifest line: $line"
        }
        $expectedHash = $Matches[1].ToUpperInvariant()
        $relPosix = $Matches[2].Trim()
        $relWin = $relPosix -replace '/', '\'
        $filePath = Join-Path $BundleRoot $relWin
        if (-not (Test-Path -LiteralPath $filePath)) {
            throw "Bundle file missing: $relPosix"
        }
        $actualHash = (Get-FileHash -LiteralPath $filePath -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($actualHash -ne $expectedHash) {
            throw "SHA-256 mismatch for $relPosix (expected $expectedHash, got $actualHash)"
        }
        $verified++
    }
    Write-Host ("  OK: " + $verified + " file(s) verified")
}
else {
    Write-Host "[2/4] Skipping bundle SHA-256 verification (-SkipVerify)"
}

if ($DryRun) {
    Write-Host "[3/4] DryRun mode: no files modified."
    $cfgFiles = Get-ChildItem -LiteralPath (Join-Path $BundleRoot 'config') -Recurse -File
    foreach ($f in $cfgFiles) {
        $rel = $f.FullName.Substring((Join-Path $BundleRoot 'config').Length).TrimStart('\')
        $dst = Join-Path $TargetConfig $rel
        $state = if (Test-Path -LiteralPath $dst) { 'OVERWRITE (backup first)' } else { 'CREATE' }
        Write-Host ("  " + $state + ": " + $dst)
    }
    $legacy = Join-Path $GeminiRoot 'GEMINI.md'
    if (Test-Path -LiteralPath $legacy) {
        Write-Host ("  REMOVE (backup first): " + $legacy)
    }
    Write-Host "[4/4] DRYRUN_OK"
    exit 0
}

Write-Host "[3/4] Deploying via sync.ps1..."
& $SyncScript
if ($LASTEXITCODE -ne 0 -and $null -ne $LASTEXITCODE) {
    throw "sync.ps1 failed with exit code $LASTEXITCODE"
}

if (-not $SkipSmokeTest) {
    Write-Host "[4/4] Running post-install smoke tests..."
    $deployedHooksJson = Join-Path $TargetConfig 'hooks.json'
    [void](Get-Content -LiteralPath $deployedHooksJson -Raw -Encoding UTF8 | ConvertFrom-Json)

    $browserHook = Join-Path $TargetConfig 'hooks\block-browser.ps1'
    $bDeny = Invoke-HookProbe $browserHook '{"toolCall":{"name":"invoke_subagent","args":{"TypeName":"browser"}}}'
    $bAllow = Invoke-HookProbe $browserHook '{"toolCall":{"name":"read_file","args":{"Path":"C:\\Projects\\APP\\README.md"}}}'
    if ($bDeny.ExitCode -ne 0 -or $bDeny.StdOut -notmatch '"decision"\s*:\s*"deny"' -or $bAllow.ExitCode -ne 0 -or $bAllow.StdOut -notmatch '"decision"\s*:\s*"allow"') {
        throw "block-browser.ps1 smoke test failed. Deny=$($bDeny.StdOut) Allow=$($bAllow.StdOut)"
    }

    $routerHook = Join-Path $TargetConfig 'hooks\model-router.ps1'
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($routerHook, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors -and $parseErrors.Count -gt 0) {
        throw ("model-router.ps1 has " + $parseErrors.Count + " PS 5.1 parse error(s).")
    }
    $rUp = Invoke-HookProbe $routerHook '{"invocationNum":0,"initialNumSteps":0,"cwd":"C:\\Projects\\APP","modelName":"Gemini Helium (Low)","lastUserInput":"RCA"}'
    $rFast = Invoke-HookProbe $routerHook '{"invocationNum":1,"initialNumSteps":0,"modelName":"Gemini Carbon (High)","lastUserInput":"RCA"}'
    if ($rUp.ExitCode -ne 0 -or $rUp.StdOut -notmatch 'Carbon \(High\)' -or $rFast.ExitCode -ne 0 -or $rFast.StdOut -notmatch '"injectSteps"\s*:\s*\[\]') {
        throw "model-router.ps1 smoke test failed. Up=$($rUp.StdOut) Fast=$($rFast.StdOut)"
    }
    Write-Host "  OK: hooks.json valid, block-browser & model-router smoke tests passed."
}
else {
    Write-Host "[4/4] Skipping smoke tests (-SkipSmokeTest)"
}

Write-Host "INSTALL_OK"
'@
    Write-AsciiCrLf (Join-Path $BundleDir 'install.ps1') $installPs1

    # Generate double-click install.bat launcher (pure ASCII + CRLF)
    $installBat = @'
@echo off
setlocal
cd /d "%~dp0"
echo === Gemini Global Prompts Installer ===
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
set "EXITCODE=%ERRORLEVEL%"
echo.
if "%EXITCODE%"=="0" (
    echo [DONE] Deployment completed.
) else (
    echo [ERROR] Deployment failed with exit code %EXITCODE%.
)
pause
exit /b %EXITCODE%
'@
    Write-AsciiCrLf (Join-Path $BundleDir 'install.bat') $installBat

    # Generate Korean deployment guide INSTALL.md
    $gitCommit = ''
    try {
        $gitCommit = (git -C $RepoRoot rev-parse --short HEAD 2>$null)
    }
    catch { }
    if ([string]::IsNullOrWhiteSpace($gitCommit)) { $gitCommit = 'unknown' }

    $installMd = $Overrides.installMdTemplate.Replace('__VERSION__', $Version).Replace('__COMMIT__', $gitCommit)
    Write-Utf8NoBom (Join-Path $BundleDir 'INSTALL.md') $installMd

    # 3. Generate SHA256SUMS.txt for all payload files inside bundle
    $payloadFiles = Get-ChildItem -LiteralPath $BundleDir -Recurse -File | Sort-Object FullName
    $hashLines = @()
    foreach ($f in $payloadFiles) {
        $rel = $f.FullName.Substring($BundleDir.Length).TrimStart('\') -replace '\\', '/'
        $hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        $hashLines += "$hash  $rel"
    }
    Write-Utf8NoBom (Join-Path $BundleDir 'SHA256SUMS.txt') (($hashLines -join "`n") + "`n")

    # 4. Create ZIP archive and sidecar .sha256
    if (-not (Test-Path -LiteralPath $OutDir)) {
        New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
    }
    $OutDirResolved = (Resolve-Path -LiteralPath $OutDir).Path
    $ZipPath = Join-Path $OutDirResolved "$BundleName.zip"
    if (Test-Path -LiteralPath $ZipPath) {
        throw "Output archive already exists: $ZipPath (specify a different -Version)"
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory($StagingRoot, $ZipPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)

    $ZipHash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $ZipShaPath = "$ZipPath.sha256"
    Write-Utf8NoBom $ZipShaPath ("$ZipHash  " + (Split-Path -Leaf $ZipPath) + "`n")

    Write-Output ("PACKAGE_OK: " + $ZipPath)
    Write-Output ("SHA256_OK: " + $ZipShaPath + " (" + $ZipHash + ")")
    Write-Output ("FILES_INCLUDED: " + ($payloadFiles.Count + 1))
    if ($syntaxWarnings.Count -gt 0) {
        Write-Output ("WARNINGS: " + $syntaxWarnings.Count + " (see warning output above)")
    }
}
finally {
    if (-not $KeepStaging -and (Test-Path -LiteralPath $StagingRoot)) {
        [System.IO.Directory]::Delete($StagingRoot, $true)
    }
    elseif ($KeepStaging) {
        Write-Output ("STAGING_KEPT: " + $BundleDir)
    }
}
