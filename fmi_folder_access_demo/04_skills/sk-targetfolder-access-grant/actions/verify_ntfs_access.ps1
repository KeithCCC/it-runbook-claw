param(
    [Parameter(Mandatory = $true)]
    [string]$SamAccountName,

    [Parameter(Mandatory = $true)]
    [string]$FolderPath
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $FolderPath)) {
    throw "FolderPath does not exist: $FolderPath"
}

$acl = Get-Acl -LiteralPath $FolderPath
$matched = $acl.Access | Where-Object {
    $_.IdentityReference -match [regex]::Escape($SamAccountName)
}

if (-not $matched) {
    throw "No ACL entry found for $SamAccountName on $FolderPath"
}

$result = [pscustomobject]@{
    SamAccountName = $SamAccountName
    FolderPath     = $FolderPath
    Entries        = $matched | Select-Object IdentityReference, FileSystemRights, AccessControlType, IsInherited
    VerifiedAt     = (Get-Date).ToString("s")
    Status         = 'Verified'
}

$result | ConvertTo-Json -Depth 5
