# Import the AD module
Import-Module ActiveDirectory

# Define the CSV file location
$csvFilePath = "C:\Sparke\AzurePowershell\OverlappingGroupList.csv"

# Define the output file
$outputFile = "C:\Sparke\AzurePowershell\OverlappingGroupReport.csv"

# Read the CSV file
$adGroups = Import-Csv -Path $csvFilePath

# Prepare an array to hold the results
$results = @()

# Iterate over each AD group
foreach ($group in $adGroups) {
    # Get the group name
    $groupName = $group.GroupName

    # Get the members of the AD group
    $groupMembers = Get-ADGroupMember -Identity $groupName

    # Iterate over each member
    foreach ($member in $groupMembers) {
        # Prepare a result object
        $result = New-Object PSObject
        $result | Add-Member -MemberType NoteProperty -Name "Group" -Value $groupName
        $result | Add-Member -MemberType NoteProperty -Name "Member" -Value $member.SamAccountName

        # Add the result object to the results array
        $results += $result
    }
}

# Export the results to a CSV file
$results | Export-Csv -Path $outputFile -NoTypeInformation
