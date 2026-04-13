# Import the CSV file
$servers = Import-Csv -Path C:\\Sparke\AllServerList.csv

# Create an empty array to hold the results
$results = @()

# Iterate over each server
foreach ($server in $servers) {
    # Get the server name
    $serverName = $server.ServerName

    Write-Host "Enumerating shares on $serverName..."

    # Try to enumerate the shares on the server
    try {
        $shares = Get-SMBShare -CimSession $serverName

        # If shares are found, add them to the results
        if ($shares) {
            foreach ($share in $shares) {
                $results += New-Object PSObject -Property @{
                    "ServerName" = $serverName
                    "ShareName" = $share.Name
                    "Path" = $share.Path
                    "Description" = $share.Description
                }
            }
        } else {
            Write-Host "No shares found on $serverName."
        }
    } catch {
        Write-Host "Error enumerating shares on $serverName: $_"
    }
}

# Write the results to a CSV file
$results | Export-Csv -Path C:\Sparke\ShareAuditOutput.csv -NoTypeInformation