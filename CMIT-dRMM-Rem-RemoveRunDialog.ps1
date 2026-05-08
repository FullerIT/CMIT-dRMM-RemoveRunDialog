<#
Script:        CMIT-dRMM-Fix-RemoveRunDialog.ps1
Author:        pellis@cmitsolutions.com
Version:       2026.05.08.001
Description:   Sets HKLM NoRun = 1 to remove the Run dialog from the Start Menu
               for all users on the machine. Creates the registry key path if
               it does not already exist. Requires SYSTEM or admin context.
Last Modified: 2026-05-08
Change Log:
  2026.05.08.001 - Initial release (HKLM variant)
#>

# -----------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------

$RegPath  = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'
$RegName  = 'NoRun'
$RegValue = 1

# -----------------------------------------------------------------------
# Remediate
# -----------------------------------------------------------------------

try {
    if (-not (Test-Path -Path $RegPath)) {
        New-Item -Path $RegPath -Force | Out-Null
        Write-Output "Registry key created: $RegPath"
    }

    Set-ItemProperty -Path $RegPath -Name $RegName -Value $RegValue -Type DWord -Force
    Write-Output "Set $RegName = $RegValue at $RegPath"
    Write-Output "Remediation complete. Run dialog will be suppressed for all users on next logon or Explorer restart."
    exit 0
}
catch {
    Write-Output "ERROR: Failed to set registry value. $($_.Exception.Message)"
    exit 1
}