# Import Active Directory module
Import-Module ActiveDirectory

# Import users from CSV
$Users = Import-Csv -Path "C:\Users\ezueva.SMB\Documents\1.scripts\uzfreelance.csv"

# Hardcode the OU distinguished name
$OU = "OU=Freelance,DC=test,DC=net"

foreach ($User in $Users) {
    $SecurePassword = ConvertTo-SecureString $User.Password -AsPlainText -Force
    
    # Handle account expiration
    if ($User.AccountExpires -eq "NEVER" -or [string]::IsNullOrEmpty($User.AccountExpires)) {
        $ExpirationDate = $null
    } else {
        $ExpirationDate = [datetime]::ParseExact($User.AccountExpires, 'MM/dd/yyyy', $null)
    }

    New-ADUser `
        -Name $User.CN `
        -DisplayName $User.DisplayName `
        -GivenName $User.FirstName `
        -Surname $User.LastName `
        -SamAccountName $User.SamAccountName `
        -UserPrincipalName $User.UserPrincipalName `
        -AccountPassword $SecurePassword `
        -Path $OU `
        -MobilePhone $User.Mobile `
        -Title $User.Title `
        -Description $User.Description `
        -Company $User.Company `
        -AccountExpirationDate $ExpirationDate `
        -Enabled $true `
        -ChangePasswordAtLogon $false
}
