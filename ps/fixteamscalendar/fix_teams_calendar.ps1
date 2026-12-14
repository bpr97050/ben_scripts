<#
.SYNOPSIS
Fixes calendar issues with Teams by clearing local Teams cache (%USERPROFILE%\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams)

.NOTES
Note: Run in user context (not system) as a remediation script in Intune. This WILL close Teams as soon as it is executed.
Author: Benjamin Praeger (bpraeger@summitspine.com)
#>

# 1. Force close New Teams and wait 2 seconds for file locks to release
Stop-Process -Name "ms-teams" -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# 2. Clear the cache folder contents
$p = "$env:LOCALAPPDATA\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams"
if (Test-Path $p) {
    Remove-Item "$p\*" -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Output "Teams cache cleared."
exit 0
