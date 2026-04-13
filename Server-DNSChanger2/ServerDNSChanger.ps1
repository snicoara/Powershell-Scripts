param(
    [Parameter()]
    [ValidateSet("Audit", "Update")]
    [string]$Mode = "Audit",  # Defaults to Audit if not specified

    [Parameter()]
    [string]$CsvFilePath = "C:\Sparke\Scripts\servers.csv",

    [Parameter()]
    [string]$LogFilePath = "C:\Sparke\Scripts\DNS_Update_Log.txt",

    [Parameter()]
    [pscredential]$Credential
)

# Desired DNS servers (new settings)
$newDNSServers = @("10.101.51.12", "10.101.51.13")

# Initialize a summary hash table to keep track of results
$summary = @{
    Processed  = 0;
    Successful = 0;
    Unchanged  = 0;
    Failed     = 0;
}

# Helper function to invoke remote commands with or without credentials
function Invoke-RemoteCommand {
    param(
        [string]$ComputerName,
        [ScriptBlock]$ScriptBlock
    )
    
    if ($Credential) {
        return Invoke-Command -ComputerName $ComputerName -Credential $Credential -ScriptBlock $ScriptBlock -ErrorAction Stop
    }
    else {
        return Invoke-Command -ComputerName $ComputerName -ScriptBlock $ScriptBlock -ErrorAction Stop
    }
}

# Start Logging
"=== DNS Script Started at $(Get-Date) - Mode: $Mode ===" | Out-File -FilePath $LogFilePath

# Import the list of servers from CSV (CSV must have at least a 'ServerName' column)
$servers = Import-Csv -Path $CsvFilePath

foreach ($server in $servers) {
    $serverName = $server.ServerName
    "Processing server: $serverName" | Tee-Object -FilePath $LogFilePath -Append

    # Test connectivity using a simple ping
    if (-not (Test-Connection -ComputerName $serverName -Count 1 -Quiet)) {
         "[$serverName] ERROR: Server unreachable via ping." | Tee-Object -FilePath $LogFilePath -Append
         $summary.Failed++
         continue
    }
    
    try {
        # Retrieve current DNS configuration remotely for IPv4
        $dnsConfig = Invoke-RemoteCommand -ComputerName $serverName -ScriptBlock {
            Get-DnsClientServerAddress -AddressFamily IPv4
        }
        
        foreach ($adapter in $dnsConfig) {
            $interface = $adapter.InterfaceAlias
            $currentDNS = $adapter.ServerAddresses
            "[$serverName][$interface] Current DNS: $($currentDNS -join ', ')" | Tee-Object -FilePath $LogFilePath -Append

            if ($Mode -eq "Audit") {
                # In audit mode, we just log the current settings
                continue
            }
            elseif ($Mode -eq "Update") {
                # Compare current settings to desired new settings
                if (-not ($currentDNS -and ($currentDNS -join ',' -eq $newDNSServers -join ','))) {
                    "[$serverName][$interface] UPDATE REQUIRED: Changing DNS from $($currentDNS -join ', ') to $($newDNSServers -join ', ')" | Tee-Object -FilePath $LogFilePath -Append
                    
                    # Optional: Backup the current DNS settings if you want a rollback option
                    # $backupEntry = [PSCustomObject]@{ Server = $serverName; Interface = $interface; OldDNS = $currentDNS }
                    # $backupEntry | Export-Csv -Path "C:\Scripts\DNS_Backup.csv" -Append -NoTypeInformation

                    # Apply new DNS settings remotely and capture old settings
                    $oldSettings = Invoke-RemoteCommand -ComputerName $serverName -ScriptBlock {
                        param($iface, $newDNS)
                        $oldConfig = Get-DnsClientServerAddress -InterfaceAlias $iface -AddressFamily IPv4
                        Set-DnsClientServerAddress -InterfaceAlias $iface -ServerAddresses $newDNS -ErrorAction Stop
                        return $oldConfig.ServerAddresses
                    } -ArgumentList $interface, $newDNSServers
                    
                    "[$serverName][$interface] CHANGE LOG: Previous DNS: $($oldSettings -join ', '); New DNS: $($newDNSServers -join ', ')" | Tee-Object -FilePath $LogFilePath -Append
                    $summary.Successful++
                }
                else {
                    "[$serverName][$interface] No change needed; DNS settings already match desired configuration." | Tee-Object -FilePath $LogFilePath -Append
                    $summary.Unchanged++
                }
            }
        }
        $summary.Processed++
    }
    catch {
         "[$serverName] ERROR: $_" | Tee-Object -FilePath $LogFilePath -Append
         $summary.Failed++
    }
}

"=== DNS Script Completed at $(Get-Date) ===" | Out-File -FilePath $LogFilePath -Append
"Summary: Processed: $($summary.Processed); Successful Changes: $($summary.Successful); Unchanged: $($summary.Unchanged); Failed: $($summary.Failed)" | Tee-Object -FilePath $LogFilePath -Append
