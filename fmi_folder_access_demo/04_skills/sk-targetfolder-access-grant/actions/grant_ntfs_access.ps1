param(
    [Parameter(Mandatory = $true)]
    [string]$SamAccountName,

    [Parameter(Mandatory = $true)]
    [string]$FolderPath,

    [Parameter(Mandatory = $true)]
    [ValidateSet("Read", "Modify", "FullControl")]
    [string]$Right,

    [switch]$WhatIfMode
)

$ErrorActionPreference = 'Stop'

function Resolve-FileSystemRight {
    param([string]$InputRight)

    switch ($InputRight) {
        'Read'        { return [System.Security.AccessControl.FileSystemRights]::ReadAndExecute }
        'Modify'      { return [System.Security.AccessControl.FileSystemRights]::Modify }
        'FullControl' { return [System.Security.AccessControl.FileSystemRights]::FullControl }
        default       { throw "Unsupported right: $InputRight" }
    }
}

if (-not (Test-Path -LiteralPath $FolderPath)) {
    throw "FolderPath does not exist: $FolderPath"
}

try {
    $adUser = Get-ADUser -Identity $SamAccountName -ErrorAction Stop
}
catch {
    throw "AD user not found: $SamAccountName"
}

$ntAccount = New-Object System.Security.Principal.NTAccount($adUser.SamAccountName)
$fileSystemRight = Resolve-FileSystemRight -InputRight $Right
$inheritanceFlags = [System.Security.AccessControl.InheritanceFlags]"ContainerInherit, ObjectInherit"
$propagationFlags = [System.Security.AccessControl.PropagationFlags]::None
$accessType = [System.Security.AccessControl.AccessControlType]::Allow

$rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $ntAccount,
    $fileSystemRight,
    $inheritanceFlags,
    $propagationFlags,
    $accessType
)

$acl = Get-Acl -LiteralPath $FolderPath
$acl.SetAccessRule($rule)

if ($WhatIfMode) {
    Write-Host "[DRY-RUN] Would grant '$Right' to '$SamAccountName' on '$FolderPath'"
    return
}

Set-Acl -LiteralPath $FolderPath -AclObject $acl

$result = [pscustomobject]@{
    SamAccountName = $SamAccountName
    FolderPath     = $FolderPath
    GrantedRight   = $Right
    ExecutedAt     = (Get-Date).ToString("s")
    Status         = 'Success'
}

$result | ConvertTo-Json -Depth 3
