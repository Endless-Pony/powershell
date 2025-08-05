This script was created to automate AD wokflow for dismissal of an employee.



To run this script you must be AD admin or have privileges to change users properties.



Before running script you need to edit $TargetOU.



Script will do folloving things:

1. Ask you for user's sAMAccountName to be disabled 
2. Disable user
3. Delete all user's groups exapt default one (for every user in my company we have Domain User as a default group)
4. Move user to $TargetOU
5. Clear telephoneNumber (we do this to release internal phone number for reuse)
6. Clear manager attribute (this closes unnecessary calendar in managers Outlook)
7. Rename user
