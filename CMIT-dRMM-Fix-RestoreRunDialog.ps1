<#
Script:        CMIT-dRMM-Fix-RestoreRunDialog.ps1
Author:        pellis@cmitsolutions.com
Version:       2026.05.08.001
Description:   Reverses the NoRun policy by removing the NoRun DWORD from
               HKLM Explorer policies. Restores the Run dialog for all users.
Last Modified: 2026-05-08
Change Log:
  2026.05.08.001 - Initial release
#>

$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'
$RegName = 'NoRun'

try {
    Remove-ItemProperty -Path $RegPath -Name $RegName -ErrorAction Stop
    Write-Output "Removed $RegName from $RegPath. Run dialog will be restored on next logon."
    exit 0
}
catch [System.Management.Automation.PSArgumentException] {
    Write-Output "Nothing to do — $RegName was not present."
    exit 0
}
catch {
    Write-Output "ERROR: $($_.Exception.Message)"
    exit 1
}