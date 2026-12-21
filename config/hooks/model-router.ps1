$ErrorActionPreference = 'Stop'
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Advisory-Only by default; set $true to terminate obvious cold-start overspec (Carbon on Lookup)
$EnableHardBlock = $false

function Emit-Empty {
    Write-Output '{"injectSteps":[],"terminationBehavior":""}'
    exit 0
}

function Format-Title([string]$val) {
    if ([string]::IsNullOrEmpty($val)) { return '' }
    return $val.Substring(0, 1).ToUpper() + $val.Substring(1).ToLower()
}

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        Emit-Empty
    }

    $payload = $raw | ConvertFrom-Json
    if ($null -eq $payload) {
        Emit-Empty
    }

    # 1. Fast Path: run only on invocationNum == 0
    $invNum = -1
    if ($null -ne $payload.PSObject.Properties['invocationNum'] -and $null -ne $payload.invocationNum) {
        $invNum = [int]$payload.invocationNum
    }
    if ($invNum -ne 0) {
        Emit-Empty
    }

    $initSteps = 0
    if ($null -ne $payload.PSObject.Properties['initialNumSteps'] -and $null -ne $payload.initialNumSteps) {
        $initSteps = [int]$payload.initialNumSteps
    }

    $cwd = ''
    if ($null -ne $payload.PSObject.Properties['cwd'] -and $null -ne $payload.cwd) {
        $cwd = [string]$payload.cwd
    }

    $lastUserInput = ''
    foreach ($key in @('lastUserInput', 'userInput', 'prompt')) {
        if ($null -ne $payload.PSObject.Properties[$key] -and -not [string]::IsNullOrWhiteSpace([string]$payload.$key)) {
            $lastUserInput = [string]$payload.$key
            break
        }
    }

    $transcriptPath = ''
    if ($null -ne $payload.PSObject.Properties['transcriptPath'] -and $null -ne $payload.transcriptPath) {
        $transcriptPath = [string]$payload.transcriptPath
    }

    # 2. Extract transcript tail metrics (latest model, cache_read_tokens, consecutive failures)
    $transcriptModel = ''
    $cacheReadTokens = 0
    $consecutiveFailures = 0

    if (-not [string]::IsNullOrWhiteSpace($transcriptPath) -and (Test-Path -LiteralPath $transcriptPath)) {
        $tailLines = Get-Content -LiteralPath $transcriptPath -Tail 15 -Encoding UTF8 -ErrorAction SilentlyContinue
        foreach ($line in $tailLines) {
            if ([string]::IsNullOrWhiteSpace($line)) { continue }

            $mModel = [regex]::Matches($line, '"model"\s*:\s*"([^"]+)"')
            if ($mModel.Count -gt 0) {
                $transcriptModel = $mModel[$mModel.Count - 1].Groups[1].Value
            }

            $mCache = [regex]::Matches($line, '"cache_read_tokens"\s*:\s*(\d+)')
            if ($mCache.Count -gt 0) {
                $cacheReadTokens = [int64]$mCache[$mCache.Count - 1].Groups[1].Value
            }

            $mExit = [regex]::Matches($line, '"exit_code"\s*:\s*(-?\d+)')
            foreach ($em in $mExit) {
                $code = [int]$em.Groups[1].Value
                if ($code -ne 0) {
                    $consecutiveFailures++
                }
                else {
                    $consecutiveFailures = 0
                }
            }
        }
    }

    # 3. Parse current model tier & thinking effort
    $curModelRaw = ''
    if ($null -ne $payload.PSObject.Properties['modelName'] -and $null -ne $payload.modelName) {
        $curModelRaw = [string]$payload.modelName
    }
    if ([string]::IsNullOrWhiteSpace($curModelRaw) -or $curModelRaw -ieq 'auto' -or ($curModelRaw -notmatch '(?i)(low|medium|high)')) {
        if (-not [string]::IsNullOrWhiteSpace($transcriptModel)) {
            $curModelRaw = $transcriptModel
        }
    }

    $curTier = ''
    $curEffort = ''
    if ($curModelRaw -match '(?i)(carbon|neon|helium|hydrogen)') {
        $curTier = $Matches[1].ToLower()
    }
    if ($curModelRaw -match '(?i)(low|medium|high)') {
        $curEffort = $Matches[1].ToLower()
    }
    if ([string]::IsNullOrEmpty($curTier)) {
        Emit-Empty
    }

    # 4. Dynamic Routing Classification
    $recTier = ''
    $recEffort = ''
    $sessionStrategy = '현 세션 유지'
    $reason = ''
    $isActCleanup = $false

    # Rule 1: 2+ consecutive tool failures -> Escalate to Carbon (High)
    if ($consecutiveFailures -ge 2) {
        $recTier = 'carbon'
        $recEffort = 'high'
        $sessionStrategy = '/new 재설계'
        $reason = '2회 연속 실패 감지 — Act [재설계] 전환 권장'
    }
    # Rule 2: @Plan Execution Manifest parsing
    elseif ($lastUserInput -match '(?i)@?([^\s"''`,;]*(?:Plan_[^\s"''`,;]*\.md|PLAN[^\s"''`,;]*\.md))') {
        $matchedRel = ($Matches[1] -replace '^[\\/]+', '').Trim()
        $leafName = Split-Path -Leaf $matchedRel
        $candidates = @()
        if ([System.IO.Path]::IsPathRooted($matchedRel)) {
            $candidates += $matchedRel
        }
        elseif (-not [string]::IsNullOrWhiteSpace($cwd)) {
            $candidates += (Join-Path $cwd $matchedRel)
            $candidates += (Join-Path $cwd (Join-Path '.agents\knowledge' $leafName))
            $candidates += (Join-Path $cwd $leafName)
        }

        $planFile = $null
        foreach ($cand in $candidates) {
            if (-not [string]::IsNullOrWhiteSpace($cand) -and (Test-Path -LiteralPath $cand)) {
                $planFile = $cand
                break
            }
        }

        if ($null -ne $planFile) {
            $headText = (Get-Content -LiteralPath $planFile -TotalCount 25 -Encoding UTF8 -ErrorAction SilentlyContinue) -join "`n"
            if ($headText -match '(?im)(?:\*\*)?Do(?:\s*\([^\)]*\))?(?:\*\*)?\s*:[^\r\n]*?(Carbon|Neon|Helium|Hydrogen)\s*\(\s*(Low|Medium|High)\s*\)') {
                $matchedTier = $Matches[1].ToLower()
                $recTier = if ($matchedTier -eq 'hydrogen') { 'helium' } else { $matchedTier }
                $recEffort = $Matches[2].ToLower()
                $sessionStrategy = if ($initSteps -eq 0) { '현 세션 유지' } else { '/new 구현 권장' }
                $reason = "계획 문서($leafName) Execution Manifest 처방"
            }
            elseif ($headText -match '(?i)Tier\s*([123])') {
                switch ($Matches[1]) {
                    '1' { $recTier = 'helium'; $recEffort = 'medium' }
                    '2' { $recTier = 'neon';   $recEffort = 'medium' }
                    '3' { $recTier = 'neon';   $recEffort = 'high' }
                }
                $sessionStrategy = if ($initSteps -eq 0) { '현 세션 유지' } else { '/new 구현 권장' }
                $reason = "계획 문서($leafName) Tier $($Matches[1]) 처방"
            }
        }
    }

    # Rule 3: Keyword classification (fallback when Rules 1-2 did not match)
    if ([string]::IsNullOrEmpty($recTier) -and -not [string]::IsNullOrWhiteSpace($lastUserInput)) {
        if ($lastUserInput -match '(?i)(아키텍처|동시성|마이그레이션|보안|ADR|트레이드오프|근본\s*원인|RCA|재설계)') {
            $recTier = 'carbon'
            $recEffort = 'high'
            $sessionStrategy = if ($initSteps -eq 0) { '현 세션 전환' } else { '/new 설계 권장' }
            $reason = 'Plan [고난도] 설계·분석'
        }
        elseif ($lastUserInput -match '(?i)(설계|계획(?!대로)|검토|분석|제안|구조)') {
            $recTier = 'neon'
            $recEffort = 'high'
            $sessionStrategy = '현 세션 전환'
            $reason = 'Plan [표준] 설계·분석'
        }
        elseif ($lastUserInput -match '(?i)(구현|작성|수정|패치|리팩토링|테스트|검증|린트|빌드|리뷰|디버깅)') {
            $recTier = 'neon'
            $recEffort = if ($lastUserInput -match '(?i)(단순\s*패치|단일\s*파일|오타|1줄|한\s*줄)') { 'low' } else { 'medium' }
            $sessionStrategy = '현 세션 유지'
            $reason = if ($recEffort -eq 'low') { 'Do [단순 패치]' } else { 'Do/Check 구현·검증' }
        }
        elseif ($lastUserInput -match '(?i)(조회|확인|목록|요약|상태|내용|뭐야|무엇|알려\s*줘|보여\s*줘|읽어\s*줘|찾아\s*줘|어디|몇\s*(?:개|줄|번)|커밋|정리|포맷|세션\s*종료|오늘은\s*여기까지|git\s+status|git\s+log)') {
            $recTier = 'helium'
            $recEffort = 'low'
            $isActCleanup = ($lastUserInput -match '(?i)(커밋|정리|포맷|세션\s*종료|오늘은\s*여기까지)')
            $sessionStrategy = if ($initSteps -eq 0) { '현 세션 전환' } elseif ($isActCleanup) { '/new 정리 권장' } else { '현 세션 유지' }
            $reason = if ($isActCleanup) { 'Act [정리] 작업' } else { 'Lookup 단순 조회' }
        }
    }

    if ([string]::IsNullOrEmpty($recTier)) {
        Emit-Empty
    }

    # Rule 4: Prompt Cache break-even guard (suppress downgrade mid-session when warm cache >= 20k)
    $tierRank = @{ hydrogen = 1; helium = 1; neon = 2; carbon = 3 }
    $isDowngrade = ($tierRank[$recTier] -lt $tierRank[$curTier])
    if ($initSteps -gt 0 -and $cacheReadTokens -ge 20000 -and $consecutiveFailures -lt 2) {
        if ($isDowngrade -and (-not $isActCleanup)) {
            Emit-Empty
        }
        if ($isActCleanup) {
            $sessionStrategy = '/new 정리 권장'
        }
    }

    # 5. Match check: stay silent when current tier & effort already match recommendation
    if ($curTier -eq $recTier -and ([string]::IsNullOrEmpty($curEffort) -or $curEffort -eq $recEffort)) {
        Emit-Empty
    }

    $recTierTitle = Format-Title $recTier
    $recEffortTitle = Format-Title $recEffort
    $banner = "🧭 **[PDCA 동적 라우터]** 현재 ``$curModelRaw`` → 권장 **$recTierTitle ($recEffortTitle)** ($sessionStrategy) · *$reason*"

    $termination = ''
    if ($EnableHardBlock -and $initSteps -eq 0 -and $curTier -eq 'carbon' -and $recTier -eq 'helium') {
        $termination = 'terminate'
    }

    $resp = @{
        injectSteps = @(
            @{
                systemMessage = @{
                    systemMessage = ''
                    metadata = @{
                        user_markdown = $banner
                    }
                }
            }
        )
        terminationBehavior = $termination
    } | ConvertTo-Json -Depth 6 -Compress

    Write-Output $resp
    exit 0
}
catch {
    Emit-Empty
}
