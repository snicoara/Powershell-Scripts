# Script written by Sean Nicoara
# Imports criteria from a CSV into Azure to create Dynamic Groups

# Ensure the necessary .NET assemblies for GUI are loaded
Add-Type -AssemblyName System.Windows.Forms

# Function to open file dialog for selecting CSV
function Select-CSVFile {
    $fileDialog = New-Object System.Windows.Forms.OpenFileDialog
    $fileDialog.InitialDirectory = [System.Environment]::GetFolderPath('Desktop')
    $fileDialog.Filter = "CSV files (*.csv)|*.csv"
    $fileDialog.Title = "Select CSV File"
    
    if ($fileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        return $fileDialog.FileName
    } else {
        Write-Host "No file selected, exiting script."
        exit
    }
}

# Function to show confirmation prompt with group count
function Confirm-Import($groupCount) {
    if ($groupCount -gt 0) {
        $confirmation = Read-Host "Are you sure you want to import $groupCount groups? (y/n)"
        if ($confirmation -ne "y") {
            Write-Host "Import canceled by user."
            exit
        }
    } else {
        Write-Host "No groups to import from the CSV. Exiting script."
        exit
    }
}

# Install and import the Exchange Online module if not already available
if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
    Install-Module -Name ExchangeOnlineManagement -Force
}

Import-Module ExchangeOnlineManagement

# Connect to Exchange Online
Connect-ExchangeOnline

# Connect to Azure AD
Connect-AzureAD

# Define the CSV file path or prompt user to select a file
$csvFilePath = $null

# If the $csvFilePath is not set, open a file dialog
if (-not $csvFilePath) {
    $csvFilePath = Select-CSVFile
}

# Import the CSV data and check if it is empty or malformed
try {
    $groupsData = Import-Csv -Path $csvFilePath
    if ($groupsData.Count -eq 0) {
        Write-Host "CSV appears to be empty or invalid. Please check your CSV file."
        exit
    } else {
        # DEBUG: Print out the contents of the CSV
        Write-Host "CSV Data Imported Successfully:"
        $groupsData | Format-Table
    }
} catch {
    Write-Host "Error reading CSV file: $($_.Exception.Message)"
    exit
}

# Get the number of groups to be created
$groupCount = ($groupsData | Measure-Object).Count

# Show confirmation prompt with the group count
Confirm-Import -groupCount $groupCount

# Loop through each row in the CSV and create a Microsoft 365 dynamic group
foreach ($group in $groupsData) {
    if (-not [string]::IsNullOrWhiteSpace($group.DynamicGroupName)) {
        $groupName = $group.DynamicGroupName  # Keep the asterisk in the DisplayName
        $description = $group.Description
        $groupType = $group.GroupTypes
        $membershipRule = $group.MembershipRule
        $mailNickname = $group.MailNickName  # Use the MailNickName directly from the CSV without sanitization

        # Debug: Print MailNickname to check if it's correctly used
        Write-Host "Processing group '$groupName' with MailNickname: '$mailNickname'"

        try {
            # Create the Microsoft 365 group (Unified group)
            $params = @{
                DisplayName                     = $groupName
                Description                     = $description
                MailEnabled                     = $true
                MailNickname                    = $mailNickname
                SecurityEnabled                 = $false
                GroupTypes                      = @("Unified", "DynamicMembership")
                MembershipRule                  = $membershipRule
                MembershipRuleProcessingState   = "On"
            }

            # Call New-AzureADMSGroup with parameters properly passed
            $newGroup = New-AzureADMSGroup @params

            # Output the group details
            Write-Host "Successfully created and updated group: $($newGroup.DisplayName)"

            # Step 2: Set AutoSubscribeNewMembers for the group in Exchange Online
            $groupEmail = "$mailNickname@sparke.com.au"  # Adjust based on your domain
            Set-UnifiedGroup -Identity $groupEmail -AutoSubscribeNewMembers:$true

            Write-Host "Successfully set AutoSubscribeNewMembers for group: $groupEmail"
        }
        catch {
            Write-Host "Error creating or updating group: $groupName"
            Write-Host $_.Exception.Message
        }
    } else {
        Write-Host "Skipped entry with empty DynamicGroupName."
    }
}

# Disconnect from Exchange Online (optional)
Disconnect-ExchangeOnline -Confirm:$false

# Disconnect from Azure AD (optional)
# Disconnect-AzureAD
