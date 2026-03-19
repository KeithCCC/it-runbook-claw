param(
    [Parameter(Mandatory = $true)]
    [string]$RequestId,

    [Parameter(Mandatory = $true)]
    [string]$SamAccountName,

    [Parameter(Mandatory = $true)]
    [string]$FolderPath
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $FolderPath)) {
    throw "FolderPath does not exist: $FolderPath"
}

function Add-IdentityCandidate {
    param(
        [System.Collections.Generic.HashSet[string]]$Set,
        [string]$Value,
        [string]$Reason
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $null
    }

    $normalized = $Value.Trim().ToLowerInvariant()
    if ($Set.Add($normalized)) {
        return [pscustomobject]@{
            Identity = $Value.Trim()
            Reason   = $Reason
        }
    }

    return $null
}

function Get-IdentitySeed {
    param([string]$InputSamAccountName)

    $seeds = New-Object System.Collections.Generic.List[object]
    $candidateSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $trimmed = $InputSamAccountName.Trim()
    $accountOnly = $trimmed
    $domainPart = $null

    if ($trimmed -match '^(?<domain>[^\\]+)\\(?<account>.+)$') {
        $domainPart = $matches['domain']
        $accountOnly = $matches['account']
        $candidate = Add-IdentityCandidate -Set $candidateSet -Value $trimmed -Reason 'input_exact'
        if ($candidate) { $seeds.Add($candidate) }
    }

    $candidate = Add-IdentityCandidate -Set $candidateSet -Value $accountOnly -Reason 'sam_account_name'
    if ($candidate) { $seeds.Add($candidate) }

    foreach ($principal in @(
        'NT AUTHORITY\Authenticated Users',
        'BUILTIN\Users',
        'Everyone',
        'NT AUTHORITY\INTERACTIVE'
    )) {
        $candidate = Add-IdentityCandidate -Set $candidateSet -Value $principal -Reason 'generic_principal'
        if ($candidate) { $seeds.Add($candidate) }
    }

    if ($domainPart) {
        foreach ($principal in @(
            "$domainPart\Domain Users",
            "$domainPart\Users"
        )) {
            $candidate = Add-IdentityCandidate -Set $candidateSet -Value $principal -Reason 'domain_default_group'
            if ($candidate) { $seeds.Add($candidate) }
        }
    }

    return [pscustomobject]@{
        CandidateSet = $candidateSet
        SeedList     = @($seeds.ToArray())
        AccountOnly  = $accountOnly
    }
}

function Get-DirectoryGroupCandidates {
    param(
        [System.Collections.Generic.HashSet[string]]$CandidateSet,
        [string]$InputSamAccountName,
        [string]$AccountOnly
    )

    $added = New-Object System.Collections.Generic.List[object]
    $errors = New-Object System.Collections.Generic.List[string]
    $hasAdUser = $null -ne (Get-Command Get-ADUser -ErrorAction SilentlyContinue)
    $hasAdGroups = $null -ne (Get-Command Get-ADPrincipalGroupMembership -ErrorAction SilentlyContinue)

    if (-not ($hasAdUser -and $hasAdGroups)) {
        return [pscustomobject]@{
            Method = 'unavailable'
            Added  = @()
            Errors = @('ActiveDirectory module not available')
        }
    }

    $targets = @($InputSamAccountName, $AccountOnly) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique

    foreach ($target in $targets) {
        try {
            $groups = @(Get-ADPrincipalGroupMembership -Identity $target -ErrorAction Stop)
            foreach ($group in $groups) {
                foreach ($name in @($group.SamAccountName, $group.Name) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique) {
                    $candidate = Add-IdentityCandidate -Set $CandidateSet -Value $name -Reason 'group_membership'
                    if ($candidate) { $added.Add($candidate) }
                }
            }

            return [pscustomobject]@{
                Method = 'active_directory'
                Added  = @($added.ToArray())
                Errors = @($errors.ToArray())
            }
        }
        catch {
            $errors.Add("Failed to resolve groups for '$target': $($_.Exception.Message)")
        }
    }

    return [pscustomobject]@{
        Method = 'active_directory'
        Added  = @($added.ToArray())
        Errors = @($errors.ToArray())
    }
}

function Convert-RightsMaskToName {
    param([int64]$Mask)

    if ($Mask -eq 0) {
        return 'None'
    }

    try {
        return ([System.Security.AccessControl.FileSystemRights]$Mask).ToString()
    }
    catch {
        return "Mask:$Mask"
    }
}

function Get-EffectiveAccessForAcl {
    param(
        $Acl,
        [System.Collections.Generic.HashSet[string]]$CandidateSet
    )

    $applicableEntries = New-Object System.Collections.Generic.List[object]
    [int64]$allowMask = 0
    [int64]$denyMask = 0

    foreach ($entry in $Acl.Access) {
        $identityValue = $entry.IdentityReference.Value
        $normalizedIdentity = $identityValue.ToLowerInvariant()

        if (-not $CandidateSet.Contains($normalizedIdentity)) {
            continue
        }

        $mask = [int64]$entry.FileSystemRights
        if ($entry.AccessControlType -eq [System.Security.AccessControl.AccessControlType]::Allow) {
            $allowMask = $allowMask -bor $mask
        }
        else {
            $denyMask = $denyMask -bor $mask
        }

        $applicableEntries.Add(
            [pscustomobject]@{
                IdentityReference = $identityValue
                FileSystemRights  = $entry.FileSystemRights.ToString()
                AccessControlType = $entry.AccessControlType.ToString()
                IsInherited       = $entry.IsInherited
                InheritanceFlags  = $entry.InheritanceFlags.ToString()
                PropagationFlags  = $entry.PropagationFlags.ToString()
            }
        )
    }

    [int64]$effectiveMask = $allowMask -band (-bnot $denyMask)

    return [pscustomobject]@{
        ApplicableEntries  = @($applicableEntries.ToArray())
        ApplicableCount    = $applicableEntries.Count
        AllowRights        = Convert-RightsMaskToName -Mask $allowMask
        DenyRights         = Convert-RightsMaskToName -Mask $denyMask
        EffectiveRights    = Convert-RightsMaskToName -Mask $effectiveMask
        HasEffectiveAccess = $effectiveMask -ne 0
    }
}

function New-FolderInspectionResult {
    param(
        [string]$Path,
        $Acl,
        [object]$AccessResult
    )

    return [pscustomobject]@{
        Path               = $Path
        InheritanceBroken  = $Acl.AreAccessRulesProtected
        ApplicableCount    = $AccessResult.ApplicableCount
        ApplicableEntries  = $AccessResult.ApplicableEntries
        AllowRights        = $AccessResult.AllowRights
        DenyRights         = $AccessResult.DenyRights
        EffectiveRights    = $AccessResult.EffectiveRights
        HasEffectiveAccess = $AccessResult.HasEffectiveAccess
    }
}

$identitySeed = Get-IdentitySeed -InputSamAccountName $SamAccountName
$groupResolution = Get-DirectoryGroupCandidates -CandidateSet $identitySeed.CandidateSet -InputSamAccountName $SamAccountName -AccountOnly $identitySeed.AccountOnly
$resolvedPrincipals = @($identitySeed.SeedList + $groupResolution.Added)

$rootItem = Get-Item -LiteralPath $FolderPath
$foldersToInspect = @($rootItem) + @(Get-ChildItem -LiteralPath $FolderPath -Directory -Recurse -Force -ErrorAction Stop)
$inspectionResults = New-Object System.Collections.Generic.List[object]
$inheritanceBreaks = New-Object System.Collections.Generic.List[object]

foreach ($folder in $foldersToInspect) {
    $acl = Get-Acl -LiteralPath $folder.FullName
    $accessResult = Get-EffectiveAccessForAcl -Acl $acl -CandidateSet $identitySeed.CandidateSet
    $inspection = New-FolderInspectionResult -Path $folder.FullName -Acl $acl -AccessResult $accessResult
    $inspectionResults.Add($inspection)

    if ($inspection.InheritanceBroken) {
        $inheritanceBreaks.Add(
            [pscustomobject]@{
                Path               = $folder.FullName
                ApplicableCount    = $inspection.ApplicableCount
                ApplicableEntries  = @($inspection.ApplicableEntries)
                EffectiveRights    = $inspection.EffectiveRights
                HasEffectiveAccess = $inspection.HasEffectiveAccess
            }
        )
    }
}

$foldersWithAccess = @($inspectionResults | Where-Object { $_.HasEffectiveAccess })
$summary = if ($foldersWithAccess.Count -gt 0) {
    "Found effective access on $($foldersWithAccess.Count) folder(s) and detected $($inheritanceBreaks.Count) inheritance break point(s) under $FolderPath"
}
else {
    "No effective access found for $SamAccountName under $FolderPath; detected $($inheritanceBreaks.Count) inheritance break point(s)"
}

$result = [pscustomobject]@{
    RequestId            = $RequestId
    SamAccountName       = $SamAccountName
    FolderPath           = $FolderPath
    ResolvedPrincipals   = @($resolvedPrincipals)
    GroupResolution      = [pscustomobject]@{
        Method = $groupResolution.Method
        Errors = $groupResolution.Errors
    }
    InspectedFolderCount = $inspectionResults.Count
    EffectiveAccess      = @($foldersWithAccess)
    InheritanceBreaks    = @($inheritanceBreaks.ToArray())
    ResultSummary        = $summary
    ExecutedAt           = (Get-Date).ToString("o")
    Status               = $(if ($foldersWithAccess.Count -gt 0) { 'Success' } else { 'NoEffectiveAccess' })
}

$result | ConvertTo-Json -Depth 6
