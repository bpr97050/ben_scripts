# Check if the Windows Time service is even running right now
$Service = Get-Service -Name "W32Time" -ErrorAction SilentlyContinue
if ($Service.Status -ne "Running") {
    Write-Output "W32Time service is not running."
    exit 1 # Flag Intune to run the remediation
}

# Grab the current time status and look for when it last synced
$Status = w32tm /query /status
$LastSyncLine = $Status | Select-String "Last Successful Sync Time:"

# If it says unspecified or nothing at all, this machine hasn't synced yet
if ($LastSyncLine -match "unspecified" -or -not $LastSyncLine) {
    Write-Output "Device has never synced time."
    exit 1
}

try {
    # Pull the actual date out of the text and check if it's older than 24 hours
    $DateString = ($LastSyncLine -split "Time:\s+")[1].Trim()
    $LastSyncDate = [datetime]::Parse($DateString)
    
    if ((Get-Date) - $LastSyncDate -gt [timespan]::FromHours(24)) {
        Write-Output "Last sync was over 24 hours ago ($LastSyncDate)."
        exit 1 # Too stale, trigger remediation
    }
}
catch {
    # If the date format fails to parse, force a sync anyway
    Write-Output "Could not parse last sync time."
    exit 1
}

# Everything looks good, no action needed
Write-Output "Clock is healthy and synced recently."
exit 0
