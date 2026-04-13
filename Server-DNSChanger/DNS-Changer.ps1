param (
    [string]$InputCsv = "servers.csv",
    [string]$OutputCsv = "results.csv",
    [string[]]$TargetDns = @("10.101.51.12", "10.101.51.13", "10.102.51.12"),
    [switch]$ChangeMode
)

# Import server list
$servers = Import-Csv -Path $InputCsv
$results = @()

# Loop through servers
foreach ($server in $servers) {
    $result = @{
        ServerName = $server.ServerName
        CurrentDNS = "Unknown"
        UpdatedDNS = ($TargetDns -join ",")
        Status = "Unknown"
    }

    try {
        # Use PowerShell remoting to query the server's DNS settings
        $scriptBlock = {
            # Get current DNS settings
            Get-DnsClientServerAddress -InterfaceAlias "Ethernet" | Select-Object -ExpandProperty ServerAddresses -ErrorAction Stop
        }

        $currentDns = Invoke-Command -ComputerName $server.ServerName -ScriptBlock $scriptBlock -ErrorAction Stop
        $result['CurrentDNS'] = ($currentDns -join ",")

        # Check if change is needed
        if ($currentDns -ne $TargetDns) {
            if ($ChangeMode) {
                # Change DNS settings
                $changeScriptBlock = {
                    param ($dnsServers)
                    Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses $dnsServers -ErrorAction Stop
                }
                
                Invoke-Command -ComputerName $server.ServerName -ScriptBlock $changeScriptBlock -ArgumentList $TargetDns -ErrorAction Stop

                # Verify change
                $verifyDns = Invoke-Command -ComputerName $server.ServerName -ScriptBlock $scriptBlock -ErrorAction Stop
                $result['CurrentDNS'] = ($verifyDns -join ",")

                if ($verifyDns -eq $TargetDns) {
                    $result['Status'] = "Success"
                } else {
                    $result['Status'] = "Verification Failed"
                }
            } else {
                $result['Status'] = "Change Needed"
            }
        } else {
            $result['Status'] = "No Change Needed"
        }
    } catch {
        $result['Status'] = "Failed: $($_.Exception.Message)"
    }

    $results += [pscustomobject]$result
}

# Export results
$results | Export-Csv -Path $OutputCsv -NoTypeInformation -Append
Write-Host "Operation completed. Results saved to $OutputCsv."
