Server Shares Enumeration Script

This PowerShell script reads a list of server names from a CSV file, enumerates their shared folders, and exports the results to a new CSV file.

Features:
- Reads server names from an input CSV file.
- Enumerates SMB shares on each server using the `Get-SMBShare` cmdlet.
- Captures details such as server name, share name, path, and description.
- Outputs the results to a CSV file for auditing or analysis.

Prerequisites:
1. Ensure the user running the script has administrative permissions to query SMB shares on the target servers.
2. Verify that the `Get-SMBShare` cmdlet is available (requires PowerShell and appropriate Windows features).
3. Create an input CSV file with a column named "ServerName" containing the list of servers to query.

Example Input CSV:
ServerName
Server1
Server2
Server3

Setup:
1. Create a CSV file with a column named "ServerName" listing the servers to be audited.
2. Save the file at the path specified in the `$servers` variable in the script.

Usage:
1. Update the `$servers` variable in the script with the path to your input CSV file.
2. Update the output path in the `Export-Csv` cmdlet to specify where you want the results saved.
3. Run the script in PowerShell with the following command:
   .\EnumerateShares.ps1
4. After execution, the output CSV file will contain the following columns:
   - ServerName: The name of the server.
   - ShareName: The name of the shared folder.
   - Path: The file system path of the share.
   - Description: The description of the share, if available.

Output Example:
ServerName,ShareName,Path,Description
Server1,Share1,C:\Data,Shared data folder
Server1,Share2,C:\Public,Public access folder

Troubleshooting:
- Ensure the input CSV file is correctly formatted with a "ServerName" column.
- Verify that the target servers are accessible and that you have the necessary permissions to query their shares.
- Confirm that the `Get-SMBShare` cmdlet is installed and functional on the system running the script.
- If an error occurs, the script will output an error message for the affected server.

Author:
This script was written by Sean Nicoara and is provided as-is. Feedback and contributions are welcome.
