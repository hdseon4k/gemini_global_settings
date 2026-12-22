$ErrorActionPreference = 'Stop'
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Emit-Allow {
    Write-Output '{"decision":"allow"}'
    exit 0
}

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        Emit-Allow
    }

    $payload = $raw | ConvertFrom-Json
    if ($null -eq $payload -or $null -eq $payload.toolCall) {
        Emit-Allow
    }

    $toolName = [string]$payload.toolCall.name
    if ($toolName -ine 'write_file') {
        Emit-Allow
    }

    $argsObj = $payload.toolCall.args
    $targetPath = ''
    if ($null -ne $argsObj) {
        foreach ($prop in $argsObj.PSObject.Properties) {
            if ($prop.Name -ieq 'Path') {
                $targetPath = [string]$prop.Value
                break
            }
        }
    }

    if ([string]::IsNullOrWhiteSpace($targetPath)) {
        Emit-Allow
    }

    $normPath = $targetPath.Trim().Replace('/', '\')
    try {
        $normPath = [System.IO.Path]::GetFullPath($normPath)
    }
    catch {
        # Keep slash-normalized path on non-standard path strings
    }
    $normPath = $normPath.TrimEnd('\')

    $workspaceRoot = 'C:\Workspace'
    $parentDir = Split-Path -Parent $normPath

    $isRootDirectFile = ($parentDir -ieq $workspaceRoot)
    $isRootMetaPollution = ($normPath -match '(?i)^C:\\Workspace\\(\.git|\.agents)(\\|$)')

    if ($isRootDirectFile -or $isRootMetaPollution) {
        $resp = @{
            decision = 'deny'
            reason   = 'Global Policy (Workspace Governance): Writing directly under C:\Workspace root or creating root .git/.agents is blocked. Place files inside one of the 7 standard folders (roles, projects, lab, tools, knowledge, _meta, _archive).'
        } | ConvertTo-Json -Compress
        Write-Output $resp
        exit 0
    }

    Emit-Allow
}
catch {
    Emit-Allow
}
