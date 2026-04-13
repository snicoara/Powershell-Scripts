# Azure Dynamic Groups Import Script

This PowerShell script automates the process of creating and configuring Microsoft 365 Dynamic Groups in Azure AD based on input criteria from a CSV file. It also enables auto-subscription for new group members in Exchange Online.

## Features

The script includes the following features:
- A graphical file picker to select a CSV file.
- Validation of CSV data to ensure correctness before proceeding.
- Creation of Azure AD dynamic groups based on membership rules defined in the CSV.
- Automatic configuration of `AutoSubscribeNewMembers` for groups in Exchange Online.
- Error handling and detailed logging for troubleshooting.

## Prerequisites

Before using the script, ensure the following requirements are met:
1. The `ExchangeOnlineManagement` and `AzureAD` PowerShell modules are installed.
2. You have the necessary permissions to create groups in Azure AD and configure Exchange Online settings.
3. A CSV file is prepared with the following columns:
   - DynamicGroupName (required): The name of the dynamic group.
   - Description: A description of the group.
   - GroupTypes: The type of the group (e.g., "Unified").
   - MembershipRule: The dynamic membership rule for the group.
   - MailNickName: The email alias for the group.

Here is an example of a correctly formatted CSV file:
DynamicGroupName,Description,GroupTypes,MembershipRule,MailNickName TestGroup1,Test Description,Unified,(user.department -eq "HR"),testgroup1


## Setup

1. Download or clone the script to your local system.
2. Open the script in a PowerShell editor.
3. Install the required PowerShell modules using the following commands:
Install-Module ExchangeOnlineManagement -Force Install-Module AzureAD -Force
4. Modify the domain in the script to match your organization’s domain for the `MailNickName` field (e.g., `@yourdomain.com`).

## Usage

1. Run the script by entering the following command in PowerShell:
.\ImportDynamicGroups.ps1
2. When prompted, select the CSV file containing the group data.
3. Review the information displayed about the groups to be created.
4. Confirm the operation to proceed with importing the groups.
5. The script will create dynamic groups in Azure AD and configure `AutoSubscribeNewMembers` in Exchange Online.

## Troubleshooting

If you encounter issues while running the script:
- Ensure the CSV file is properly formatted and contains all required columns.
- Verify that your account has the necessary permissions in Azure AD and Exchange Online.
- Check that the required PowerShell modules are installed and imported correctly.
- Review the error messages displayed by the script for specific details about any failures.

## Additional Notes

The script optionally disconnects from Exchange Online and Azure AD at the end of the operation. Uncomment the relevant lines in the script to enable this functionality.

## Author

Script written by Sean Nicoara. This script is provided as-is. Feedback and contributions are welcome.


