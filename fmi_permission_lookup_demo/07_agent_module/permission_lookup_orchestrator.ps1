param(
    [Parameter(Mandatory = $true)]
    [string]$RequestId,

    [string]$Prompt,

    [string]$SamAccountName,

    [string]$FolderPath,

    [string]$DefaultFolderPath = "\\filesrv01\DeptShare\TargetFolder",

    [string]$SkillScriptPath = "..\04_skills\sk-file-permission-read\actions\get_ntfs_access.ps1",

    [switch]$ExecuteSkill
)

$ErrorActionPreference = 'Stop'

function Get-SamAccountNameFromPrompt {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $null
    }

    $userPatterns = @(
        '(?i)\b[a-z0-9._-]+\\[a-z0-9._-]+\b',
        '(?i)\buser[a-z0-9]+\b',
        '(?i)\b[a-z][a-z0-9._-]{2,20}\b'
    )

    foreach ($pattern in $userPatterns) {
        $match = [regex]::Match($Text, $pattern)
        if ($match.Success) {
            return $match.Value
        }
    }

    return $null
}

function Get-FolderPathFromPrompt {
    param(
        [string]$Text,
        [string]$FallbackPath
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $null
    }

    $uncMatch = [regex]::Match($Text, '\\\\[^\s]+')
    if ($uncMatch.Success) {
        return $uncMatch.Value
    }

    $drivePathMatch = [regex]::Match($Text, '(?i)[a-z]:\\[^\r\n\t]+')
    if ($drivePathMatch.Success) {
        return $drivePathMatch.Value.Trim()
    }

    if ($Text -match '(?i)targetfolder') {
        return $FallbackPath
    }

    return $null
}

if (-not $SamAccountName) {
    $SamAccountName = Get-SamAccountNameFromPrompt -Text $Prompt
}

if (-not $FolderPath) {
    $FolderPath = Get-FolderPathFromPrompt -Text $Prompt -FallbackPath $DefaultFolderPath
}

if (-not $SamAccountName -or -not $FolderPath) {
    $errorPayload = [pscustomobject]@{
        RequestId   = $RequestId
        Prompt      = $Prompt
        Status      = 'InputError'
        ErrorCode   = 'unsupported_request'
        Message     = 'Provide SamAccountName and FolderPath explicitly, or include both in Prompt.'
    }

    $errorPayload | ConvertTo-Json -Depth 4
    return
}

$resolvedSkillScriptPath = Join-Path -Path $PSScriptRoot -ChildPath $SkillScriptPath
$skillRequest = [pscustomobject]@{
    skill_id   = 'SK-FILE-PERMISSION-READ-001'
    request_id = $RequestId
    inputs     = [pscustomobject]@{
        subject_user = [pscustomobject]@{
            sam_account_name = $SamAccountName
        }
        resource = [pscustomobject]@{
            path = $FolderPath
        }
    }
}

$response = [ordered]@{
    request_id      = $RequestId
    prompt          = $Prompt
    orchestration   = 'permission_lookup'
    skill_request   = $skillRequest
    result_summary  = "Resolved request for $SamAccountName on $FolderPath"
    execution_state = 'planned'
}

if ($ExecuteSkill) {
    $skillResult = & $resolvedSkillScriptPath -RequestId $RequestId -SamAccountName $SamAccountName -FolderPath $FolderPath | ConvertFrom-Json
    $response.result_summary = $skillResult.ResultSummary
    $response.execution_state = 'executed'
    $response.skill_result = $skillResult
}

[pscustomobject]$response | ConvertTo-Json -Depth 6
