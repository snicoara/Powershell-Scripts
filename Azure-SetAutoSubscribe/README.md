Azure Unified Groups Auto-Subscribe Configuration Script

This PowerShell script automates the configuration of the AutoSubscribeNewMembers property for Microsoft 365 groups in Exchange Online. It processes a CSV file containing group information and updates each group accordingly.

Features:
The script includes the following features:
- A graphical file picker to select a CSV file.
- Validation of CSV data to ensure correctness before proceeding.
- Automated configuration of the AutoSubscribeNewMembers setting for specified groups in Exchange Online.
- Error handling and detailed logging for troubleshooting.

Prerequisites:
Before using the script, ensure the following requirements are met:
1. The ExchangeOnlineManagement PowerShell module is installed.
2. You have sufficient permissions to manage Unified Groups in Exchange Online.
3. A CSV file is prepared with the following column:
   - MailNickName (required): The email alias for the group.

Example CSV:
MailNickName
testgroup1
examplegroup2

Setup:
1. Download or clone the script to your local machine.
2. Open the script in a PowerShell editor.
3. Install the required PowerShell module using the following command:
   Install-Module ExchangeOnlineManagement -Force
4. Update the domain in the script to match your organization’s domain for the MailNickName field (e.g., @yourdomain.com).

Usage:
1. Run the script by entering the following command in PowerShell:
   .\SetAutoSubscribe.ps1
2. When prompted, select the CSV file containing the group data.
3. Review the output in the terminal for success or error messages for each group.

Troubleshooting:
If issues arise while running the script:
- Ensure the CSV file is properly formatted and contains the required MailNickName column.
- Verify that your account has the necessary permissions in Exchange Online.
- Confirm the ExchangeOnlineManagement module is installed and imported successfully.
- Check the error messages in the script output for specific details about failures.

Author:
This script was written by Sean Nicoara and is provided as-is. Feedback and contributions are welcome.
