try {
    # Set the time service to automatic and restart it
    Set-Service -Name "W32Time" -StartupType Automatic -ErrorAction Stop
    Restart-Service -Name "W32Time" -Force -ErrorAction Stop
    
    # Force the clock resync
    $ResyncOutput = w32tm /resync /force 2>&1
    
    # Check if the command worked
    if ($LASTEXITCODE -eq 0) {
        Write-Output "Time resynced successfully: $ResyncOutput"
        exit 0
    }
    else {
        Write-Error "Resync command failed: $ResyncOutput"
        exit 1
    }
}
catch {
    # Just in case none of this crap worked
    Write-Error "Failed to remediate W32Time: $_"
    exit 1
}
