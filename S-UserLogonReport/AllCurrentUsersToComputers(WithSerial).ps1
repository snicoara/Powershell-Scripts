# Define the base path for log files
$LogFilesBasePath = "\\sparke\smb\Logs\ComputerUserEvents\LogOn\ByUser"

# Define the output CSV file path
$OutputCsvPath = "C:\sparke\user_logon_info2.csv"

# Fetch all user accounts from the specific OU, including necessary properties
$users = Get-ADUser -Filter * -SearchBase "OU=Current,OU=Staff,OU=SPARKE,DC=sparke,DC=com,DC=au" -Properties GivenName, Surname, Description

# Prepare an empty array to hold the results
$results = @()

foreach ($user in $users) {
    $logFilePath = Join-Path -Path $LogFilesBasePath -ChildPath "$($user.SamAccountName).txt"
    if (Test-Path -Path $logFilePath) {
        # Read the last 15 valid logon entries for the user, focusing on computers starting with D or L
        $logEntries = Get-Content -Path $logFilePath |
                      Where-Object { $_ -match "^\d{4}-\d{2}-\d{2}\t\d{2}:\d{2}:\d{2}\tLogon\t[L|D]" } |
                      Select-Object -Last 15

        # Extract computer names from these entries
        $computerNames = $logEntries | ForEach-Object {
            $splitEntry = $_ -split "\t"
            $splitEntry[3] # Computer name is in the 4th column
        }

        # Determine the most common computer name
        $mostCommonComputer = $computerNames | Group-Object | Sort-Object -Property Count -Descending | Select-Object -First 1 -ExpandProperty Name

        # Find the serial number for the most common computer
        # This approach assumes the serial number for a given computer name is consistent across log entries
        $serialNumberForMostCommonComputer = $logEntries | Where-Object { $_ -match "\t$mostCommonComputer\t" } | ForEach-Object {
            $splitEntry = $_ -split "\t"
            $splitEntry[4] # Serial number is in the 5th column
        } | Select-Object -First 1

        # Get the site from the last logon entry for the most common computer
        $site = $logEntries | Where-Object { $_ -match "\t$mostCommonComputer\t" } | ForEach-Object {
            $splitEntry = $_ -split "\t"
            $splitEntry[6] # Assuming 'site' is in the 7th column
        } | Select-Object -Last 1

        # Construct full name
        $fullName = "$($user.GivenName) $($user.Surname)"

        # Add the information to the results array
        $results += [PSCustomObject]@{
            Username              = $user.SamAccountName
            PCName                = $mostCommonComputer
            SerialNumber          = $serialNumberForMostCommonComputer
            Site                  = $site
            FullName              = $fullName
            "Department and Position" = $user.Description
        }
    } else {
        # Add an entry for users without log files to indicate missing data
        $fullName = "$($user.GivenName) $($user.Surname)"

        $results += [PSCustomObject]@{
            Username              = $user.SamAccountName
            PCName                = "N/A"
            SerialNumber          = "N/A"
            Site                  = "N/A"
            FullName              = $fullName
            "Department and Position" = $user.Description
        }
    }
}

# Export the results to a CSV file
$results | Export-Csv -Path $OutputCsvPath -NoTypeInformation

Write-Host "Script execution completed. Results saved to $OutputCsvPath"
