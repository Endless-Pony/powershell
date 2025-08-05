# Requires Active Directory Module
Import-Module ActiveDirectory

# === Hardcoded values ===

# OUs for moving users
$TargetOU = "OU=Users,OU=Ex,DC=test,DC=net"    # Change to your target OU DN

# Prompt user for target sAMAccountName
$UserIdentity = Read-Host -Prompt "Enter the target user's sAMAccountName"

Write-Host "Starting Active Directory management tasks for user '$UserIdentity'..." -ForegroundColor Cyan

# 1. Block (disable) user
try {
    Disable-ADAccount -Identity $UserIdentity -Confirm:$false
    Write-Host "User '$UserIdentity' disabled successfully." -ForegroundColor Green
}
catch {
    Write-Warning "Failed to disable user '$UserIdentity': $_"
}

# 2. Delete groups
try {
    # Get all groups from user
	$allGroups = (Get-ADUser -Identity $UserIdentity -Properties memberOf).memberOf | ForEach-Object {
    (Get-ADGroup $_).SamAccountName
}
	# Remove each non-default group
	foreach ($group in $allGroups) {
	Remove-ADGroupMember -Identity $group -Members $UserIdentity -Confirm:$false
	Write-Host "Removed groups: $($allGroups)"
	}
}
catch {
    Write-Warning "Failed to delete group '$allGroups': $_"
}

# 3. Move user from SourceOU to TargetOU
try {
    $user = Get-ADUser -Identity $UserIdentity -ErrorAction SilentlyContinue
    if ($user) {
        Move-ADObject -Identity $user.DistinguishedName -TargetPath $TargetOU
        Write-Host "User '$UserIdentity' moved from '$SourceOU' to '$TargetOU'." -ForegroundColor Green
    }
    else {
        Write-Warning "User '$UserIdentity' not found in '$SourceOU'. Skipping move."
    }
}
catch {
    Write-Warning "Failed to move user '$UserIdentity': $_"
}

# 4. Clear telephoneNumber attribute for user
try {
    Set-ADUser -Identity $UserIdentity -Clear telephoneNumber
    Write-Host "Cleared telephoneNumber for user '$UserIdentity'." -ForegroundColor Green
}
catch {
    Write-Warning "Failed to clear telephoneNumber for user '$UserIdentity': $_"
}

# 5. Clear manager attribute for user
try {
    Set-ADUser -Identity $UserIdentity -Clear manager
    Write-Host "Cleared manager attribute for user '$UserIdentity'." -ForegroundColor Green
}
catch {
    Write-Warning "Failed to clear manager attribute for user '$UserIdentity': $_"
}

# 6. Rename user (prepend "! - " to CN and displayName)
try {
    $user = Get-ADUser -Identity $UserIdentity -Properties displayName -ErrorAction Stop
    $currentCN = $user.Name
    $currentDisplayName = $user.DisplayName

    $newCN = "! - $currentCN"
    $newDisplayName = "! - $currentDisplayName"

    Rename-ADObject -Identity $user.DistinguishedName -NewName $newCN
    Set-ADUser -Identity $UserIdentity -DisplayName $newDisplayName

    Write-Host "User '$UserIdentity' CN and displayName changed to '$newCN'." -ForegroundColor Green
}
catch {
    Write-Warning "Failed to rename user '$UserIdentity': $_"
}

Write-Host "All tasks completed." -ForegroundColor Cyan
