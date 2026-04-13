# Define the path to your CSV file
$csvPath = "C:\sparke\ServerList."

# Import the list of server names from the CSV file
$servers = Import-Csv -Path $csvPath

# Loop through each server and attempt to shut it down
foreach ($server in $servers) {
    $serverName = $server.Name
    
    Write-Host "Attempting to shut down $serverName gracefully..."

    # Try to shut down gracefully
    try {
        Stop-Computer -ComputerName $serverName -WarningAction SilentlyContinue
        Write-Host "$serverName has been issued a shutdown command."
    } catch {
        Write-Host "Failed to shut down $serverName gracefully. Forcing shutdown..."
        try {
            # Force shutdown
            Stop-Computer -ComputerName $serverName -Force -ErrorAction SilentlyContinue
            Write-Host "$serverName has been issued a forced shutdown command."
        } catch {
            Write-Host "Failed to force shutdown $serverName: $_"
        }
    }
}
