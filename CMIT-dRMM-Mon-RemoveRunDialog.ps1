<#
Script:        CMIT-dRMM-Mon-RemoveRunDialog.ps1
Author:        pellis@cmitsolutions.com
Version:       2026.05.08.001
Description:   Monitors whether the HKLM registry setting to remove the Run
               dialog from the Start Menu is configured correctly (NoRun = 1).
               Applies machine-wide to all users.
Last Modified: 2026-05-08
Change Log:
  2026.05.08.001 - Initial release (HKLM variant)
#>

# -----------------------------------------------------------------------
# Template functions
# -----------------------------------------------------------------------

function Write-DRMMDiag {
    param([string[]]$Messages)

    Write-Output '<-Start Diagnostic->'
    foreach ($m in $Messages) { Write-Output $m }
    Write-Output '<-End Diagnostic->'
}

function Write-DRMMResult {
    param(
        [int]$ExitCode,
        [string]$Message,
        [string[]]$Diag = @()
    )

    if ($Diag.Count -gt 0) {
        Write-DRMMDiag -Messages $Diag
    }

    Write-Output '<-Start Result->'
    if ($ExitCode -eq 0) {
        Write-Output "OK=$Message"
    } else {
        Write-Output "Alert=$Message"
    }
    Write-Output '<-End Result->'

    exit $ExitCode
}

# -----------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------

$RegPath  = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'
$RegName  = 'NoRun'
$Expected = 1

# -----------------------------------------------------------------------
# Check
# -----------------------------------------------------------------------

$diag = @()
$diag += "Registry path : $RegPath"
$diag += "Registry value: $RegName"
$diag += "Expected      : $Expected (DWORD)"

try {
    $key     = Get-ItemProperty -Path $RegPath -Name $RegName -ErrorAction Stop
    $current = $key.$RegName
    $diag   += "Current value : $current"

    if ($current -eq $Expected) {
        Write-DRMMResult -ExitCode 0 `
            -Message "NoRun is set correctly ($RegName = $current). Applies to all users." `
            -Diag $diag
    } else {
        Write-DRMMResult -ExitCode 1 `
            -Message "NoRun is present but set to $current (expected $Expected). Remediation required." `
            -Diag $diag
    }
}
catch [System.Management.Automation.PSArgumentException] {
    # Key path exists but NoRun value is absent
    $diag += "Current value : (not present)"
    Write-DRMMResult -ExitCode 1 `
        -Message "NoRun registry value is missing. Remediation required." `
        -Diag $diag
}
catch [System.Management.Automation.ItemNotFoundException] {
    # Key path does not exist at all
    $diag += "Registry key does not exist."
    Write-DRMMResult -ExitCode 1 `
        -Message "Explorer policy registry key is missing. Remediation required." `
        -Diag $diag
}
catch {
    $diag += "Unexpected error: $($_.Exception.Message)"
    Write-DRMMResult -ExitCode 1 `
        -Message "Unexpected error during registry check. See diagnostics." `
        -Diag $diag
}