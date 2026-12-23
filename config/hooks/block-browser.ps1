$ErrorActionPreference = 'Stop'
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        Write-Output '{"decision":"allow"}'
        exit 0
    }

    $payload = $raw | ConvertFrom-Json
    $toolName = [string]$payload.toolCall.name
    $argsObj = $payload.toolCall.args
    $typeName = ''

    if ($null -ne $argsObj) {
        foreach ($prop in $argsObj.PSObject.Properties) {
            if ($prop.Name -ieq 'TypeName' -or $prop.Name -ieq 'type_name') {
                $typeName = [string]$prop.Value
                break
            }
        }
    }

    if ($toolName -match '^browser_' -or ($toolName -ieq 'invoke_subagent' -and $typeName -ieq 'browser')) {
        $resp = @{
            decision = 'deny'
            reason   = 'Global Policy (S5): AI browser automation is disabled. Guide the user through manual browser verification steps instead.'
        } | ConvertTo-Json -Compress
        Write-Output $resp
        exit 0
    }

    Write-Output '{"decision":"allow"}'
    exit 0
}
catch {
    Write-Output '{"decision":"allow"}'
    exit 0
}
