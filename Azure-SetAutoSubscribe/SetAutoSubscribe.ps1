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

# Install and import the Exchange Online module if not already available
if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
    Install-Module -Name ExchangeOnlineManagement -Force
}

Import-Module ExchangeOnlineManagement

# Connect to Exchange Online
Connect-ExchangeOnline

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
        Write-Host "CSV Data Imported Successfully:"
        $groupsData | Format-Table
    }
} catch {
    Write-Host "Error reading CSV file: $($_.Exception.Message)"
    exit
}

# Loop through each row in the CSV and set AutoSubscribeNewMembers for each group
foreach ($group in $groupsData) {
    if (-not [string]::IsNullOrWhiteSpace($group.MailNickName)) {
        $mailNickname = $group.MailNickName

        # Construct the group email address (adjust based on your domain)
        $groupEmail = "$mailNickname@sparke.com.au"

        try {
            # Set AutoSubscribeNewMembers for the group
            Set-UnifiedGroup -Identity $groupEmail -AutoSubscribeNewMembers:$true
            Write-Host "Successfully set AutoSubscribeNewMembers for group: $groupEmail"
        }
        catch {
            Write-Host "Error setting AutoSubscribeNewMembers for group: $groupEmail"
            Write-Host $_.Exception.Message
        }
    } else {
        Write-Host "Skipped entry with empty MailNickName."
    }
}

# Disconnect from Exchange Online (optional)
Disconnect-ExchangeOnline -Confirm:$false
